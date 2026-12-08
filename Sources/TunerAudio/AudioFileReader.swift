import AVFoundation

/// Reads an audio file as mono samples (TS-2.3); the headless mode uses it instead of the
/// microphone.
public enum AudioFileReader {
  /// All samples of the file, the channels mixed, and its sample rate.
  public static func read(url: URL) throws -> (samples: [Float], sampleRate: Double) {
    let file = try AVAudioFile(forReading: url)
    let format = file.processingFormat
    guard
      let buffer = AVAudioPCMBuffer(
        pcmFormat: format, frameCapacity: AVAudioFrameCount(file.length))
    else { throw AudioError.unreadableFile }
    try file.read(into: buffer)
    guard let data = buffer.floatChannelData else { throw AudioError.unreadableFile }
    let channels = Int(format.channelCount)
    let count = Int(buffer.frameLength)
    var mono = [Float](repeating: 0, count: count)
    for channel in 0..<channels {
      for index in 0..<count {
        mono[index] += data[channel][index]
      }
    }
    if channels > 1 {
      let scale = 1 / Float(channels)
      mono = mono.map { $0 * scale }
    }
    return (mono, format.sampleRate)
  }
}
