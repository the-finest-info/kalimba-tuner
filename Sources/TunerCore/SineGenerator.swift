import Foundation

/// The reference tone (TS-3.3): a sine with linear fades in and out, silent after its end.
public struct SineGenerator: Sendable {
  public let frequency: Double
  public let sampleRate: Double
  public let amplitude: Float
  /// Seconds the tone lasts.
  public let duration: Double
  /// Seconds of each fade.
  public let fade: Double

  public init(
    frequency: Double, sampleRate: Double, amplitude: Float, duration: Double, fade: Double
  ) {
    self.frequency = frequency
    self.sampleRate = sampleRate
    self.amplitude = amplitude
    self.duration = duration
    self.fade = fade
  }

  /// The generator of the reference tone for a frequency, from the configuration.
  public init(frequency: Double, sampleRate: Double, configuration: TunerConfiguration) {
    self.init(
      frequency: frequency, sampleRate: sampleRate, amplitude: configuration.toneAmplitude,
      duration: configuration.toneSeconds, fade: configuration.toneFadeSeconds)
  }

  public var totalFrames: Int { Int(duration * sampleRate) }

  /// Samples from a frame on.
  public func render(count: Int, from frame: Int) -> [Float] {
    (0..<count).map { offset in
      let index = frame + offset
      guard index < totalFrames else { return 0 }
      let time = Double(index) / sampleRate
      let envelope = max(0, min(1, time / fade, (duration - time) / fade))
      return amplitude * Float(envelope * sin(2 * Double.pi * frequency * time))
    }
  }
}
