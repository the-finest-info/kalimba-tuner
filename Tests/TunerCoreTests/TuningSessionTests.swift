import Foundation
import Testing
import TunerCore

private let configuration = TunerConfiguration.default

private func session() throws -> TuningSession {
  TuningSession(
    layout: try KalimbaLayout.bundled(), configuration: configuration, referencePitch: 440)
}

/// The frequency of the current key, a number of cents away.
private func frequency(_ session: TuningSession, cents: Double) -> Double {
  session.targetFrequency * pow(2, cents / 1200)
}

/// Feeds readings at a deviation every 20 ms from a start time for a duration; returns the
/// events and the time after the last reading.
@discardableResult
private func feed(
  _ session: TuningSession, cents: Double?, from start: Double, seconds: Double
) -> (events: [SessionEvent], end: Double) {
  var events: [SessionEvent] = []
  var time = start
  while time <= start + seconds + 1e-9 {
    events += session.handle(frequency: cents.map { frequency(session, cents: $0) }, at: time)
    time += 0.02
  }
  return (events, time)
}

@Test func startsAtTheLeftmostKey() throws {
  let session = try session()
  #expect(session.currentPosition == 1)
  #expect(session.currentKey.note.name == "D6")
  #expect(!session.isFinished)
}

@Test func tunesAfterTheHoldTimeAndMovesOn() throws {
  let session = try session()
  let (events, _) = feed(session, cents: 1, from: 0, seconds: configuration.holdSeconds + 0.1)
  #expect(events.contains(.currentKeyChanged(position: 2)))
  #expect(session.currentPosition == 2)
  #expect(session.results[0].status == .tuned)
  #expect(events.contains { if case .tuned(1, _) = $0 { true } else { false } })
}

@Test func countsTheHoldTimeAcrossPlucksWithSilence() throws {
  let session = try session()
  var (_, time) = feed(session, cents: 2, from: 0, seconds: 0.6)
  (_, time) = feed(session, cents: nil, from: time, seconds: 2)
  #expect(session.currentPosition == 1)
  feed(session, cents: 2, from: time, seconds: 0.6)
  #expect(session.currentPosition == 2)
}

@Test func aReadingOutOfToleranceStartsAgain() throws {
  let session = try session()
  var (_, time) = feed(session, cents: 2, from: 0, seconds: 0.8)
  (_, time) = feed(session, cents: 20, from: time, seconds: 0.02)
  #expect(session.heldSeconds == 0)
  feed(session, cents: 2, from: time, seconds: 0.5)
  #expect(session.currentPosition == 1)
}

@Test func aSingleReadingDoesNotMoveOn() throws {
  let session = try session()
  _ = session.handle(frequency: frequency(session, cents: 0), at: 0)
  _ = session.handle(frequency: nil, at: 5)
  #expect(session.currentPosition == 1)
}

@Test(arguments: [(5.0, true), (-5.0, true), (5.1, false), (-5.1, false)])
func toleranceOfFiveCents(cents: Double, inTune: Bool) throws {
  let session = try session()
  _ = session.handle(frequency: frequency(session, cents: cents), at: 0)
  #expect(session.inTune == inTune)
  #expect(abs((session.lastDeviation ?? 0) - cents) < 1e-6)
}

@Test(arguments: [(12.0, AdjustmentHint.lengthen), (-12.0, .shorten), (3.0, .none)])
func hintDirection(cents: Double, hint: AdjustmentHint) throws {
  let session = try session()
  _ = session.handle(frequency: frequency(session, cents: cents), at: 0)
  #expect(session.hint == hint)
}

@Test func noReadingHasNoDeviationAndNoHint() throws {
  let session = try session()
  _ = session.handle(frequency: frequency(session, cents: 30), at: 0)
  _ = session.handle(frequency: nil, at: 0.02)
  #expect(session.lastDeviation == nil)
  #expect(session.hint == .none)
}

@Test func selectsAKeyAndContinuesToItsRight() throws {
  let session = try session()
  #expect(session.select(15) == [.currentKeyChanged(position: 15)])
  feed(session, cents: 0, from: 0, seconds: configuration.holdSeconds + 0.1)
  #expect(session.currentPosition == 16)
}

@Test func previousOnTheFirstKeyDoesNothing() throws {
  let session = try session()
  #expect(session.previous().isEmpty)
  #expect(session.currentPosition == 1)
  _ = session.select(5)
  #expect(session.previous() == [.currentKeyChanged(position: 4)])
}

@Test func skipLeavesTheKeyUntuned() throws {
  let session = try session()
  #expect(session.skip() == [.currentKeyChanged(position: 2)])
  #expect(session.results[0].status == .skipped)
}

@Test func finishesAfterTheRightmostKeyAndRestarts() throws {
  let session = try session()
  _ = session.select(21)
  #expect(session.skip() == [.finished])
  #expect(session.isFinished)
  #expect(session.handle(frequency: 1000, at: 0).isEmpty)
  #expect(session.restart() == [.currentKeyChanged(position: 1)])
  #expect(!session.isFinished)
  #expect(session.results.allSatisfy { $0.status == .pending })
}

@Test func sessionTargetsFollowTheReferencePitch() throws {
  let session = try session()
  let before = session.targetFrequency
  session.referencePitch = 432
  #expect(abs(session.targetFrequency / before - 432.0 / 440.0) < 1e-12)
}

@Test func theResultKeepsTheLastDeviation() throws {
  let session = try session()
  _ = session.handle(frequency: frequency(session, cents: 17), at: 0)
  _ = session.skip()
  #expect(abs((session.results[0].lastDeviation ?? 0) - 17) < 1e-6)
}
