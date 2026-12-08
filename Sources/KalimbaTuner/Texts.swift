import Foundation
import TunerCore

/// The texts of the views (NFR-4: English).
enum Texts {
  /// The hint of FR-2.4.
  static func hint(_ hint: AdjustmentHint) -> String? {
    switch hint {
    case .none: nil
    case .lengthen: "Too high: make the tine longer (slide it towards the tip)."
    case .shorten: "Too low: make the tine shorter (slide it towards the bridge)."
    }
  }

  /// The deviation in cents, with its sign.
  static func cents(_ deviation: Double) -> String {
    String(format: "%+.1f cents", deviation)
  }

  /// Whether a deviation is in tune, too high or too low.
  static func verdict(_ deviation: Double, inTune: Bool) -> String {
    inTune ? "in tune" : deviation > 0 ? "too high" : "too low"
  }

  /// The octave dots as a string, one dot each.
  static func dots(_ count: Int) -> String {
    String(repeating: "•", count: count)
  }

  /// The status of a key in the summary.
  static func status(_ status: KeyStatus) -> String {
    switch status {
    case .pending: "not tuned"
    case .tuned: "tuned"
    case .skipped: "skipped"
    }
  }
}
