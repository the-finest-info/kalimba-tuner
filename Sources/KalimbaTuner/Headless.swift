import Foundation
import TunerAudio
import TunerCore

/// Runs the tuning pipeline on an audio file and prints one JSON event per line (TS-3.5,
/// ADR-3): the test hook of the blackbox tests.
enum Headless {
  /// Runs with the arguments after `--headless`; returns the exit code.
  static func run(_ arguments: [String], configuration: TunerConfiguration = .default) -> Int32 {
    guard let parsed = HeadlessArguments(arguments) else {
      FileHandle.standardError.write(Data((HeadlessArguments.usage + "\n").utf8))
      return 2
    }
    let samples: [Float]
    let sampleRate: Double
    let session: TuningSession
    do {
      (samples, sampleRate) = try AudioFileReader.read(url: parsed.audioFile)
      session = TuningSession(
        layout: try KalimbaLayout.bundled(), configuration: configuration,
        referencePitch: parsed.referencePitch ?? configuration.referencePitchDefault)
    } catch {
      FileHandle.standardError.write(Data("cannot read \(parsed.audioFile.path): \(error)\n".utf8))
      return 1
    }
    let detector = PitchDetector(sampleRate: sampleRate, configuration: configuration)
    let size = configuration.windowSize
    emit(.current(session.currentKey))
    for end in stride(from: size, through: samples.count, by: size / 4) {
      let window = Array(samples[(end - size)..<end])
      let reading = detector.detect(window, around: session.targetFrequency)
      for event in session.handle(frequency: reading?.frequency, at: Double(end) / sampleRate) {
        emit(HeadlessEvent(event, layout: session.layout))
      }
    }
    emit(.end(session.results))
    return 0
  }

  private static func emit(_ event: HeadlessEvent) {
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    guard let data = try? encoder.encode(event) else { return }
    FileHandle.standardOutput.write(data + Data("\n".utf8))
  }
}

/// One line of the headless mode's output.
struct HeadlessEvent: Encodable, Equatable {
  struct Result: Encodable, Equatable {
    let key: Int
    let status: String
    let cents: Double?
  }

  let event: String
  var key: Int?
  var note: String?
  var cents: Double?
  var results: [Result]?

  static func current(_ key: Key) -> HeadlessEvent {
    HeadlessEvent(event: "current", key: key.position, note: key.note.name)
  }

  static func end(_ results: [KeyResult]) -> HeadlessEvent {
    HeadlessEvent(
      event: "end",
      results: results.enumerated().map { index, result in
        Result(
          key: index + 1, status: result.status.rawValue, cents: result.lastDeviation.map(rounded))
      })
  }

  init(
    event: String, key: Int? = nil, note: String? = nil, cents: Double? = nil,
    results: [Result]? = nil
  ) {
    self.event = event
    self.key = key
    self.note = note
    self.cents = cents
    self.results = results
  }

  init(_ event: SessionEvent, layout: KalimbaLayout) {
    switch event {
    case .reading(let position, let cents):
      self.init(event: "reading", key: position, cents: Self.rounded(cents))
    case .tuned(let position, let cents):
      self.init(event: "tuned", key: position, cents: Self.rounded(cents))
    case .currentKeyChanged(let position):
      self.init(event: "current", key: position, note: layout.key(at: position)?.note.name)
    case .finished:
      self.init(event: "finished")
    }
  }

  /// Cents with two decimals.
  static func rounded(_ cents: Double) -> Double {
    (cents * 100).rounded() / 100
  }
}
