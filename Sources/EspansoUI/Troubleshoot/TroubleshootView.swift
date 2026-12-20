import EspansoUICore
import SwiftUI

struct TroubleshootView: View {
    @Bindable var viewModel: TroubleshootViewModel
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.heading)
                    .font(.title2.weight(.semibold))
                Text(viewModel.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 16)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(viewModel.groups) { group in
                        TroubleshootGroupCard(group: group)
                    }
                }
                .padding(.horizontal, 24)
            }

            Divider()

            HStack {
                if viewModel.canHide {
                    Toggle("Don't show again for problems like these", isOn: $viewModel.dontShowAgain)
                        .toggleStyle(.checkbox)
                }
                Spacer()
                if let configFolder = viewModel.configFolder {
                    Button("Open Config Folder") {
                        Shell.open(configFolder)
                    }
                }
                Button("Close", action: onClose)
                    .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
        }
        .frame(width: 760, height: 520)
    }
}

private struct TroubleshootGroupCard: View {
    let group: TroubleshootGroup

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if group.hasFile {
                HStack {
                    Text(group.file)
                        .font(.system(.body, weight: .semibold))
                        .textSelection(.enabled)
                    Spacer()
                    if group.canOpen {
                        Button("Open File") {
                            Shell.open(group.file)
                        }
                        .controlSize(.small)
                    }
                }
            }
            ForEach(Array(group.errors.enumerated()), id: \.offset) { _, error in
                TroubleshootErrorRow(error: error)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct TroubleshootErrorRow: View {
    let error: ConfigError

    private var tint: Color { error.isWarning ? .orange : .red }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: error.isWarning ? "exclamationmark.triangle.fill" : "xmark.octagon.fill")
                .foregroundStyle(tint)
                .frame(width: 16)
            VStack(alignment: .leading, spacing: 4) {
                Text(error.isWarning ? "Warning" : "Error")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(error.message.trimmingCharacters(in: .whitespacesAndNewlines))
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
            }
        }
    }
}
