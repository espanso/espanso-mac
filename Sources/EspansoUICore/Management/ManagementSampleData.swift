/// Static, sample data for the management window's visual shell. There's no real config
/// parsing or persistence yet — every view here shows the same fixed data, purely to stand in
/// for what will eventually come from espanso's own match files and settings.
public enum ManagementSampleData {
    /// Sample version of the espanso CLI/daemon itself — a different, separately-versioned
    /// project from espanso-mac (see `espansoMacVersion`), so this isn't derived from git here.
    public static let cliVersion = "2.5.0"

    public static let matches: [SampleMatch] = [
        SampleMatch(trigger: ":eml", kind: .text, replacement: "forosypaginas@example.com", file: "base.yml"),
        SampleMatch(trigger: ":addr", kind: .text, replacement: "221B Baker Street, London", file: "base.yml"),
        SampleMatch(trigger: ":sig", kind: .text, replacement: "Best regards,\nAlex Rivera", file: "work.yml"),
        SampleMatch(trigger: ":meeting", kind: .form, replacement: "Hi [[name]], this is about [[topic]]", file: "work.yml"),
        SampleMatch(trigger: ":date", kind: .cursor, replacement: "{{today}} — $|$", file: "base.yml"),
        SampleMatch(trigger: ":shrug", kind: .text, replacement: "¯\\_(ツ)_/¯", file: "fun.yml"),
    ]

    public static let variables: [SampleVariable] = [
        SampleVariable(name: "{{today}}", kind: "Date extension", detail: "Format %Y-%m-%d → 2026-12-24", file: "base.yml"),
        SampleVariable(name: "{{clipboard}}", kind: "Clipboard extension", detail: "Inserts current macOS pasteboard text", file: "Built-in"),
        SampleVariable(name: "{{my_name}}", kind: "Echo extension", detail: "Value: Alex Rivera", file: "work.yml"),
    ]

    public static let packages: [SamplePackage] = [
        SamplePackage(name: "emoji-pack", author: "espanso-hub", summary: "Common emoji shortcodes, e.g. :smile:", installed: true),
        SamplePackage(name: "html-utils", author: "federicoterzi", summary: "HTML entity and tag snippets", installed: true),
        SamplePackage(name: "git-commands", author: "community", summary: "Common git command triggers", installed: false),
        SamplePackage(name: "lorem-ipsum", author: "community", summary: "Placeholder text generators", installed: false),
    ]

    public static let appRules: [SampleAppRule] = [
        SampleAppRule(appName: "Slack", bundleID: "com.tinyspeck.slackmacgap", detail: "Disable :shrug: expansion", enabled: true),
        SampleAppRule(appName: "Terminal", bundleID: "com.apple.Terminal", detail: "Force clipboard injection backend", enabled: true),
        SampleAppRule(appName: "1Password", bundleID: "com.1password.1password", detail: "Disable espanso entirely", enabled: false),
    ]

    public static let logLines: [SampleLogLine] = [
        SampleLogLine(id: 1, level: .info, message: "espanso daemon started, version \(cliVersion)"),
        SampleLogLine(id: 2, level: .info, message: "loaded 3 match files, 6 matches, 3 global variables"),
        SampleLogLine(id: 3, level: .warn, message: "app rule for com.1password.1password disables espanso while active"),
        SampleLogLine(id: 4, level: .info, message: "detected active window: Slack"),
        SampleLogLine(id: 5, level: .error, message: "failed to parse fun.yml: duplicate trigger \":shrug\""),
        SampleLogLine(id: 6, level: .info, message: "config reloaded in 12ms"),
    ]
}

public struct SampleMatch: Identifiable, Hashable, Sendable {
    public enum Kind: String, CaseIterable, Sendable { case text = "Text", form = "Form", cursor = "Cursor" }

    public var id: String { trigger }
    public let trigger: String
    public let kind: Kind
    public let replacement: String
    public let file: String

    public init(trigger: String, kind: Kind, replacement: String, file: String) {
        self.trigger = trigger
        self.kind = kind
        self.replacement = replacement
        self.file = file
    }
}

public struct SampleVariable: Identifiable, Sendable {
    public var id: String { name }
    public let name: String
    public let kind: String
    public let detail: String
    public let file: String
}

public struct SamplePackage: Identifiable, Sendable {
    public var id: String { name }
    public let name: String
    public let author: String
    public let summary: String
    public let installed: Bool
}

public struct SampleAppRule: Identifiable, Sendable {
    public var id: String { bundleID }
    public let appName: String
    public let bundleID: String
    public let detail: String
    public let enabled: Bool
}

public struct SampleLogLine: Identifiable, Equatable, Sendable {
    public enum Level: String, Sendable { case info = "INFO", warn = "WARN", error = "ERROR" }

    public let id: Int
    public let level: Level
    public let message: String
}
