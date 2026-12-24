import EspansoUICore
import SwiftUI

struct DiagnosticsView: View {
    @Environment(\.showToast) private var showToast
    @State private var query = ""
    @State private var reloadSpins = 0

    private var filteredLines: [SampleLogLine] {
        SampleLogFilter.apply(to: ManagementSampleData.logLines, query: query)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            statusCard
            logConsole
        }
        .padding(20)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Diagnostics & Logs").font(.title3).bold()
                Text("Live daemon health, YAML validation, and log stream.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Filter logs…", text: $query)
                    .textFieldStyle(.plain)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.quaternary.opacity(0.4), in: Capsule())
            .frame(width: 190)

            Button {
                reloadSpins += 1
                showToast("Configuration reloaded in 9ms")
            } label: {
                Label("Reload", systemImage: "arrow.clockwise")
                    .rotationEffect(.degrees(Double(reloadSpins) * 360))
                    .animation(.easeInOut(duration: 0.5), value: reloadSpins)
            }
        }
    }

    private var statusCard: some View {
        HStack {
            Label("Daemon Active", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
            Spacer()
            Text("6 matches • 3 files • 3 variables")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 10))
    }

    private var logConsole: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(filteredLines) { line in
                    HStack(alignment: .top, spacing: 8) {
                        Text(line.level.rawValue)
                            .font(.system(.caption2, design: .monospaced)).bold()
                            .foregroundStyle(color(for: line.level))
                            .frame(width: 44, alignment: .leading)
                        Text(line.message)
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 10))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func color(for level: SampleLogLine.Level) -> Color {
        switch level {
        case .info: .secondary
        case .warn: .orange
        case .error: .red
        }
    }
}
