import Observation

/// Drives the tray flyout: the state of espanso, and the actions the user can choose.
@Observable
public final class TrayViewModel {
    private let send: (TrayAction) -> Void

    /// Called once, with the action to send when the window closes (or none).
    public var onClose: ((TrayAction?) -> Void)?

    /// Changing it doesn't close the flyout.
    public var isEnabled: Bool {
        didSet {
            guard isEnabled != oldValue else { return }
            send(isEnabled ? .enable : .disable)
        }
    }

    /// Set once the user chooses an action that closes the flyout. Not sent before, because the
    /// search has to open over the app that the user was working in.
    public private(set) var finalAction: TrayAction?

    public let version: String
    public let hasVersion: Bool
    public let hasUpdate: Bool
    public let updateText: String

    /// Name of the app holding Secure Input, or nil if it's free. macOS only.
    public let secureInputApp: String?
    public var hasSecureInputWarning: Bool { secureInputApp != nil }

    public var status: String { isEnabled ? "Espanso is enabled" : "Espanso is disabled" }

    /// - Parameters:
    ///   - request: The state of espanso.
    ///   - updateVersion: Version of the update to offer, or nil.
    ///   - send: Sends an action while the flyout is open.
    public init(request: TrayRequest, updateVersion: String? = nil, send: @escaping (TrayAction) -> Void) {
        self.send = send
        self.isEnabled = request.enabled
        self.version = request.version.isEmpty ? "" : "Version \(request.version)"
        self.hasVersion = !request.version.isEmpty
        self.hasUpdate = updateVersion != nil
        self.updateText = updateVersion.map { "Update to \($0)" } ?? ""
        self.secureInputApp = request.secureInputApp
    }

    public func openSearch() { closeWith(.openSearch) }
    public func openConfigFolder() { closeWith(.openConfigFolder) }
    public func showLogs() { closeWith(.showLogs) }
    public func restart() { closeWith(.restart) }
    public func exit() { closeWith(.exit) }
    public func explainSecureInput() { closeWith(.explainSecureInput) }
    public func fixSecureInput() { closeWith(.fixSecureInput) }

    /// Closes without sending any action.
    public func dismiss() {
        onClose?(finalAction)
    }

    private func closeWith(_ action: TrayAction) {
        if finalAction == nil {
            finalAction = action
        }
        onClose?(finalAction)
    }
}
