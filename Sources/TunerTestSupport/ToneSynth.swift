import Foundation

/// Generated test signals: sine tones, kalimba-like tones, noise and silence.
public enum ToneSynth {
  /// A steady sine tone.
  public static func sine(
    frequency: Double, sampleRate: Double, seconds: Double, amplitude: Float = 0.5
  ) -> [Float] {
    let count = Int(seconds * sampleRate)
    let step = 2 * Double.pi * frequency / sampleRate
    return (0..<count).map { amplitude * Float(sin(step * Double($0))) }
  }

  /// A plucked-tine-like tone: the fundamental decaying slowly, a weak second harmonic and a
  /// strong inharmonic overtone (5.4 times the fundamental) decaying fast, as a kalimba tine
  /// sounds.
  public static func kalimba(
    frequency: Double, sampleRate: Double, seconds: Double, amplitude: Float = 0.5
  ) -> [Float] {
    let count = Int(seconds * sampleRate)
    let step = 2 * Double.pi * frequency / sampleRate
    return (0..<count).map { index in
      let time = Double(index) / sampleRate
      let fundamental = exp(-time / 2.5) * sin(step * Double(index))
      let harmonic = 0.1 * exp(-time / 1.0) * sin(2 * step * Double(index) + 0.7)
      let overtone = 0.3 * exp(-time / 0.4) * sin(5.4 * step * Double(index) + 1.3)
      return amplitude * Float(fundamental + harmonic + overtone)
    }
  }

  /// White noise from a fixed seed, the same on every run.
  public static func noise(sampleRate: Double, seconds: Double, amplitude: Float = 0.3) -> [Float] {
    var state: UInt64 = 0x9E37_79B9_7F4A_7C15
    return (0..<Int(seconds * sampleRate)).map { _ in
      state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
      return amplitude * (Float(state >> 40) / Float(1 << 24) * 2 - 1)
    }
  }

  /// Silence.
  public static func silence(sampleRate: Double, seconds: Double) -> [Float] {
    [Float](repeating: 0, count: Int(seconds * sampleRate))
  }

  /// A frequency a number of cents away from another.
  public static func frequency(_ target: Double, cents: Double) -> Double {
    target * pow(2, cents / 1200)
  }
}
