import Foundation

/// The version of the app: the bundle's short version, or "development" outside a bundle.
enum AppVersion {
  static var current: String {
    Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
      ?? "development"
  }
}
