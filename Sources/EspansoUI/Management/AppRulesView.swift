import EspansoUICore
import SwiftUI

struct AppRulesView: View {
    @Environment(\.showToast) private var showToast
    @State private var enabled: Set<String> = Set(
        ManagementSampleData.appRules.filter(\.enabled).map(\.id)
    )

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header

                VStack(spacing: 0) {
                    ForEach(Array(ManagementSampleData.appRules.enumerated()), id: \.element.id) { index, rule in
                        row(rule)
                        if index < ManagementSampleData.appRules.count - 1 {
                            Divider()
                        }
                    }
                }
                .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 10))
            }
            .padding(20)
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("App Rules").font(.title3).bold()
                Text("App-specific overrides in config/*.yml.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("Add Rule", systemImage: "plus") {
                showToast("New App Rule sheet opened")
            }
        }
    }

    private func row(_ rule: SampleAppRule) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(rule.appName).bold()
                Text(rule.bundleID)
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundStyle(.secondary)
                Text(rule.detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Toggle("", isOn: Binding(
                get: { enabled.contains(rule.id) },
                set: { isOn in
                    if isOn { enabled.insert(rule.id) } else { enabled.remove(rule.id) }
                }
            ))
            .labelsHidden()
            .toggleStyle(.switch)
        }
        .padding(12)
    }
}
