/// The `welcome` request. See `docs/ch04-05-ui-protocol.md` in the espanso repo. There is no
/// answer: espanso doesn't wait for the window to close, except when `isAlreadyRunning` is true.
public struct WelcomeRequest: Decodable, Sendable {
    public var protocolVersion: Int
    /// Whether the user tried to start espanso, but it was already running.
    public var isAlreadyRunning: Bool

    private enum CodingKeys: String, CodingKey {
        case protocolVersion = "protocol_version"
        case isAlreadyRunning = "is_already_running"
    }

    public init(protocolVersion: Int = 1, isAlreadyRunning: Bool) {
        self.protocolVersion = protocolVersion
        self.isAlreadyRunning = isAlreadyRunning
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        protocolVersion = try container.decodeIfPresent(Int.self, forKey: .protocolVersion) ?? 1
        isAlreadyRunning = try container.decode(Bool.self, forKey: .isAlreadyRunning)
    }
}
