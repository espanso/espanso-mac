import Testing
@testable import EspansoUICore

@Suite
struct SearchViewModelTests {
    private func makeRequest() -> SearchRequest {
        SearchRequest(items: [
            SearchItem(id: "1", label: "Banana"),
            SearchItem(id: "2", label: "Apple"),
            SearchItem(id: "3", label: "Cherry"),
        ])
    }

    @Test
    func itemsAreSortedByLabel() {
        let viewModel = SearchViewModel(request: makeRequest())
        #expect(viewModel.results.map(\.label) == ["Apple", "Banana", "Cherry"])
        #expect(viewModel.selectedIndex == 0)
    }

    @Test
    func selectionWrapsAround() {
        let viewModel = SearchViewModel(request: makeRequest())

        viewModel.selectPrevious()
        #expect(viewModel.selectedIndex == 2)

        viewModel.selectNext()
        #expect(viewModel.selectedIndex == 0)
    }

    @Test
    func submitReportsTheHighlightedItem() {
        let viewModel = SearchViewModel(request: makeRequest())
        var answer: String??
        viewModel.onClose = { answer = $0 }

        viewModel.selectNext()
        viewModel.submit()

        #expect(answer == "1")
    }

    @Test
    func cancelReportsNil() {
        let viewModel = SearchViewModel(request: makeRequest())
        var answer: String??
        viewModel.onClose = { answer = $0 }

        viewModel.cancel()

        #expect(answer == .some(nil))
    }

    @Test
    func queryFiltersResultsAndResetsSelection() {
        let viewModel = SearchViewModel(request: makeRequest())

        viewModel.query = "apple"

        #expect(viewModel.results.map(\.label) == ["Apple"])
        #expect(viewModel.selectedIndex == 0)
    }

    @Test
    func noResultsWhenQueryMatchesNothing() {
        let viewModel = SearchViewModel(request: makeRequest())

        viewModel.query = "zzz"

        #expect(viewModel.hasNoResults)
        #expect(viewModel.selectedIndex == -1)
    }
}
