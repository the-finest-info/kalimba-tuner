import Foundation

/// One tine of the kalimba with its note and its engraving.
public struct Key: Identifiable, Hashable, Sendable {
  /// 1 for the leftmost tine, counting to the right.
  public let position: Int
  public let note: Note
  /// The engraved number, 1 (C) to 7 (B).
  public let number: Int
  /// The engraved dots: positive above the number, negative below.
  public let octaveDots: Int

  public var id: Int { position }
  /// The engraved letter.
  public var letter: String { note.letter.rawValue }
  /// Dots above the number.
  public var dotsAbove: Int { max(octaveDots, 0) }
  /// Dots below the number.
  public var dotsBelow: Int { max(-octaveDots, 0) }

  /// The target frequency for a reference pitch A4 in hertz.
  public func target(referencePitch: Double) -> Double {
    note.frequency(referencePitch: referencePitch)
  }
}

/// Why a layout cannot be used.
public enum LayoutError: Error, Equatable {
  case note(String)
  case keyCount(expected: Int, actual: Int)
  case position(expected: Int, actual: Int)
  case letter(position: Int)
  case missingResource
}

/// The keys of the kalimba from left to right, in the stakeholder's format (SPEC.md §3.2).
public struct KalimbaLayout: Sendable {
  public let keys: [Key]

  /// Decodes and checks a layout.
  public init(data: Data) throws {
    let file = try JSONDecoder().decode(LayoutFile.self, from: data)
    guard file.keys.count == file.keyCount else {
      throw LayoutError.keyCount(expected: file.keyCount, actual: file.keys.count)
    }
    keys = try file.keys.enumerated().map { index, entry in
      guard entry.position == index + 1 else {
        throw LayoutError.position(expected: index + 1, actual: entry.position)
      }
      let note = try Note(name: entry.note)
      guard note.letter.rawValue == entry.letter else {
        throw LayoutError.letter(position: entry.position)
      }
      return Key(
        position: entry.position, note: note, number: entry.number, octaveDots: entry.octaveDots)
    }
  }

  /// The layout of the stakeholder's kalimba, from the resource of TunerCore.
  public static func bundled() throws -> KalimbaLayout {
    guard let url = TunerCoreResources.layoutURL else { throw LayoutError.missingResource }
    return try KalimbaLayout(data: Data(contentsOf: url))
  }

  /// The key at a position, or nil.
  public func key(at position: Int) -> Key? {
    keys.indices.contains(position - 1) ? keys[position - 1] : nil
  }
}

/// The JSON format of SPEC.md §3.2; the descriptive fields are ignored.
private struct LayoutFile: Decodable {
  struct Entry: Decodable {
    let position: Int
    let note: String
    let letter: String
    let number: Int
    let octaveDots: Int
  }
  let keyCount: Int
  let keys: [Entry]
}
