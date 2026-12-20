import Foundation

/// `espanso-ui <subcommand> ...`, following the UI protocol in
/// `docs/ch04-05-ui-protocol.md` of the espanso repo. With no arguments, opens the management
/// window instead (not yet implemented).
let arguments = CommandLine.arguments.dropFirst()

switch arguments.first {
case "tray":
    try await Task { @MainActor in try TrayCommand.run() }.value
case "search":
    try await Task { @MainActor in try SearchCommand.run() }.value
case "troubleshoot":
    try await Task { @MainActor in try TroubleshootCommand.run() }.value
case "welcome":
    try await Task { @MainActor in try WelcomeCommand.run() }.value
case nil:
    FileHandle.standardError.write(Data("management window not implemented yet\n".utf8))
    exit(1)
case let .some(subcommand):
    FileHandle.standardError.write(Data("unknown subcommand: \(subcommand)\n".utf8))
    exit(1)
}
