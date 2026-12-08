import Foundation

/// Writes 16-bit PCM WAV files, independent of the code under test.
public enum WaveFile {
  /// Writes interleaved channels of equal length, values from -1 to 1.
  public static func write(channels: [[Float]], sampleRate: Int, to url: URL) throws {
    let frames = channels.first?.count ?? 0
    let channelCount = channels.count
    let dataSize = frames * channelCount * 2
    var data = Data()
    func append<T: FixedWidthInteger>(_ value: T) {
      withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
    }
    data.append(contentsOf: Array("RIFF".utf8))
    append(UInt32(36 + dataSize))
    data.append(contentsOf: Array("WAVEfmt ".utf8))
    append(UInt32(16))
    append(UInt16(1))
    append(UInt16(channelCount))
    append(UInt32(sampleRate))
    append(UInt32(sampleRate * channelCount * 2))
    append(UInt16(channelCount * 2))
    append(UInt16(16))
    data.append(contentsOf: Array("data".utf8))
    append(UInt32(dataSize))
    for frame in 0..<frames {
      for channel in channels {
        let clamped = max(-1, min(1, channel[frame]))
        append(Int16((clamped * 32767).rounded()))
      }
    }
    try data.write(to: url)
  }
}
