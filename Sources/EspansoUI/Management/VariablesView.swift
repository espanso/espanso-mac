import EspansoUICore
import SwiftUI

struct VariablesView: View {
    @Environment(\.showToast) private var showToast

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header

                VStack(spacing: 0) {
                    ForEach(Array(ManagementSampleData.variables.enumerated()), id: \.element.id) { index, variable in
                        row(variable)
                        if index < ManagementSampleData.variables.count - 1 {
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
                Text("Global Variables").font(.title3).bold()
                Text("Shared variables available across all match files.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("Add Variable", systemImage: "plus") {
                showToast("New variable sheet opened")
            }
        }
    }

    private func row(_ variable: SampleVariable) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(variable.name).font(.system(.body, design: .monospaced)).bold()
                Text("\(variable.kind) • \(variable.detail)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(variable.file)
                .font(.caption2)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(.quaternary, in: Capsule())
        }
        .padding(12)
    }
}
