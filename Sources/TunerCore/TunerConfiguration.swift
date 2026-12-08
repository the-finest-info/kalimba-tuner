/// Every value that tunes how a step is carried out (the Configuration concept): the
/// specification names these keys, the values live only here.
public struct TunerConfiguration: Sendable, Equatable {
  /// Largest deviation in cents that counts as in tune (FR-2.2).
  public var toleranceCents: Double
  /// Seconds a key must sound within the tolerance before it counts as tuned (FR-1.2).
  public var holdSeconds: Double
  /// Reference pitch A4 in hertz before the owner changes it (FR-2.3).
  public var referencePitchDefault: Double
  /// Reference pitches the settings offer, in hertz (FR-2.3).
  public var referencePitchRange: ClosedRange<Double>
  /// Samples the pitch detector analyses at once (TS-2.2).
  public var windowSize: Int
  /// RMS level below which a window counts as silence (TS-2.2).
  public var minimumLevel: Float
  /// Semitones around the target in which the detector searches (TS-2.2).
  public var searchSemitones: Double
  /// Normalised difference above which a sound has no clear pitch (TS-2.2).
  public var aperiodicityThreshold: Double
  /// Cut-off of the detector's low-pass filter as a multiple of the target (TS-2.2).
  public var lowPassFactor: Double
  /// Samples the waveform shows (TS-3.1).
  public var waveformSamples: Int
  /// Length of the reference tone in seconds (FR-3.3).
  public var toneSeconds: Double
  /// Peak amplitude of the reference tone, 0 to 1 (TS-3.3).
  public var toneAmplitude: Float
  /// Length of the fade in and out of the reference tone in seconds (TS-3.3).
  public var toneFadeSeconds: Double
  /// Seconds after the reference tone during which no reading counts (FR-3.3).
  public var toneMuteSeconds: Double
  /// Seconds the splash screen shows (FR-3.5).
  public var splashSeconds: Double

  /// The configuration of the app.
  public static let `default` = TunerConfiguration(
    toleranceCents: 5,
    holdSeconds: 1,
    referencePitchDefault: 440,
    referencePitchRange: 415...466,
    windowSize: 4096,
    minimumLevel: 0.005,
    searchSemitones: 3,
    aperiodicityThreshold: 0.25,
    lowPassFactor: 2,
    waveformSamples: 2048,
    toneSeconds: 2,
    toneAmplitude: 0.3,
    toneFadeSeconds: 0.02,
    toneMuteSeconds: 0.3,
    splashSeconds: 2
  )
}
