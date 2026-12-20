import EspansoUICore
import SwiftUI

struct SearchView: View {
    @Bindable var viewModel: SearchViewModel
    @FocusState private var isSearchFieldFocused: Bool

    var body: some View {
        GlassEffectContainer {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 18))
                        .foregroundStyle(.secondary)
                    TextField(viewModel.hint, text: $viewModel.query)
                        .textFieldStyle(.plain)
                        .font(.system(size: 20))
                        .focused($isSearchFieldFocused)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .onAppear { isSearchFieldFocused = true }

                Divider()

                if viewModel.hasNoResults {
                    VStack(spacing: 6) {
                        Text("No results")
                            .font(.system(size: 15, weight: .semibold))
                        Text("Nothing matched \"\(viewModel.query)\".")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(Array(viewModel.results.enumerated()), id: \.element.id) { index, item in
                            SearchResultRow(item: item)
                                .listRowBackground(rowBackground(isSelected: index == viewModel.selectedIndex))
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 2, leading: 10, bottom: 2, trailing: 10))
                                .contentShape(Rectangle())
                                .onTapGesture { viewModel.selectedIndex = index }
                                .onTapGesture(count: 2) { viewModel.submit(at: index) }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }

                Divider()

                HStack {
                    HStack(spacing: 14) {
                        hint("↑↓", "Navigate")
                        hint("↵", "Select")
                        hint("⌥1–9", "Quick select")
                        hint("⎋", "Close")
                    }
                    Spacer()
                    Text(viewModel.resultCountText)
                }
                .font(.system(size: 11.5))
                .foregroundStyle(.tertiary)
                .padding(.horizontal, 18)
                .padding(.vertical, 9)
            }
            .frame(width: 680, height: 430)
        }
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func rowBackground(isSelected: Bool) -> some View {
        RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(isSelected ? Color.primary.opacity(0.1) : .clear)
    }

    private func hint(_ key: String, _ label: String) -> some View {
        HStack(spacing: 4) {
            Text(key).fontWeight(.bold)
            Text(label)
        }
    }
}

private struct SearchResultRow: View {
    let item: SearchItem

    var body: some View {
        HStack(spacing: 10) {
            if item.hasTrigger {
                Text(item.trigger ?? "")
                    .font(.system(.caption, design: .monospaced).weight(.semibold))
                    .lineLimit(1)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3)
                    .foregroundStyle(Color.accentColor)
                    .background(Color.accentColor.opacity(0.18), in: Capsule())
                    .overlay(Capsule().strokeBorder(Color.accentColor.opacity(0.4)))
            }
            Text(item.displayLabel)
                .font(.system(size: 13.5, weight: .medium))
                .lineLimit(1)
            Spacer()
            if !item.sourceName.isEmpty {
                Text(item.sourceName)
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(.quaternary, in: Capsule())
            }
        }
        .padding(.vertical, 7)
    }
}
