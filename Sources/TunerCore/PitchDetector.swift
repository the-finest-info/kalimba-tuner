import Foundation

/// A measured pitch.
public struct PitchReading: Sendable, Equatable {
  /// The fundamental frequency in hertz.
  public let frequency: Double
  /// 1 for a perfectly periodic sound, towards 0 for none.
  public let clarity: Double
}

/// Finds the fundamental frequency of a window of samples near a target (TS-2.2, ADR-2): a
/// low-pass filter against inharmonic overtones, then YIN's difference function normalised by
/// the energy of the compared segments, searched in a band of periods around the target.
public struct PitchDetector: Sendable {
  public let sampleRate: Double
  public let configuration: TunerConfiguration

  public init(sampleRate: Double, configuration: TunerConfiguration) {
    self.sampleRate = sampleRate
    self.configuration = configuration
  }

  /// The pitch of the last `windowSize` samples near the target, or nil without a clear one.
  public func detect(_ samples: [Float], around target: Double) -> PitchReading? {
    let size = configuration.windowSize
    guard samples.count >= size, target > 0 else { return nil }
    let window = Array(samples.suffix(size))
    guard rms(window) >= configuration.minimumLevel else { return nil }
    let factor = pow(2, configuration.searchSemitones / 12)
    let shortest = max(2, Int((sampleRate / (target * factor)).rounded(.down)))
    let longest = Int((sampleRate / (target / factor)).rounded(.up))
    let cutoff = target * configuration.lowPassFactor
    let settle = Int((4 * sampleRate / cutoff).rounded(.up))
    let length = size - settle - longest
    guard shortest < longest, length > longest else { return nil }
    let filtered = LowPass.apply(window, cutoff: cutoff, sampleRate: sampleRate)
    return filtered.withUnsafeBufferPointer { buffer in
      period(
        in: UnsafeBufferPointer(rebasing: buffer[settle...]), from: shortest, to: longest,
        length: length)
    }
  }

  /// The period with the smallest normalised difference in the band, interpolated.
  private func period(
    in x: UnsafeBufferPointer<Float>, from shortest: Int, to longest: Int, length: Int
  ) -> PitchReading? {
    var difference = [Double](repeating: 0, count: longest - shortest + 1)
    var normalised = [Double](repeating: 1, count: longest - shortest + 1)
    for t in shortest...longest {
      var d = 0.0
      var m = 0.0
      for j in 0..<length {
        let p = Double(x[j])
        let q = Double(x[j + t])
        d += (p - q) * (p - q)
        m += p * p + q * q
      }
      difference[t - shortest] = d
      normalised[t - shortest] = m > 0 ? d / m : 1
    }
    guard let best = normalised.indices.min(by: { normalised[$0] < normalised[$1] }),
      best > 0, best < normalised.count - 1,
      normalised[best] <= configuration.aperiodicityThreshold
    else { return nil }
    let below = difference[best - 1]
    let centre = difference[best]
    let above = difference[best + 1]
    let curvature = below - 2 * centre + above
    let offset = curvature > 0 ? 0.5 * (below - above) / curvature : 0
    let p = Double(shortest + best) + offset
    return PitchReading(frequency: sampleRate / p, clarity: 1 - normalised[best])
  }

  private func rms(_ window: [Float]) -> Float {
    let sum = window.reduce(Float(0)) { $0 + $1 * $1 }
    return (sum / Float(window.count)).squareRoot()
  }
}

/// A fourth-order low-pass filter: two second-order Butterworth sections (RBJ cookbook).
enum LowPass {
  static func apply(_ input: [Float], cutoff: Double, sampleRate: Double) -> [Float] {
    let omega = 2 * Double.pi * min(cutoff, sampleRate * 0.45) / sampleRate
    let alpha = sin(omega) / (2 * 0.5.squareRoot())
    let a0 = 1 + alpha
    let b0 = (1 - cos(omega)) / 2 / a0
    let b1 = (1 - cos(omega)) / a0
    let a1 = -2 * cos(omega) / a0
    let a2 = (1 - alpha) / a0
    var signal = input.map(Double.init)
    for _ in 0..<2 {
      var x1 = 0.0
      var x2 = 0.0
      var y1 = 0.0
      var y2 = 0.0
      for index in signal.indices {
        let x0 = signal[index]
        let y0 = b0 * x0 + b1 * x1 + b0 * x2 - a1 * y1 - a2 * y2
        x2 = x1
        x1 = x0
        y2 = y1
        y1 = y0
        signal[index] = y0
      }
    }
    return signal.map { Float($0) }
  }
}
