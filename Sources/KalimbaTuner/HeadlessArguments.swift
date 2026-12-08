import Foundation

/// The arguments of the headless mode (TS-3.5).
struct HeadlessArguments: Equatable {
  let audioFile: URL
  let referencePitch: Double?

  static let usage =
    "usage: KalimbaTuner --headless --audio-file <file> [--reference-pitch <hertz>]"

  /// Parses the arguments after `--headless`; nil when they are wrong.
  init?(_ arguments: [String]) {
    var file: String?
    var pitch: Double?
    var rest = arguments[...]
    while let argument = rest.popFirst() {
      switch argument {
      case "--audio-file":
        guard let value = rest.popFirst() else { return nil }
        file = value
      case "--reference-pitch":
        guard let value = rest.popFirst(), let hertz = Double(value), hertz > 0 else { return nil }
        pitch = hertz
      default:
        return nil
      }
    }
    guard let file else { return nil }
    audioFile = URL(fileURLWithPath: file)
    referencePitch = pitch
  }
}
