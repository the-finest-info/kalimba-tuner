import Foundation
import Testing
import TunerAudio
import TunerCore
import TunerTestSupport

@testable import KalimbaTuner

@MainActor
private struct Fixture {
  let model: AppModel
  let source: FakeSource
  let tone: FakeTonePlayer
  let store: MemoryStore

  init(configuration: TunerConfiguration = .default, devices: [AudioInputDevice] = []) throws {
    let source = FakeSource()
    let tone = FakeTonePlayer()
    let store = MemoryStore()
    self.source = source
    self.tone = tone
    self.store = store
    model = AppModel(
      layout: try KalimbaLayout.bundled(), configuration: configuration,
      settings: AppSettings(store: store, configuration: configuration), tonePlayer: tone,
      makeSource: { _ in source }, listDevices: { devices }, requestPermission: { true },
      analysisQueue: nil)
  }

  /// A kalimba-like tone of the current key, some cents away.
  func pluck(cents: Double = 0, seconds: Double = 1.6) {
    let target = model.currentKey.target(referencePitch: model.referencePitch)
    source.emit(
      ToneSynth.kalimba(
        frequency: ToneSynth.frequency(target, cents: cents), sampleRate: 48_000, seconds: seconds))
  }
}

@MainActor @Test func anInTuneToneAdvancesTheCurrentKey() async throws {
  let fixture = try Fixture()
  await fixture.model.start()
  fixture.pluck()
  #expect(fixture.model.currentPosition == 2)
  #expect(fixture.model.results[0].status == .tuned)
}

@MainActor @Test func aSharpToneShowsItsDeviationAndTheHint() async throws {
  let fixture = try Fixture()
  await fixture.model.start()
  fixture.pluck(cents: 20, seconds: 0.5)
  let deviation = try #require(fixture.model.deviation)
  #expect(abs(deviation - 20) <= 1)
  #expect(!fixture.model.inTune)
  #expect(fixture.model.hint == .lengthen)
}

@MainActor @Test func readingsDuringTheToneAndItsMuteTimeAreDropped() async throws {
  let fixture = try Fixture()
  await fixture.model.start()
  fixture.model.playTone()
  #expect(fixture.model.isTonePlaying)
  #expect(fixture.tone.frequencies.count == 1)
  fixture.pluck(seconds: 1.6)
  #expect(fixture.model.currentPosition == 1)
  #expect(fixture.model.deviation == nil)
  fixture.tone.finish()
  #expect(!fixture.model.isTonePlaying)
  fixture.pluck(seconds: 0.2)
  #expect(fixture.model.deviation == nil)
  fixture.pluck(seconds: 1.6)
  #expect(fixture.model.currentPosition == 2)
}

@MainActor @Test func theCommandsChangeThePublishedState() async throws {
  let fixture = try Fixture()
  await fixture.model.start()
  fixture.model.selectKey(5)
  #expect(fixture.model.currentPosition == 5)
  fixture.model.previous()
  #expect(fixture.model.currentPosition == 4)
  fixture.model.skip()
  #expect(fixture.model.currentPosition == 5)
  #expect(fixture.model.results[3].status == .skipped)
  fixture.model.tuneAgain()
  #expect(fixture.model.currentPosition == 1)
  #expect(fixture.model.results.allSatisfy { $0.status == .pending })
}

@MainActor @Test func showsTheSummaryWhenFinished() async throws {
  let fixture = try Fixture()
  await fixture.model.start()
  fixture.model.selectKey(21)
  fixture.model.skip()
  #expect(fixture.model.isFinished)
  #expect(fixture.model.summaryVisible)
  fixture.model.closeSummary()
  #expect(!fixture.model.summaryVisible)
  fixture.model.showSummary()
  #expect(fixture.model.summaryVisible)
  fixture.model.tuneAgain()
  #expect(!fixture.model.summaryVisible)
}

@MainActor @Test func theWaveformFollowsTheSound() async throws {
  let fixture = try Fixture()
  await fixture.model.start()
  fixture.pluck(seconds: 0.2)
  #expect(fixture.model.waveform.count == TunerConfiguration.default.waveformSamples)
  #expect(fixture.model.waveform.contains { $0 != 0 })
}

@MainActor @Test func hidesTheSplashAfterItsTime() async throws {
  var configuration = TunerConfiguration.default
  configuration.splashSeconds = 0.01
  let fixture = try Fixture(configuration: configuration)
  #expect(fixture.model.showSplash)
  await fixture.model.start()
  // Other tests may keep the main actor busy; wait for the timer, but not forever.
  for _ in 0..<100 where fixture.model.showSplash {
    try await Task.sleep(for: .milliseconds(50))
  }
  #expect(!fixture.model.showSplash)
}

@MainActor @Test func theReferencePitchIsKeptAndClamped() async throws {
  let fixture = try Fixture()
  fixture.model.setReferencePitch(432)
  #expect(fixture.model.referencePitch == 432)
  #expect(fixture.store.values["referencePitch"] as? Double == 432)
  fixture.model.setReferencePitch(1000)
  #expect(fixture.model.referencePitch == TunerConfiguration.default.referencePitchRange.upperBound)
}

@MainActor @Test func choosesTheBuiltInInputAndKeepsAChoice() async throws {
  let builtIn = AudioInputDevice(uid: "built-in", name: "MacBook Microphone", isBuiltIn: true)
  let usb = AudioInputDevice(uid: "usb", name: "USB Microphone", isBuiltIn: false)
  let fixture = try Fixture(devices: [usb, builtIn])
  await fixture.model.start()
  #expect(fixture.model.inputDeviceUID == "built-in")
  fixture.model.setInputDevice("usb")
  #expect(fixture.store.values["inputDeviceUID"] as? String == "usb")
}
