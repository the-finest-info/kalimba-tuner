import Foundation
import Testing
import TunerCore

/// The repository root, from the location of this file.
private let repositoryRoot = URL(fileURLWithPath: #filePath)
  .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

@Test func theBundledLayoutIsTheStakeholdersFile() throws {
  let stakeholder = repositoryRoot.appending(path: "specification/stakeholder/kalimba-keys.json")
  let bundled = try #require(TunerCoreResources.layoutURL)
  #expect(try Data(contentsOf: bundled) == Data(contentsOf: stakeholder))
}

@Test func theBundledLayoutHas21KeysFromLeftToRight() throws {
  let layout = try KalimbaLayout.bundled()
  #expect(layout.keys.count == 21)
  #expect(layout.keys.map(\.position) == Array(1...21))
  #expect(
    layout.keys.map(\.note.name).joined(separator: " ")
      == "D6 B5 G5 E5 C5 A4 F4 D4 B3 G3 F3 A3 C4 E4 G4 B4 D5 F5 A5 C6 E6")
}

@Test func labelsAsEngraved() throws {
  let layout = try KalimbaLayout.bundled()
  let rightmost = try #require(layout.key(at: 21))
  #expect(rightmost.letter == "E")
  #expect(rightmost.number == 3)
  #expect(rightmost.dotsAbove == 2)
  #expect(rightmost.dotsBelow == 0)
  #expect(rightmost.note.name == "E6")
  let rightOfCentre = try #require(layout.key(at: 12))
  #expect(rightOfCentre.letter == "A")
  #expect(rightOfCentre.number == 6)
  #expect(rightOfCentre.dotsAbove == 0)
  #expect(rightOfCentre.dotsBelow == 1)
  #expect(rightOfCentre.note.name == "A3")
}

private func layout(_ json: String) throws -> KalimbaLayout {
  try KalimbaLayout(data: Data(json.utf8))
}

private let oneKey =
  #"{ "position": 1, "note": "C4", "letter": "C", "number": 1, "octaveDots": 0 }"#

@Test func rejectsAWrongKeyCount() {
  #expect(throws: LayoutError.keyCount(expected: 2, actual: 1)) {
    try layout(#"{ "keyCount": 2, "keys": [\#(oneKey)] }"#)
  }
}

@Test func rejectsPositionsOutOfOrder() {
  let second = #"{ "position": 3, "note": "D4", "letter": "D", "number": 2, "octaveDots": 0 }"#
  #expect(throws: LayoutError.position(expected: 2, actual: 3)) {
    try layout(#"{ "keyCount": 2, "keys": [\#(oneKey), \#(second)] }"#)
  }
}

@Test func rejectsALetterThatDoesNotMatchTheNote() {
  let wrong = #"{ "position": 1, "note": "C4", "letter": "D", "number": 2, "octaveDots": 0 }"#
  #expect(throws: LayoutError.letter(position: 1)) {
    try layout(#"{ "keyCount": 1, "keys": [\#(wrong)] }"#)
  }
}
