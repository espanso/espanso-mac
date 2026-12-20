import Foundation

/// The first message of the `wizard` conversation. See `docs/ch04-05-ui-protocol.md` in the
/// espanso repo. Unlike the other windows, this one is a conversation: every message after this
/// is one line of `WizardAction` or `WizardReply`, over the same stdin/stdout.
public struct WizardRequest: Decodable, Sendable {
    public var protocolVersion: Int
    /// Version of espanso.
    public var version: String
    /// The pages to show, in order. Strings, because there can be unknown ones (for example,
    /// `wrong_edition`, which is Linux-only).
    public var pages: [String]

    private enum CodingKeys: String, CodingKey {
        case protocolVersion = "protocol_version"
        case version
        case pages
    }

    public init(protocolVersion: Int = 1, version: String, pages: [String]) {
        self.protocolVersion = protocolVersion
        self.version = version
        self.pages = pages
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        protocolVersion = try container.decodeIfPresent(Int.self, forKey: .protocolVersion) ?? 1
        version = try container.decode(String.self, forKey: .version)
        pages = try container.decode([String].self, forKey: .pages)
    }
}

/// The pages that espanso can ask for on macOS. `wrong_edition` is Linux-only, so it's never
/// parsed into one of these.
public enum WizardPage: Sendable, Equatable {
    case welcome
    case moveBundle
    case autoStart
    case addToPath
    case accessibility

    public init?(wireValue: String) {
        switch wireValue {
        case "welcome": self = .welcome
        case "move_bundle": self = .moveBundle
        case "auto_start": self = .autoStart
        case "add_to_path": self = .addToPath
        case "accessibility": self = .accessibility
        default: return nil
        }
    }
}

/// What the wizard asks espanso to do. There is no reply to `.complete`: exit right after
/// sending it.
public struct WizardAction: Encodable, Equatable, Sendable {
    public let action: String
    public var enabled: Bool?

    private enum CodingKeys: String, CodingKey {
        case action
        case enabled
    }

    public static func setAutoStart(_ enabled: Bool) -> WizardAction {
        WizardAction(action: "set_auto_start", enabled: enabled)
    }

    public static let addToPath = WizardAction(action: "add_to_path")
    public static let promptAccessibility = WizardAction(action: "prompt_accessibility")
    public static let checkAccessibility = WizardAction(action: "check_accessibility")
    public static let complete = WizardAction(action: "complete")

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(action, forKey: .action)
        try container.encodeIfPresent(enabled, forKey: .enabled)
    }

    /// Writes the action as a line of JSON to the given handle, and flushes.
    public func write(to handle: FileHandle = .standardOutput) {
        guard let data = try? JSONEncoder().encode(self) else { return }
        handle.write(data)
        handle.write(Data([0x0A]))
    }
}

/// The result of an action, except `.complete`. For `check_accessibility`, `ok` means the
/// permission is granted, not that the action itself succeeded.
public struct WizardReply: Decodable, Sendable {
    public var ok: Bool
    public var error: String?

    public init(ok: Bool, error: String? = nil) {
        self.ok = ok
        self.error = error
    }
}
