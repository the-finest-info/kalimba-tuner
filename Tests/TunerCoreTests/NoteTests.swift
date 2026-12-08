import Testing
import TunerCore

@Test(arguments: [
  (Note(letter: .c, octave: 4), 60),
  (Note(letter: .a, octave: 4), 69),
  (Note(letter: .f, octave: 3), 53),
  (Note(letter: .e, octave: 6), 88),
])
func midiNumbers(note: Note, midi: Int) {
  #expect(note.midiNumber == midi)
}

@Test func targetsAtConcertPitch() {
  #expect(abs(Note(letter: .f, octave: 3).frequency(referencePitch: 440) - 174.614) < 0.001)
  #expect(abs(Note(letter: .e, octave: 6).frequency(referencePitch: 440) - 1318.510) < 0.001)
  #expect(Note(letter: .a, octave: 4).frequency(referencePitch: 440) == 440)
}

@Test func targetsFollowTheReferencePitch() {
  let note = Note(letter: .f, octave: 3)
  let ratio = note.frequency(referencePitch: 432) / note.frequency(referencePitch: 440)
  #expect(abs(ratio - 432.0 / 440.0) < 1e-12)
}

@Test(arguments: ["D6", "F3", "A3", "C4"])
func namesRoundTrip(name: String) throws {
  #expect(try Note(name: name).name == name)
}

@Test(arguments: ["", "H4", "C", "Cx", "C#4"])
func rejectsMalformedNames(name: String) {
  #expect(throws: LayoutError.self) { try Note(name: name) }
}
