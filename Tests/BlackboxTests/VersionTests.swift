import Testing

@Test func printsItsVersion() throws {
  let result = try command("--version")
  #expect(result.status == 0)
  #expect(result.output.hasPrefix("kalimba-tuner "))
}
