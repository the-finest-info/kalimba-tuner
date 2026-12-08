import Testing
import TunerCore

private let generator = SineGenerator(
  frequency: 440, sampleRate: 48_000, amplitude: 0.3, duration: 1, fade: 0.02)

@Test func lastsTheDuration() {
  #expect(generator.totalFrames == 48_000)
}

@Test func hasTheFrequency() {
  let samples = generator.render(count: 48_000, from: 0)
  let crossings = zip(samples, samples.dropFirst()).filter { $0 < 0 && $1 >= 0 }.count
  #expect(abs(crossings - 440) <= 1)
}

@Test func reachesTheAmplitudeBetweenTheFades() {
  let samples = generator.render(count: 4_800, from: 20_000)
  #expect(abs((samples.map(abs).max() ?? 0) - 0.3) < 0.001)
}

@Test func fadesInAndOut() {
  #expect(generator.render(count: 1, from: 0) == [0])
  let start = generator.render(count: 480, from: 0).map(abs).max() ?? 0
  #expect(start < 0.16)
  let end = generator.render(count: 480, from: 48_000 - 480).map(abs).max() ?? 0
  #expect(end < 0.16)
}

@Test func isSilentAfterTheEnd() {
  #expect(generator.render(count: 100, from: 48_000).allSatisfy { $0 == 0 })
}
