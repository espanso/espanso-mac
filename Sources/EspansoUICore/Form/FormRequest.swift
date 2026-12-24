import Foundation

/// The request for the `form` window. See `docs/ch04-05-ui-protocol.md` in the espanso repo.
public struct FormRequest: Decodable, Sendable {
    public var protocolVersion: Int
    public var title: String
    public var layout: String
    /// Options of the fields, by name. A field referenced in `layout` but missing here is a
    /// plain, single-line text field with no default.
    public var fields: [String: FormFieldConfig]
    public var maxFormWidth: Int
    public var maxFormHeight: Int

    private enum CodingKeys: String, CodingKey {
        case protocolVersion = "protocol_version"
        case title, layout, fields
        case maxFormWidth = "max_form_width"
        case maxFormHeight = "max_form_height"
    }

    public init(
        protocolVersion: Int = 1,
        title: String = "espanso",
        layout: String,
        fields: [String: FormFieldConfig] = [:],
        maxFormWidth: Int = 700,
        maxFormHeight: Int = 500
    ) {
        self.protocolVersion = protocolVersion
        self.title = title
        self.layout = layout
        self.fields = fields
        self.maxFormWidth = maxFormWidth
        self.maxFormHeight = maxFormHeight
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        protocolVersion = try container.decodeIfPresent(Int.self, forKey: .protocolVersion) ?? 1
        title = try container.decodeIfPresent(String.self, forKey: .title) ?? "espanso"
        layout = try container.decode(String.self, forKey: .layout)
        fields = try container.decodeIfPresent([String: FormFieldConfig].self, forKey: .fields) ?? [:]
        maxFormWidth = try container.decodeIfPresent(Int.self, forKey: .maxFormWidth) ?? 700
        maxFormHeight = try container.decodeIfPresent(Int.self, forKey: .maxFormHeight) ?? 500
    }
}

/// What kind of control a field shows, and the options that go with it.
public enum FormFieldType: Equatable, Sendable {
    case text(multiline: Bool)
    case choice(values: [String])
    case list(values: [String], separator: String)
}

public struct FormFieldConfig: Equatable, Sendable {
    public var type: FormFieldType
    /// A string in every case, even for `list`, where it's the preselected values joined by
    /// `separator`.
    public var defaultValue: String

    public init(type: FormFieldType, defaultValue: String = "") {
        self.type = type
        self.defaultValue = defaultValue
    }

    public static func text(multiline: Bool = false, default defaultValue: String = "") -> FormFieldConfig {
        FormFieldConfig(type: .text(multiline: multiline), defaultValue: defaultValue)
    }
}

extension FormFieldConfig: Decodable {
    private enum CodingKeys: String, CodingKey {
        case type
        case `default`
        case multiline
        case values
        case separator
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let typeName = try container.decodeIfPresent(String.self, forKey: .type) ?? "text"
        let defaultValue = try container.decodeIfPresent(String.self, forKey: .default) ?? ""

        switch typeName {
        case "choice":
            let values = try container.decodeIfPresent([String].self, forKey: .values) ?? []
            type = .choice(values: values)
        case "list":
            let values = try container.decodeIfPresent([String].self, forKey: .values) ?? []
            let separator = try container.decodeIfPresent(String.self, forKey: .separator) ?? ", "
            type = .list(values: values, separator: separator)
        default:
            let multiline = try container.decodeIfPresent(Bool.self, forKey: .multiline) ?? false
            type = .text(multiline: multiline)
        }
        self.defaultValue = defaultValue
    }
}
