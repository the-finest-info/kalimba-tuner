/// Where a key stands in the session.
public enum KeyStatus: String, Sendable {
  case pending, tuned, skipped
}

/// The outcome of one key.
public struct KeyResult: Sendable, Equatable {
  public var status: KeyStatus = .pending
  /// The last deviation measured on the key, in cents.
  public var lastDeviation: Double?
}

/// Which way to adjust the current tine (FR-2.4): a longer tine sounds lower.
public enum AdjustmentHint: Sendable, Equatable {
  case none, lengthen, shorten
}

/// What a step of the session changed.
public enum SessionEvent: Sendable, Equatable {
  case reading(position: Int, cents: Double)
  case tuned(position: Int, cents: Double)
  case currentKeyChanged(position: Int)
  case finished
}

/// The guided tuning (TS-1.1): the current key, when it is tuned, navigation and results.
/// Time is a parameter, so the same code runs live and on files; use it on one thread.
public final class TuningSession {
  public let layout: KalimbaLayout
  public let configuration: TunerConfiguration
  /// The reference pitch A4 in hertz; the targets follow it.
  public var referencePitch: Double

  public private(set) var currentPosition = 1
  /// One result per key, from left to right.
  public private(set) var results: [KeyResult]
  /// Seconds the current key has sounded within the tolerance.
  public private(set) var heldSeconds = 0.0
  public private(set) var isFinished = false
  /// The deviation of the last reading, or nil without one.
  public private(set) var lastDeviation: Double?
  public private(set) var hint = AdjustmentHint.none
  /// The time of the previous reading when it was within the tolerance.
  private var previousInTolerance: Double?

  public init(layout: KalimbaLayout, configuration: TunerConfiguration, referencePitch: Double) {
    self.layout = layout
    self.configuration = configuration
    self.referencePitch = referencePitch
    results = Array(repeating: KeyResult(), count: layout.keys.count)
  }

  public var currentKey: Key { layout.keys[currentPosition - 1] }
  public var targetFrequency: Double { currentKey.target(referencePitch: referencePitch) }
  /// Whether the last reading is within the tolerance (FR-2.2).
  public var inTune: Bool { lastDeviation.map(isInTolerance) ?? false }

  /// Takes a reading (a frequency, or nil without a clear pitch) at a time in seconds.
  public func handle(frequency: Double?, at time: Double) -> [SessionEvent] {
    guard !isFinished else { return [] }
    guard let frequency else {
      lastDeviation = nil
      hint = .none
      previousInTolerance = nil
      return []
    }
    let deviation = Cents.deviation(frequency: frequency, target: targetFrequency)
    lastDeviation = deviation
    results[currentPosition - 1].lastDeviation = deviation
    var events: [SessionEvent] = [.reading(position: currentPosition, cents: deviation)]
    guard isInTolerance(deviation) else {
      heldSeconds = 0
      previousInTolerance = nil
      hint = deviation > 0 ? .lengthen : .shorten
      return events
    }
    hint = .none
    if let previous = previousInTolerance {
      heldSeconds += time - previous
    }
    previousInTolerance = time
    if heldSeconds >= configuration.holdSeconds {
      results[currentPosition - 1].status = .tuned
      events.append(.tuned(position: currentPosition, cents: deviation))
      events += advance()
    }
    return events
  }

  /// Makes a key the current one (FR-1.3).
  public func select(_ position: Int) -> [SessionEvent] {
    guard layout.key(at: position) != nil else { return [] }
    isFinished = false
    return moveTo(position)
  }

  /// Makes the key to the left the current one; nothing on the leftmost key.
  public func previous() -> [SessionEvent] {
    guard currentPosition > 1 else { return [] }
    isFinished = false
    return moveTo(currentPosition - 1)
  }

  /// Leaves the current key untuned and moves on.
  public func skip() -> [SessionEvent] {
    guard !isFinished else { return [] }
    if results[currentPosition - 1].status != .tuned {
      results[currentPosition - 1].status = .skipped
    }
    return advance()
  }

  /// Starts a new round at the leftmost key (FR-1.4).
  public func restart() -> [SessionEvent] {
    results = Array(repeating: KeyResult(), count: layout.keys.count)
    isFinished = false
    return moveTo(1)
  }

  private func isInTolerance(_ deviation: Double) -> Bool {
    abs(deviation) <= configuration.toleranceCents + 1e-9
  }

  private func advance() -> [SessionEvent] {
    guard currentPosition < layout.keys.count else {
      resetMeasurement()
      isFinished = true
      return [.finished]
    }
    return moveTo(currentPosition + 1)
  }

  private func moveTo(_ position: Int) -> [SessionEvent] {
    currentPosition = position
    resetMeasurement()
    return [.currentKeyChanged(position: position)]
  }

  private func resetMeasurement() {
    heldSeconds = 0
    previousInTolerance = nil
    lastDeviation = nil
    hint = .none
  }
}
