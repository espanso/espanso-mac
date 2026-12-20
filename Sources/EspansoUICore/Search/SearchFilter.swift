import Foundation

/// Finds items like modulo does, so that searches give the same results.
public enum SearchFilter {
    private static let commandPrefix: Character = ">"

    /// Returns the items that contain every word of the query, ignoring case. espanso's own
    /// commands are only found by queries that start with `>`, which find nothing else.
    public static func apply(_ items: [SearchItem], query: String) -> [SearchItem] {
        let wantsCommands = query.first == commandPrefix
        let keywords = query.drop { $0 == commandPrefix }
            .split(whereSeparator: \.isWhitespace)
            .map(String.init)

        return items.filter { item in
            item.isBuiltin == wantsCommands && keywords.allSatisfy { contains(item, $0) }
        }
    }

    private static func contains(_ item: SearchItem, _ keyword: String) -> Bool {
        item.label.localizedCaseInsensitiveContains(keyword)
            || (item.trigger?.localizedCaseInsensitiveContains(keyword) ?? false)
            || item.searchTerms.contains { $0.localizedCaseInsensitiveContains(keyword) }
    }
}
