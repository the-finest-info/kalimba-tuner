import TunerCore

/// Collects samples and runs the detector every quarter window (TS-3.1); used on one queue.
final class Analyzer {
  /// A detector result with the time of the last sample it used, in seconds of the stream.
  struct Analysis {
    let frequency: Double?
    let time: Double
  }

  private let configuration: TunerConfiguration
  private var detector: PitchDetector?
  private var buffer: [Float] = []
  private var pending = 0
  private var total = 0
  /// The current target frequency in hertz.
  var target: Double = 0

  init(configuration: TunerConfiguration) {
    self.configuration = configuration
  }

  /// The samples per second; samples before it is set are ignored.
  var sampleRate: Double = 0 {
    didSet {
      detector =
        sampleRate > 0 ? PitchDetector(sampleRate: sampleRate, configuration: configuration) : nil
    }
  }

  /// The last samples for the waveform.
  var waveform: [Float] { Array(buffer.suffix(configuration.waveformSamples)) }

  /// Appends samples and returns the analyses that became due.
  func append(_ samples: [Float]) -> [Analysis] {
    guard let detector else { return [] }
    let size = configuration.windowSize
    let hop = size / 4
    var analyses: [Analysis] = []
    for sample in samples {
      buffer.append(sample)
      total += 1
      pending += 1
      if pending >= hop, buffer.count >= size {
        pending = 0
        let window = Array(buffer.suffix(size))
        let reading = detector.detect(window, around: target)
        analyses.append(Analysis(frequency: reading?.frequency, time: Double(total) / sampleRate))
      }
    }
    let keep = max(size, configuration.waveformSamples)
    if buffer.count > 2 * keep {
      buffer.removeFirst(buffer.count - keep)
    }
    return analyses
  }
}
