/// The `tray` request. See `docs/ch04-05-ui-protocol.md` in the espanso repo.
public struct TrayRequest: Decodable, Sendable {
    public var protocolVersion: Int
    /// Version of espanso.
    public var version: String
    /// Whether espanso expands what the user types.
    public var enabled: Bool
    /// Name of the application currently holding `SecureInput`, if any. Optional field: absent
    /// on other platforms, and on older versions of espanso.
    public var secureInputApp: String?

    private enum CodingKeys: String, CodingKey {
        case protocolVersion = "protocol_version"
        case version
        case enabled
        case secureInputApp = "secure_input_app"
    }

    public init(protocolVersion: Int = 1, version: String, enabled: Bool, secureInputApp: String? = nil) {
        self.protocolVersion = protocolVersion
        self.version = version
        self.enabled = enabled
        self.secureInputApp = secureInputApp
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        protocolVersion = try container.decodeIfPresent(Int.self, forKey: .protocolVersion) ?? 1
        version = try container.decode(String.self, forKey: .version)
        enabled = try container.decode(Bool.self, forKey: .enabled)
        secureInputApp = try container.decodeIfPresent(String.self, forKey: .secureInputApp)
    }
}
