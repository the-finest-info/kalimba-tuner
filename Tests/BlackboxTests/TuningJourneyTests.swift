import Foundation
import Testing
import TunerTestSupport

/// The notes of the stakeholder's kalimba from left to right (SPEC.md §3.2), as MIDI numbers.
private let midiNumbers = [
  86, 83, 79, 76, 72, 69, 65, 62, 59, 55, 53, 57, 60, 64, 67, 71, 74, 77, 81, 84, 88,
]
private let sampleRate = 48_000.0

private func target(_ midi: Int) -> Double {
  440 * pow(2, Double(midi - 69) / 12)
}

private struct Event: Decodable {
  let event: String
  let key: Int?
  let cents: Double?
  let results: [Result]?

  struct Result: Decodable {
    let key: Int
    let status: String
  }
}

/// Writes the signal to a temporary WAV file, runs the headless mode on it, returns its events.
private func run(_ signal: [Float]) throws -> (status: Int32, events: [Event]) {
  let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID()).wav")
  defer { try? FileManager.default.removeItem(at: url) }
  try WaveFile.write(channels: [signal], sampleRate: Int(sampleRate), to: url)
  let result = try command("--headless", "--audio-file", url.path)
  let decoder = JSONDecoder()
  let events = try result.output.split(separator: "\n").map {
    try decoder.decode(Event.self, from: Data($0.utf8))
  }
  return (result.status, events)
}

@Test func tunesAll21KeysFromLeftToRight() throws {
  let signal = midiNumbers.flatMap { midi in
    ToneSynth.kalimba(frequency: target(midi), sampleRate: sampleRate, seconds: 1.6)
      + ToneSynth.silence(sampleRate: sampleRate, seconds: 0.3)
  }
  let (status, events) = try run(signal)
  #expect(status == 0)
  #expect(events.first?.event == "current" && events.first?.key == 1)
  #expect(events.filter { $0.event == "tuned" }.compactMap(\.key) == Array(1...21))
  #expect(events.contains { $0.event == "finished" })
  let end = try #require(events.last?.results)
  #expect(end.allSatisfy { $0.status == "tuned" })
}

@Test func aSharpKeyShowsItsDeviationAndIsNotTuned() throws {
  let sharp = target(midiNumbers[0]) * pow(2, 20.0 / 1200)
  let (status, events) = try run(
    ToneSynth.kalimba(frequency: sharp, sampleRate: sampleRate, seconds: 2))
  #expect(status == 0)
  let readings = events.filter { $0.event == "reading" }.compactMap(\.cents)
  #expect(readings.count > 50)
  #expect(readings.allSatisfy { abs($0 - 20) <= 1 })
  #expect(!events.contains { $0.event == "tuned" })
}

@Test func missingArgumentsExitWithTwo() throws {
  let result = try command("--headless")
  #expect(result.status == 2)
  #expect(result.error.hasPrefix("usage:"))
}

@Test func anUnreadableFileExitsWithOne() throws {
  let result = try command("--headless", "--audio-file", "/nonexistent/sound.wav")
  #expect(result.status == 1)
}
