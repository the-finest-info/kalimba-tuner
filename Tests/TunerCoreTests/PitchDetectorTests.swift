import Foundation
import Testing
import TunerCore
import TunerTestSupport

private let sampleRate = 48_000.0
private let configuration = TunerConfiguration.default
private let detector = PitchDetector(sampleRate: sampleRate, configuration: configuration)
private let targets =
  (try? KalimbaLayout.bundled().keys.map { $0.target(referencePitch: 440) })
  ?? []

/// The deviation the detector measures for a signal, in cents from the target.
private func measured(_ signal: [Float], target: Double) throws -> Double {
  let window = Array(signal.suffix(configuration.windowSize))
  let reading = try #require(detector.detect(window, around: target))
  return Cents.deviation(frequency: reading.frequency, target: target)
}

@Test(arguments: [-10.0, 0, 10])
func measuresSineTonesWithinOneCent(offset: Double) throws {
  #expect(targets.count == 21)
  for target in targets {
    let tone = ToneSynth.sine(
      frequency: ToneSynth.frequency(target, cents: offset), sampleRate: sampleRate, seconds: 0.2)
    let cents = try measured(tone, target: target)
    #expect(abs(cents - offset) <= 1, "target \(target) Hz, offset \(offset): \(cents)")
  }
}

@Test(arguments: [-10.0, 0, 10])
func measuresKalimbaTonesWithinOneCent(offset: Double) throws {
  for target in targets {
    let tone = ToneSynth.kalimba(
      frequency: ToneSynth.frequency(target, cents: offset), sampleRate: sampleRate, seconds: 0.2)
    let cents = try measured(tone, target: target)
    #expect(abs(cents - offset) <= 1, "target \(target) Hz, offset \(offset): \(cents)")
  }
}

@Test func measuresAt44100Hertz() throws {
  let other = PitchDetector(sampleRate: 44_100, configuration: configuration)
  let tone = ToneSynth.kalimba(frequency: 175, sampleRate: 44_100, seconds: 0.2)
  let reading = try #require(other.detect(tone, around: 174.61))
  #expect(abs(Cents.deviation(frequency: reading.frequency, target: 175)) <= 1)
}

@Test func silenceHasNoPitch() {
  let window = ToneSynth.silence(sampleRate: sampleRate, seconds: 0.1)
  #expect(detector.detect(window, around: 440) == nil)
}

@Test func noiseHasNoPitch() {
  let window = ToneSynth.noise(sampleRate: sampleRate, seconds: 0.1)
  #expect(detector.detect(window, around: 440) == nil)
}

@Test func aToneOutsideTheBandHasNoPitch() {
  let tone = ToneSynth.sine(frequency: 660, sampleRate: sampleRate, seconds: 0.1)
  #expect(detector.detect(tone, around: 440) == nil)
}

@Test func aWindowShorterThanTheWindowSizeHasNoPitch() {
  let tone = ToneSynth.sine(frequency: 440, sampleRate: sampleRate, seconds: 0.01)
  #expect(detector.detect(tone, around: 440) == nil)
}
