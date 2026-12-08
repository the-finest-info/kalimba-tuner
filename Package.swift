// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "kalimba-tuner",
  platforms: [.macOS(.v14)],
  products: [
    .executable(name: "KalimbaTuner", targets: ["KalimbaTuner"])
  ],
  targets: [
    .target(name: "TunerCore", resources: [.copy("Resources/kalimba-keys.json")]),
    .target(name: "TunerAudio", dependencies: ["TunerCore"]),
    .executableTarget(
      name: "KalimbaTuner", dependencies: ["TunerCore", "TunerAudio"],
      resources: [
        .copy("Resources/kalimba-picture-bg.png"), .copy("Resources/splash-screen.png"),
        .copy("Resources/tine-geometry.json"),
      ]),
    .target(name: "TunerTestSupport"),
    .testTarget(name: "TunerCoreTests", dependencies: ["TunerCore", "TunerTestSupport"]),
    .testTarget(name: "TunerAudioTests", dependencies: ["TunerAudio", "TunerTestSupport"]),
    .testTarget(
      name: "KalimbaTunerTests",
      dependencies: ["KalimbaTuner", "TunerCore", "TunerAudio", "TunerTestSupport"]),
    .testTarget(name: "BlackboxTests", dependencies: ["TunerTestSupport"]),
  ]
)
