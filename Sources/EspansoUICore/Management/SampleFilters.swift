/// Filters the sample matches list, for the Matches view's search field and kind pills.
public enum SampleMatchFilter {
    public static func apply(to matches: [SampleMatch], query: String, kind: SampleMatch.Kind?) -> [SampleMatch] {
        matches.filter { match in
            (kind == nil || match.kind == kind) && textMatches(query, in: match)
        }
    }

    private static func textMatches(_ query: String, in match: SampleMatch) -> Bool {
        guard !query.isEmpty else { return true }
        return match.trigger.localizedCaseInsensitiveContains(query)
            || match.replacement.localizedCaseInsensitiveContains(query)
    }
}

/// Filters the sample log lines, for the Diagnostics & Logs view's filter field.
public enum SampleLogFilter {
    public static func apply(to lines: [SampleLogLine], query: String) -> [SampleLogLine] {
        guard !query.isEmpty else { return lines }
        return lines.filter { $0.message.localizedCaseInsensitiveContains(query) }
    }
}
