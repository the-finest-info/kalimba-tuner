import Foundation

let arguments = Array(CommandLine.arguments.dropFirst())
if arguments == ["--version"] {
  print("kalimba-tuner \(AppVersion.current)")
  exit(0)
}
if arguments.first == "--headless" {
  exit(Headless.run(Array(arguments.dropFirst())))
}
KalimbaTunerApp.main()
