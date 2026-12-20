import Foundation

/// The `search` request. See `docs/ch04-05-ui-protocol.md` in the espanso repo.
public struct SearchRequest: Decodable, Sendable {
    public var protocolVersion: Int
    public var title: String
    public var hint: String?
    public var items: [SearchItem]

    private enum CodingKeys: String, CodingKey {
        case protocolVersion = "protocol_version"
        case title
        case hint
        case items
    }

    public init(protocolVersion: Int = 1, title: String = "espanso", hint: String? = nil, items: [SearchItem]) {
        self.protocolVersion = protocolVersion
        self.title = title
        self.hint = hint
        self.items = items
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        protocolVersion = try container.decodeIfPresent(Int.self, forKey: .protocolVersion) ?? 1
        title = try container.decodeIfPresent(String.self, forKey: .title) ?? "espanso"
        hint = try container.decodeIfPresent(String.self, forKey: .hint)
        items = try container.decode([SearchItem].self, forKey: .items)
    }
}

public struct SearchItem: Decodable, Identifiable, Hashable, Sendable {
    public var id: String
    public var label: String
    public var trigger: String?
    public var searchTerms: [String]
    /// Whether this is one of espanso's own commands.
    public var isBuiltin: Bool
    /// Path of the file that defines the match, if espanso sent it.
    public var source: String?

    private enum CodingKeys: String, CodingKey {
        case id, label, trigger
        case searchTerms = "search_terms"
        case isBuiltin = "is_builtin"
        case source
    }

    public init(
        id: String, label: String, trigger: String? = nil, searchTerms: [String] = [],
        isBuiltin: Bool = false, source: String? = nil
    ) {
        self.id = id
        self.label = label
        self.trigger = trigger
        self.searchTerms = searchTerms
        self.isBuiltin = isBuiltin
        self.source = source
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        label = try container.decode(String.self, forKey: .label)
        trigger = try container.decodeIfPresent(String.self, forKey: .trigger)
        searchTerms = try container.decodeIfPresent([String].self, forKey: .searchTerms) ?? []
        isBuiltin = try container.decodeIfPresent(Bool.self, forKey: .isBuiltin) ?? false
        source = try container.decodeIfPresent(String.self, forKey: .source)
    }

    /// The label in a single line.
    public var displayLabel: String {
        label.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    public var sourceName: String {
        source.map { ($0 as NSString).lastPathComponent } ?? ""
    }

    public var hasTrigger: Bool { !(trigger?.isEmpty ?? true) }
}

/// The answer. `selected` is nil if the user cancelled.
public struct SearchResponse: Encodable, Sendable {
    public var selected: String?

    public init(selected: String?) {
        self.selected = selected
    }
}
