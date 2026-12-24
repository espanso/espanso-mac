import Foundation

/// `espanso-ui <subcommand> ...`, following the UI protocol in
/// `docs/ch04-05-ui-protocol.md` of the espanso repo. With no arguments, opens the management
/// window instead (not yet implemented).
let arguments = CommandLine.arguments.dropFirst()

switch arguments.first {
case "tray":
    try TrayCommand.run()
case "search":
    try SearchCommand.run()
case "troubleshoot":
    try TroubleshootCommand.run()
case "welcome":
    try WelcomeCommand.run()
case "wizard":
    try WizardCommand.run()
case "textview":
    try TextviewCommand.run(arguments: Array(arguments.dropFirst()))
case "form":
    try FormCommand.run()
case nil:
    FileHandle.standardError.write(Data("management window not implemented yet\n".utf8))
    exit(1)
case let .some(subcommand):
    FileHandle.standardError.write(Data("unknown subcommand: \(subcommand)\n".utf8))
    exit(1)
}
