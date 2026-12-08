import Foundation
import TunerAudio
import TunerCore

@testable import KalimbaTuner

/// A source the test feeds by hand.
final class FakeSource: SampleSource, @unchecked Sendable {
  let sampleRate: Double
  private(set) var handler: (@Sendable ([Float]) -> Void)?
  private(set) var deviceUID: String?

  init(sampleRate: Double = 48_000, deviceUID: String? = nil) {
    self.sampleRate = sampleRate
    self.deviceUID = deviceUID
  }

  func start(_ handler: @escaping @Sendable ([Float]) -> Void) throws {
    self.handler = handler
  }

  func stop() {
    handler = nil
  }

  /// Delivers samples in chunks like an audio input.
  func emit(_ samples: [Float], chunk: Int = 1024) {
    var start = 0
    while start < samples.count {
      handler?(Array(samples[start..<min(start + chunk, samples.count)]))
      start += chunk
    }
  }
}

/// A tone player that only records.
@MainActor
final class FakeTonePlayer: TonePlaying {
  private(set) var isPlaying = false
  private(set) var frequencies: [Double] = []
  private var completion: (@MainActor () -> Void)?

  func play(frequency: Double, completion: @escaping @MainActor () -> Void) {
    isPlaying = true
    frequencies.append(frequency)
    self.completion = completion
  }

  func stop() {
    isPlaying = false
  }

  func finish() {
    isPlaying = false
    completion?()
  }
}

/// Settings in memory.
@MainActor
final class MemoryStore: SettingsStore {
  var values: [String: Any] = [:]

  func double(forKey key: String) -> Double? { values[key] as? Double }
  func string(forKey key: String) -> String? { values[key] as? String }
  func set(_ value: Double?, forKey key: String) { values[key] = value }
  func set(_ value: String?, forKey key: String) { values[key] = value }
}
