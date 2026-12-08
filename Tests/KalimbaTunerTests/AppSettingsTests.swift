import Testing
import TunerCore

@testable import KalimbaTuner

@MainActor @Test func theReferencePitchStartsAtTheDefault() {
  let settings = AppSettings(store: MemoryStore(), configuration: .default)
  #expect(settings.referencePitch == TunerConfiguration.default.referencePitchDefault)
}

@MainActor @Test func theReferencePitchIsClampedToTheRange() {
  let settings = AppSettings(store: MemoryStore(), configuration: .default)
  settings.referencePitch = 100
  #expect(settings.referencePitch == TunerConfiguration.default.referencePitchRange.lowerBound)
  settings.referencePitch = 1000
  #expect(settings.referencePitch == TunerConfiguration.default.referencePitchRange.upperBound)
}

@MainActor @Test func bothSettingsAreKeptInTheStore() {
  let store = MemoryStore()
  let settings = AppSettings(store: store, configuration: .default)
  settings.referencePitch = 442
  settings.inputDeviceUID = "usb"
  let reopened = AppSettings(store: store, configuration: .default)
  #expect(reopened.referencePitch == 442)
  #expect(reopened.inputDeviceUID == "usb")
}
