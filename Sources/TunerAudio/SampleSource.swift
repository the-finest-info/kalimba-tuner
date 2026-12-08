/// Delivers sound as mono samples (TS-2.3, LF-1).
public protocol SampleSource: AnyObject {
  /// Samples per second; valid once the source has started.
  var sampleRate: Double { get }
  /// Starts delivering samples to the handler, on an audio thread.
  func start(_ handler: @escaping @Sendable ([Float]) -> Void) throws
  /// Stops delivering samples.
  func stop()
}

/// Why sound could not be read or played.
public enum AudioError: Error, Equatable {
  case device(Int32)
  case unreadableFile
}
