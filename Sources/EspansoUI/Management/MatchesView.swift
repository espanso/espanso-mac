import EspansoUICore
import SwiftUI

struct MatchesView: View {
    private enum EditorMode: String, CaseIterable { case visual = "Visual", yaml = "YAML" }

    @Environment(\.showToast) private var showToast

    @State private var matches = ManagementSampleData.matches
    @State private var query = ""
    @State private var kind: SampleMatch.Kind?
    @State private var editorMode: EditorMode = .visual
    @State private var selection: SampleMatch?
    @State private var newMatchCount = 0

    private var filtered: [SampleMatch] {
        SampleMatchFilter.apply(to: matches, query: query, kind: kind)
    }

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            Divider()

            HStack(spacing: 0) {
                list
                    .frame(width: 280)
                Divider()
                inspector
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .onAppear { selection = filtered.first }
    }

    private var toolbar: some View {
        HStack {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Filter matches…", text: $query)
                    .textFieldStyle(.plain)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.quaternary.opacity(0.4), in: Capsule())
            .frame(width: 200)

            Picker("", selection: $kind) {
                Text("All").tag(SampleMatch.Kind?.none)
                ForEach(SampleMatch.Kind.allCases, id: \.self) { kind in
                    Text(kind.rawValue).tag(SampleMatch.Kind?.some(kind))
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(width: 240)

            Spacer()

            Picker("", selection: $editorMode) {
                ForEach(EditorMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(width: 140)

            Button("New Match", systemImage: "plus") {
                newMatchCount += 1
                let trigger = newMatchCount == 1 ? ":new" : ":new\(newMatchCount)"
                let match = SampleMatch(trigger: trigger, kind: .text, replacement: "Hello from Espanso!", file: "base.yml")
                matches.insert(match, at: 0)
                kind = nil
                query = ""
                selection = match
                showToast("Added new match \"\(trigger)\"")
            }
        }
        .padding(12)
    }

    private var list: some View {
        List(selection: $selection) {
            ForEach(filtered) { match in
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text(match.trigger).font(.system(.body, design: .monospaced)).bold()
                        Spacer()
                        Text(match.kind.rawValue)
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.quaternary, in: Capsule())
                    }
                    Text(match.replacement)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .tag(match)
                .padding(.vertical, 2)
            }
        }
        .listStyle(.sidebar)
    }

    @ViewBuilder
    private var inspector: some View {
        if let match = selection {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    switch editorMode {
                    case .visual:
                        LabeledContent("Trigger") {
                            Text(match.trigger).font(.system(.body, design: .monospaced))
                        }
                        LabeledContent("Kind") { Text(match.kind.rawValue) }
                        LabeledContent("Replacement") {
                            Text(match.replacement)
                                .font(.system(.body, design: .monospaced))
                                .textSelection(.enabled)
                        }
                        LabeledContent("File") { Text(match.file) }
                    case .yaml:
                        Text(yaml(for: match))
                            .font(.system(.body, design: .monospaced))
                            .textSelection(.enabled)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 8))
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        } else {
            ContentUnavailableView("No Match Selected", systemImage: "doc.text")
        }
    }

    private func yaml(for match: SampleMatch) -> String {
        """
        - trigger: "\(match.trigger)"
          replace: "\(match.replacement)"
        """
    }
}
