import Testing
@testable import EspansoUICore

@Suite
struct SampleMatchFilterTests {
    private let matches = ManagementSampleData.matches

    @Test
    func emptyQueryAndNoKindReturnsEveryMatch() {
        #expect(SampleMatchFilter.apply(to: matches, query: "", kind: nil) == matches)
    }

    @Test
    func queryMatchesTheTrigger() {
        let result = SampleMatchFilter.apply(to: matches, query: "eml", kind: nil)

        #expect(result.map(\.trigger) == [":eml"])
    }

    @Test
    func queryMatchesTheReplacementAndIsCaseInsensitive() {
        let result = SampleMatchFilter.apply(to: matches, query: "ALEX", kind: nil)

        #expect(result.map(\.trigger) == [":sig"])
    }

    @Test
    func kindAloneFiltersToThatKind() {
        let result = SampleMatchFilter.apply(to: matches, query: "", kind: .cursor)

        #expect(result.map(\.trigger) == [":date"])
    }

    @Test
    func queryAndKindCombine() {
        let result = SampleMatchFilter.apply(to: matches, query: "today", kind: .text)

        #expect(result.isEmpty)
    }
}

@Suite
struct SampleLogFilterTests {
    private let lines = ManagementSampleData.logLines

    @Test
    func emptyQueryReturnsEveryLine() {
        #expect(SampleLogFilter.apply(to: lines, query: "") == lines)
    }

    @Test
    func queryFiltersCaseInsensitivelyByMessage() {
        let result = SampleLogFilter.apply(to: lines, query: "SHRUG")

        #expect(result.map(\.id) == [5])
    }

    @Test
    func queryWithNoMatchesReturnsNothing() {
        #expect(SampleLogFilter.apply(to: lines, query: "nonexistent").isEmpty)
    }
}
