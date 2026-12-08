import Foundation

/// Deviations in cents, hundredths of an equal-tempered semitone.
public enum Cents {
  /// How far a frequency is from a target: positive above, negative below.
  public static func deviation(frequency: Double, target: Double) -> Double {
    1200 * log2(frequency / target)
  }
}
