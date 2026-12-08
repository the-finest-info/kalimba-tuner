import Testing
import TunerAudio

private let builtIn = AudioInputDevice(
  uid: "built-in", name: "MacBook Microphone", isBuiltIn: true)
private let usb = AudioInputDevice(uid: "usb", name: "USB Microphone", isBuiltIn: false)

@Test func prefersTheSavedDevice() {
  #expect(AudioInputDevices.preferred(savedUID: "usb", among: [builtIn, usb]) == usb)
}

@Test func fallsBackToTheBuiltInDevice() {
  #expect(AudioInputDevices.preferred(savedUID: "gone", among: [usb, builtIn]) == builtIn)
  #expect(AudioInputDevices.preferred(savedUID: nil, among: [usb, builtIn]) == builtIn)
}

@Test func withoutABuiltInDeviceItIsTheSystemDefault() {
  #expect(AudioInputDevices.preferred(savedUID: "gone", among: [usb]) == nil)
}

@Test func listingTheDevicesWorksWithoutAnyDevice() {
  let devices = AudioInputDevices.all()
  #expect(devices.allSatisfy { !$0.uid.isEmpty && !$0.name.isEmpty })
}
