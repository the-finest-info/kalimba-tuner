import AVFoundation

/// The microphone permission of macOS.
public enum MicrophonePermission {
  /// Asks for the permission when it is not decided yet; true when it is granted.
  public static func request() async -> Bool {
    await AVCaptureDevice.requestAccess(for: .audio)
  }
}
