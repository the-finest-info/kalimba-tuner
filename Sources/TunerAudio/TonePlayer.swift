import AVFoundation
import TunerCore

/// Plays the reference tone (TS-3.3).
@MainActor
public protocol TonePlaying: AnyObject {
  var isPlaying: Bool { get }
  /// Plays the tone of a frequency, stopping one that still plays; the completion runs when it
  /// has ended.
  func play(frequency: Double, completion: @escaping @MainActor () -> Void)
  func stop()
}

/// The tone player: an AVAudioEngine with a source node rendering a SineGenerator.
@MainActor
public final class TonePlayer: TonePlaying {
  private let configuration: TunerConfiguration
  private let engine = AVAudioEngine()
  private var node: AVAudioSourceNode?
  private var token = 0

  public init(configuration: TunerConfiguration) {
    self.configuration = configuration
  }

  public private(set) var isPlaying = false

  public func play(frequency: Double, completion: @escaping @MainActor () -> Void) {
    stop()
    let sampleRate = engine.outputNode.outputFormat(forBus: 0).sampleRate
    guard sampleRate > 0,
      let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)
    else { return }
    let state = RenderState(
      generator: SineGenerator(
        frequency: frequency, sampleRate: sampleRate, configuration: configuration))
    let node = AVAudioSourceNode(format: format, renderBlock: state.render)
    engine.attach(node)
    engine.connect(node, to: engine.mainMixerNode, format: format)
    do {
      try engine.start()
    } catch {
      engine.detach(node)
      return
    }
    self.node = node
    isPlaying = true
    token += 1
    let current = token
    Task { @MainActor [weak self] in
      try? await Task.sleep(for: .seconds(self?.configuration.toneSeconds ?? 0))
      guard let self, self.token == current else { return }
      self.stop()
      completion()
    }
  }

  public func stop() {
    engine.stop()
    if let node {
      engine.detach(node)
    }
    node = nil
    isPlaying = false
  }
}

/// The position in the tone, advanced on the audio thread only.
private final class RenderState: @unchecked Sendable {
  private let generator: SineGenerator
  private var frame = 0

  init(generator: SineGenerator) {
    self.generator = generator
  }

  func render(
    _ silence: UnsafeMutablePointer<ObjCBool>, _ time: UnsafePointer<AudioTimeStamp>,
    _ count: AVAudioFrameCount, _ buffers: UnsafeMutablePointer<AudioBufferList>
  ) -> OSStatus {
    let samples = generator.render(count: Int(count), from: frame)
    frame += Int(count)
    for buffer in UnsafeMutableAudioBufferListPointer(buffers) {
      guard let data = buffer.mData?.assumingMemoryBound(to: Float.self) else { continue }
      for index in samples.indices {
        data[index] = samples[index]
      }
    }
    return noErr
  }
}
