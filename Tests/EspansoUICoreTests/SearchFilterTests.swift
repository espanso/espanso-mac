import Testing
@testable import EspansoUICore

@Suite
struct SearchFilterTests {
    private let items = [
        SearchItem(id: "1", label: "Work signature", trigger: ":sig", searchTerms: ["signature"]),
        SearchItem(id: "2", label: "Home address", trigger: ":addr", searchTerms: ["address"]),
        SearchItem(id: "3", label: "Copy as Markdown", isBuiltin: true),
    ]

    @Test
    func emptyQueryReturnsAllNonBuiltinItems() {
        let results = SearchFilter.apply(items, query: "")
        #expect(results.map(\.id) == ["1", "2"])
    }

    @Test
    func matchesLabelTriggerOrSearchTerms() {
        #expect(SearchFilter.apply(items, query: "sig").map(\.id) == ["1"])
        #expect(SearchFilter.apply(items, query: "address").map(\.id) == ["2"])
        #expect(SearchFilter.apply(items, query: "SIGNATURE").map(\.id) == ["1"])
    }

    @Test
    func requiresEveryWordOfTheQuery() {
        #expect(SearchFilter.apply(items, query: "work sig").map(\.id) == ["1"])
        #expect(SearchFilter.apply(items, query: "work addr").isEmpty)
    }

    @Test
    func onlyACommandPrefixFindsBuiltins() {
        #expect(SearchFilter.apply(items, query: ">markdown").map(\.id) == ["3"])
        #expect(SearchFilter.apply(items, query: "markdown").isEmpty)
        #expect(SearchFilter.apply(items, query: ">").map(\.id) == ["3"])
    }
}
