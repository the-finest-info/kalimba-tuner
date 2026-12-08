import Foundation
import Testing

/// What a run of the built app wrote and returned.
struct CommandResult {
  let status: Int32
  let output: String
  let error: String
}

/// Runs the built app as a separate process; `make blackbox` passes its path in
/// `BLACKBOX_COMMAND`.
func command(_ arguments: String...) throws -> CommandResult {
  try command(arguments)
}

/// Runs the built app as a separate process with the given arguments.
func command(_ arguments: [String]) throws -> CommandResult {
  let path = try #require(
    ProcessInfo.processInfo.environment["BLACKBOX_COMMAND"],
    "run the blackbox tests with make blackbox")
  let process = Process()
  process.executableURL = URL(fileURLWithPath: path)
  process.arguments = arguments
  let output = Pipe()
  let error = Pipe()
  process.standardOutput = output
  process.standardError = error
  try process.run()
  let outputData = output.fileHandleForReading.readDataToEndOfFile()
  let errorData = error.fileHandleForReading.readDataToEndOfFile()
  process.waitUntilExit()
  return CommandResult(
    status: process.terminationStatus,
    output: try #require(String(bytes: outputData, encoding: .utf8)),
    error: try #require(String(bytes: errorData, encoding: .utf8)))
}
