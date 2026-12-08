import AVFoundation
import AudioToolbox

/// The sound of an audio input: an AVAudioEngine tap on channel 0 (TS-2.3).
public final class MicrophoneSource: SampleSource, @unchecked Sendable {
  private let engine = AVAudioEngine()
  private let deviceUID: String?
  private let bufferSize: AVAudioFrameCount

  /// A source for the device with the UID, or the system's default input for nil.
  public init(deviceUID: String?, bufferSize: Int) {
    self.deviceUID = deviceUID
    self.bufferSize = AVAudioFrameCount(bufferSize)
  }

  public var sampleRate: Double { engine.inputNode.outputFormat(forBus: 0).sampleRate }

  public func start(_ handler: @escaping @Sendable ([Float]) -> Void) throws {
    if let deviceUID, let device = AudioInputDevices.deviceID(forUID: deviceUID) {
      try use(device)
    }
    let tap: AVAudioNodeTapBlock = { buffer, _ in
      guard let channel = buffer.floatChannelData?[0] else { return }
      handler(Array(UnsafeBufferPointer(start: channel, count: Int(buffer.frameLength))))
    }
    let input = engine.inputNode
    input.installTap(
      onBus: 0, bufferSize: bufferSize, format: input.outputFormat(forBus: 0), block: tap)
    engine.prepare()
    try engine.start()
  }

  public func stop() {
    engine.inputNode.removeTap(onBus: 0)
    engine.stop()
  }

  private func use(_ device: AudioDeviceID) throws {
    guard let unit = engine.inputNode.audioUnit else { return }
    var id = device
    let status = AudioUnitSetProperty(
      unit, kAudioOutputUnitProperty_CurrentDevice, kAudioUnitScope_Global, 0, &id,
      UInt32(MemoryLayout<AudioDeviceID>.size))
    guard status == noErr else { throw AudioError.device(status) }
  }
}
