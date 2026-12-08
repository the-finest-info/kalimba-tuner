import Testing
import TunerCore

@testable import KalimbaTuner

@Test func hintTexts() {
  #expect(Texts.hint(.none) == nil)
  #expect(Texts.hint(.lengthen)?.hasPrefix("Too high: make the tine longer") == true)
  #expect(Texts.hint(.shorten)?.hasPrefix("Too low: make the tine shorter") == true)
}

@Test func centsAndVerdict() {
  #expect(Texts.cents(12.34) == "+12.3 cents")
  #expect(Texts.cents(-4) == "-4.0 cents")
  #expect(Texts.verdict(12, inTune: false) == "too high")
  #expect(Texts.verdict(-12, inTune: false) == "too low")
  #expect(Texts.verdict(3, inTune: true) == "in tune")
}

@Test func labelsOfTheRightmostTineAndTheTineRightOfTheCentre() throws {
  let layout = try KalimbaLayout.bundled()
  let rightmost = try #require(layout.key(at: 21))
  #expect(Texts.dots(rightmost.dotsAbove) == "••")
  #expect(Texts.dots(rightmost.dotsBelow).isEmpty)
  let rightOfCentre = try #require(layout.key(at: 12))
  #expect(Texts.dots(rightOfCentre.dotsBelow) == "•")
}

@Test func statusTexts() {
  #expect(Texts.status(.tuned) == "tuned")
  #expect(Texts.status(.skipped) == "skipped")
  #expect(Texts.status(.pending) == "not tuned")
}
