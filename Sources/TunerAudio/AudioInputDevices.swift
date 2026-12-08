import CoreAudio

/// An audio input of the Mac.
public struct AudioInputDevice: Sendable, Equatable, Identifiable {
  public let uid: String
  public let name: String
  public let isBuiltIn: Bool
  public var id: String { uid }

  public init(uid: String, name: String, isBuiltIn: Bool) {
    self.uid = uid
    self.name = name
    self.isBuiltIn = isBuiltIn
  }
}

/// The audio inputs of the Mac, from Core Audio (TS-2.3).
public enum AudioInputDevices {
  /// Every device with input streams.
  public static func all() -> [AudioInputDevice] {
    deviceIDs().compactMap { id in
      guard inputChannels(id) > 0, let uid = string(id, kAudioDevicePropertyDeviceUID),
        let name = string(id, kAudioObjectPropertyName)
      else { return nil }
      return AudioInputDevice(
        uid: uid, name: name, isBuiltIn: transportType(id) == kAudioDeviceTransportTypeBuiltIn)
    }
  }

  /// The saved device if it is there, else the built-in input, else nil (the system default).
  public static func preferred(savedUID: String?, among devices: [AudioInputDevice])
    -> AudioInputDevice?
  {
    devices.first { $0.uid == savedUID } ?? devices.first(where: \.isBuiltIn)
  }

  static func deviceID(forUID uid: String) -> AudioDeviceID? {
    deviceIDs().first { string($0, kAudioDevicePropertyDeviceUID) == uid }
  }

  private static func address(_ selector: AudioObjectPropertySelector, input: Bool = false)
    -> AudioObjectPropertyAddress
  {
    AudioObjectPropertyAddress(
      mSelector: selector,
      mScope: input ? kAudioDevicePropertyScopeInput : kAudioObjectPropertyScopeGlobal,
      mElement: kAudioObjectPropertyElementMain)
  }

  private static func deviceIDs() -> [AudioDeviceID] {
    var address = address(kAudioHardwarePropertyDevices)
    var size: UInt32 = 0
    let system = AudioObjectID(kAudioObjectSystemObject)
    guard AudioObjectGetPropertyDataSize(system, &address, 0, nil, &size) == noErr else {
      return []
    }
    var ids = [AudioDeviceID](repeating: 0, count: Int(size) / MemoryLayout<AudioDeviceID>.size)
    guard AudioObjectGetPropertyData(system, &address, 0, nil, &size, &ids) == noErr else {
      return []
    }
    return ids
  }

  private static func string(_ id: AudioObjectID, _ selector: AudioObjectPropertySelector)
    -> String?
  {
    var address = address(selector)
    var value: Unmanaged<CFString>?
    var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
    guard AudioObjectGetPropertyData(id, &address, 0, nil, &size, &value) == noErr, let value
    else {
      return nil
    }
    return value.takeRetainedValue() as String
  }

  private static func transportType(_ id: AudioObjectID) -> UInt32 {
    var address = address(kAudioDevicePropertyTransportType)
    var value: UInt32 = 0
    var size = UInt32(MemoryLayout<UInt32>.size)
    return AudioObjectGetPropertyData(id, &address, 0, nil, &size, &value) == noErr ? value : 0
  }

  private static func inputChannels(_ id: AudioObjectID) -> Int {
    var address = address(kAudioDevicePropertyStreamConfiguration, input: true)
    var size: UInt32 = 0
    guard AudioObjectGetPropertyDataSize(id, &address, 0, nil, &size) == noErr, size > 0 else {
      return 0
    }
    let raw = UnsafeMutableRawPointer.allocate(
      byteCount: Int(size), alignment: MemoryLayout<AudioBufferList>.alignment)
    defer { raw.deallocate() }
    let list = raw.bindMemory(to: AudioBufferList.self, capacity: 1)
    guard AudioObjectGetPropertyData(id, &address, 0, nil, &size, list) == noErr else { return 0 }
    return UnsafeMutableAudioBufferListPointer(list).reduce(0) { $0 + Int($1.mNumberChannels) }
  }
}
