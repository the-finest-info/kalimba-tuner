import Foundation

/// Finds a resource in the app bundle first and in a target's resource bundle second (the
/// Resources concept), so that the same code works in the built app and under swift run or
/// swift test.
public enum ResourceLocator {
  /// The URL of a resource, or nil when neither bundle has it. The fallback is evaluated only
  /// when the app bundle lacks the resource, because a missing resource bundle traps.
  public static func url(
    forResource name: String, withExtension ext: String, fallback: @autoclosure () -> Bundle
  ) -> URL? {
    if let url = Bundle.main.url(forResource: name, withExtension: ext) {
      return url
    }
    return fallback().url(forResource: name, withExtension: ext)
  }
}

/// The resources of TunerCore.
public enum TunerCoreResources {
  /// The key layout of the stakeholder's kalimba (SPEC.md §3.2).
  public static var layoutURL: URL? {
    ResourceLocator.url(forResource: "kalimba-keys", withExtension: "json", fallback: .module)
  }
}
