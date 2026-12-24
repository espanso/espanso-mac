/// One piece of a form's layout: either literal text, or the name of a field to show there.
public enum FormToken: Equatable, Sendable {
    case text(String)
    case field(String)
}

/// Parses a form's `layout` into rows of tokens: one row per non-empty line, split on `[[name]]`
/// (and the legacy `{{name}}` syntax) for the fields. Mirrors espanso-modulo's own parser, in
/// `espanso-modulo/src/form/parser/layout.rs`.
public enum FormLayout {
    public static func parse(_ layout: String) -> [[FormToken]] {
        layout
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .map(parseLine)
    }

    private static func parseLine(_ line: String) -> [FormToken] {
        var tokens: [FormToken] = []
        var pendingText = ""
        var remaining = Substring(line)

        while let marker = nextMarker(in: remaining) {
            let afterOpen = remaining[marker.open.upperBound...]
            guard let closeRange = afterOpen.range(of: marker.close) else {
                // No closing marker: the rest of the line is plain text.
                break
            }

            pendingText += remaining[remaining.startIndex..<marker.open.lowerBound]
            if !pendingText.isEmpty {
                tokens.append(.text(pendingText))
                pendingText = ""
            }

            let name = String(afterOpen[afterOpen.startIndex..<closeRange.lowerBound])
            tokens.append(.field(name))
            remaining = remaining[closeRange.upperBound...]
        }

        pendingText += remaining
        if !pendingText.isEmpty {
            tokens.append(.text(pendingText))
        }
        return tokens
    }

    /// The nearest `[[` or `{{` in `text`, whichever comes first, paired with its matching
    /// closing marker.
    private static func nextMarker(in text: Substring) -> (open: Range<Substring.Index>, close: String)? {
        let bracket = text.range(of: "[[")
        let brace = text.range(of: "{{")
        switch (bracket, brace) {
        case (nil, nil):
            return nil
        case let (bracket?, nil):
            return (bracket, "]]")
        case let (nil, brace?):
            return (brace, "}}")
        case let (bracket?, brace?):
            return bracket.lowerBound <= brace.lowerBound ? (bracket, "]]") : (brace, "}}")
        }
    }
}
