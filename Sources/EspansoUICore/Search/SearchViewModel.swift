import Observation

@Observable
public final class SearchViewModel {
    private let items: [SearchItem]

    public let title: String
    public let hint: String

    /// Called once, with the id of the chosen item, or nil if the user cancelled.
    public var onClose: ((String?) -> Void)?

    public var query: String = "" {
        didSet {
            guard query != oldValue else { return }
            updateResults()
        }
    }

    public private(set) var results: [SearchItem] = []

    /// Index of the highlighted item in `results`, or -1 if there is none.
    public var selectedIndex: Int = -1

    public var hasNoResults: Bool { results.isEmpty }

    public var resultCountText: String {
        results.count == 1 ? "1 result" : "\(results.count) results"
    }

    public init(request: SearchRequest) {
        title = request.title
        hint = request.hint ?? "Search"
        // espanso sends the items in no particular order.
        items = request.items.sorted { $0.label < $1.label }
        updateResults()
    }

    public func selectNext() { moveSelection(by: 1) }
    public func selectPrevious() { moveSelection(by: -1) }

    /// Chooses the highlighted item.
    public func submit() { submit(at: selectedIndex) }

    /// Chooses the item at `index`. Does nothing if there isn't one.
    public func submit(at index: Int) {
        guard results.indices.contains(index) else { return }
        onClose?(results[index].id)
    }

    public func cancel() {
        onClose?(nil)
    }

    private func updateResults() {
        results = SearchFilter.apply(items, query: query)
        selectedIndex = results.isEmpty ? -1 : 0
    }

    private func moveSelection(by offset: Int) {
        guard !results.isEmpty else { return }
        selectedIndex = (max(selectedIndex, 0) + offset + results.count) % results.count
    }
}
