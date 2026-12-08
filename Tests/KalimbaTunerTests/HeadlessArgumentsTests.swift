import Foundation
import Testing

@testable import KalimbaTuner

@Test func parsesTheFileAndTheReferencePitch() throws {
  let parsed = try #require(
    HeadlessArguments(["--audio-file", "/tmp/a.wav", "--reference-pitch", "432"]))
  #expect(parsed.audioFile.path == "/tmp/a.wav")
  #expect(parsed.referencePitch == 432)
}

@Test func theReferencePitchIsOptional() throws {
  let parsed = try #require(HeadlessArguments(["--audio-file", "a.wav"]))
  #expect(parsed.referencePitch == nil)
}

@Test(arguments: [
  [], ["--audio-file"], ["--reference-pitch", "440"],
  ["--audio-file", "a.wav", "--reference-pitch", "x"],
  ["--audio-file", "a.wav", "--unknown"],
])
func rejectsWrongArguments(arguments: [String]) {
  #expect(HeadlessArguments(arguments) == nil)
}

@Test func eventsRoundTheirCents() {
  #expect(HeadlessEvent.rounded(12.3456) == 12.35)
}
