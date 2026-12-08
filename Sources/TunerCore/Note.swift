import Foundation

/// The letter of a natural note.
public enum NoteLetter: String, CaseIterable, Sendable {
  case c = "C"
  case d = "D"
  case e = "E"
  case f = "F"
  case g = "G"
  case a = "A"
  case b = "B"

  /// Semitones above C.
  public var pitchClass: Int {
    switch self {
    case .c: 0
    case .d: 2
    case .e: 4
    case .f: 5
    case .g: 7
    case .a: 9
    case .b: 11
    }
  }
}

/// A natural note in scientific pitch notation (C4 is middle C).
public struct Note: Hashable, Sendable {
  public let letter: NoteLetter
  public let octave: Int

  public init(letter: NoteLetter, octave: Int) {
    self.letter = letter
    self.octave = octave
  }

  /// Parses a name like "E6".
  public init(name: String) throws {
    guard let first = name.first, let letter = NoteLetter(rawValue: String(first)),
      let octave = Int(name.dropFirst()), String(octave) == name.dropFirst()
    else {
      throw LayoutError.note(name)
    }
    self.init(letter: letter, octave: octave)
  }

  /// The name, like "E6".
  public var name: String { "\(letter.rawValue)\(octave)" }

  /// The MIDI note number (A4 = 69).
  public var midiNumber: Int { 12 * (octave + 1) + letter.pitchClass }

  /// The equal-tempered frequency in hertz for a reference pitch A4 in hertz.
  public func frequency(referencePitch: Double) -> Double {
    referencePitch * pow(2, Double(midiNumber - 69) / 12)
  }
}
