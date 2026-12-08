import Foundation
import Testing
import TunerCore

@Test func findsTheKeyLayout() throws {
  let url = try #require(TunerCoreResources.layoutURL)
  #expect(url.lastPathComponent == "kalimba-keys.json")
}

@Test func returnsNilForAMissingResource() {
  #expect(
    ResourceLocator.url(forResource: "missing", withExtension: "json", fallback: .main) == nil)
}

@Test func theDefaultToleranceIsFiveCents() {
  #expect(TunerConfiguration.default.toleranceCents == 5)
}
