import Foundation

/// The `troubleshoot` request. See `docs/ch04-05-ui-protocol.md` in the espanso repo.
public struct TroubleshootRequest: Decodable, Sendable {
    public var protocolVersion: Int
    /// Whether espanso can't work until the problem is fixed.
    public var isFatalError: Bool
    /// The problems, grouped by file.
    public var errorSets: [ErrorSet]

    private enum CodingKeys: String, CodingKey {
        case protocolVersion = "protocol_version"
        case isFatalError = "is_fatal_error"
        case errorSets = "error_sets"
    }

    public init(protocolVersion: Int = 1, isFatalError: Bool, errorSets: [ErrorSet]) {
        self.protocolVersion = protocolVersion
        self.isFatalError = isFatalError
        self.errorSets = errorSets
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        protocolVersion = try container.decodeIfPresent(Int.self, forKey: .protocolVersion) ?? 1
        isFatalError = try container.decode(Bool.self, forKey: .isFatalError)
        errorSets = try container.decode([ErrorSet].self, forKey: .errorSets)
    }
}

/// The problems found in one file, or in none in particular.
public struct ErrorSet: Decodable, Sendable {
    /// Path of the file, or nil if the problem isn't in a specific one. It might not exist, when
    /// the problem is that it's missing.
    public var file: String?
    public var errors: [ConfigError]

    public init(file: String? = nil, errors: [ConfigError]) {
        self.file = file
        self.errors = errors
    }
}

/// One problem, which can have several lines.
public struct ConfigError: Decodable, Sendable {
    /// `"error"` or `"warning"`.
    public var level: String
    public var message: String

    public init(level: String, message: String) {
        self.level = level
        self.message = message
    }

    public var isWarning: Bool { level == "warning" }
}

/// What the window writes to stdout each time the user changes "don't show again".
public struct TroubleshootAnswer: Encodable, Sendable {
    public var dontShowAgain: Bool

    private enum CodingKeys: String, CodingKey {
        case dontShowAgain = "dont_show_again"
    }

    public init(dontShowAgain: Bool) {
        self.dontShowAgain = dontShowAgain
    }

    /// Writes the answer as a line of JSON to the given handle, and flushes.
    public func write(to handle: FileHandle = .standardOutput) {
        guard let data = try? JSONEncoder().encode(self) else { return }
        handle.write(data)
        handle.write(Data([0x0A]))
    }
}
