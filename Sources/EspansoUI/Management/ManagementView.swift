import EspansoUICore
import SwiftUI

enum ManagementTab: String, CaseIterable, Identifiable {
    case matches = "Matches"
    case variables = "Variables"
    case packages = "Packages"
    case rules = "App Rules"
    case diagnostics = "Diagnostics & Logs"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .matches: "doc.text"
        case .variables: "arrow.left.arrow.right"
        case .packages: "shippingbox"
        case .rules: "list.bullet.rectangle"
        case .diagnostics: "waveform.path.ecg"
        }
    }
}

struct ManagementView: View {
    let onOpenSettings: () -> Void

    @State private var selectedTab: ManagementTab = .matches
    @State private var isDaemonActive = true
    @State private var toastMessage: String?
    @State private var reloadSpins = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            HStack(spacing: 0) {
                sidebar
                    .frame(width: 200)

                Divider()

                Group {
                    switch selectedTab {
                    case .matches: MatchesView()
                    case .variables: VariablesView()
                    case .packages: PackagesView()
                    case .rules: AppRulesView()
                    case .diagnostics: DiagnosticsView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .environment(\.showToast, showToast)

            ToastOverlay(message: toastMessage)
        }
        .frame(minWidth: 860, minHeight: 560)
        .animation(.easeInOut(duration: 0.2), value: toastMessage)
    }

    /// Shows a message near the bottom of the window for a couple of seconds, like the
    /// prototype's own toast — there's no real daemon to report on yet, just the nudge.
    private func showToast(_ message: String) {
        toastMessage = message
        Task {
            try? await Task.sleep(for: .seconds(2))
            if toastMessage == message {
                toastMessage = nil
            }
        }
    }

    private var sidebar: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                ForEach(ManagementTab.allCases) { tab in
                    Button {
                        selectedTab = tab
                    } label: {
                        Label(tab.rawValue, systemImage: tab.systemImage)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(
                        selectedTab == tab ? Color.accentColor.opacity(0.18) : .clear,
                        in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                    )
                    .foregroundStyle(selectedTab == tab ? Color.accentColor : .primary)
                }
            }
            .padding(10)

            Spacer()

            Divider()

            HStack {
                HStack(spacing: 6) {
                    Circle()
                        .fill(isDaemonActive ? .green : .secondary)
                        .frame(width: 8, height: 8)
                    Text(isDaemonActive ? "Active" : "Paused")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button(action: onOpenSettings) {
                    Image(systemName: "gearshape")
                }
                .buttonStyle(.plain)
                .help("Settings")

                Button {
                    reloadSpins += 1
                    showToast("Configuration reloaded in 9ms")
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .rotationEffect(.degrees(Double(reloadSpins) * 360))
                        .animation(.easeInOut(duration: 0.5), value: reloadSpins)
                }
                .buttonStyle(.plain)
                .help("Reload Config")
            }
            .padding(10)
        }
        .background(.regularMaterial)
    }
}
