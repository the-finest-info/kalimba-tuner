import Foundation
import TunerCore

/// Where the settings are kept: UserDefaults in the app, memory in tests.
@MainActor
protocol SettingsStore: AnyObject {
  func double(forKey key: String) -> Double?
  func string(forKey key: String) -> String?
  func set(_ value: Double?, forKey key: String)
  func set(_ value: String?, forKey key: String)
}

/// The settings store of the app.
@MainActor
final class UserDefaultsStore: SettingsStore {
  private let defaults: UserDefaults

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
  }

  func double(forKey key: String) -> Double? {
    defaults.object(forKey: key) as? Double
  }

  func string(forKey key: String) -> String? {
    defaults.string(forKey: key)
  }

  func set(_ value: Double?, forKey key: String) {
    defaults.set(value, forKey: key)
  }

  func set(_ value: String?, forKey key: String) {
    defaults.set(value, forKey: key)
  }
}

/// The settings the owner changes (TS-3.4, NFR-3): reference pitch and audio input.
@MainActor
final class AppSettings {
  private let store: SettingsStore
  private let configuration: TunerConfiguration

  init(store: SettingsStore, configuration: TunerConfiguration) {
    self.store = store
    self.configuration = configuration
  }

  /// A4 in hertz, within the configured range.
  var referencePitch: Double {
    get { clamp(store.double(forKey: "referencePitch") ?? configuration.referencePitchDefault) }
    set { store.set(clamp(newValue), forKey: "referencePitch") }
  }

  /// The UID of the chosen audio input, or nil for the built-in one.
  var inputDeviceUID: String? {
    get { store.string(forKey: "inputDeviceUID") }
    set { store.set(newValue, forKey: "inputDeviceUID") }
  }

  private func clamp(_ hertz: Double) -> Double {
    min(
      max(hertz, configuration.referencePitchRange.lowerBound),
      configuration.referencePitchRange.upperBound)
  }
}
