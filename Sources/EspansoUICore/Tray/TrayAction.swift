import Foundation

/// What the flyout asks espanso to do. There is no reply.
public struct TrayAction: Encodable, Equatable, Sendable {
    public let action: String

    public static let enable = TrayAction(action: "enable")
    public static let disable = TrayAction(action: "disable")
    public static let openSearch = TrayAction(action: "open_search")
    public static let openConfigFolder = TrayAction(action: "open_config_folder")
    public static let showLogs = TrayAction(action: "show_logs")
    public static let restart = TrayAction(action: "restart")
    public static let exit = TrayAction(action: "exit")
    /// Opens the Secure Input troubleshooting page. Only sent when `secureInputApp` is present.
    public static let explainSecureInput = TrayAction(action: "explain_secure_input")
    /// Runs `espanso workaround secure-input`. Only sent when `secureInputApp` is present.
    public static let fixSecureInput = TrayAction(action: "fix_secure_input")

    /// Writes the action as a line of JSON to the given handle, and flushes.
    public func write(to handle: FileHandle = .standardOutput) {
        guard let data = try? JSONEncoder().encode(self) else { return }
        handle.write(data)
        handle.write(Data([0x0A]))
    }
}
