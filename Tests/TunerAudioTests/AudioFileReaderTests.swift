import Foundation
import Testing
import TunerAudio
import TunerTestSupport

@Test func readsAStereoFileAsMono() throws {
  let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID()).wav")
  defer { try? FileManager.default.removeItem(at: url) }
  let left = ToneSynth.sine(frequency: 441, sampleRate: 44_100, seconds: 0.5, amplitude: 0.4)
  let right = ToneSynth.sine(frequency: 441, sampleRate: 44_100, seconds: 0.5, amplitude: 0.2)
  try WaveFile.write(channels: [left, right], sampleRate: 44_100, to: url)

  let (samples, sampleRate) = try AudioFileReader.read(url: url)

  #expect(sampleRate == 44_100)
  #expect(samples.count == left.count)
  let peak = samples.map(abs).max() ?? 0
  #expect(abs(peak - 0.3) < 0.001)
}

@Test func aMissingFileThrows() {
  #expect(throws: (any Error).self) {
    try AudioFileReader.read(url: URL(fileURLWithPath: "/nonexistent/sound.wav"))
  }
}
