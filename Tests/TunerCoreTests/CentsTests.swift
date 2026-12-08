import Foundation
import Testing
import TunerCore

@Test func anOctaveHas1200Cents() {
  #expect(abs(Cents.deviation(frequency: 880, target: 440) - 1200) < 1e-9)
}

@Test func signFollowsTheDirection() {
  let target = 440.0
  #expect(Cents.deviation(frequency: target * pow(2, 10.0 / 1200), target: target) > 9.999)
  #expect(Cents.deviation(frequency: target * pow(2, -10.0 / 1200), target: target) < -9.999)
  #expect(Cents.deviation(frequency: target, target: target) == 0)
}
