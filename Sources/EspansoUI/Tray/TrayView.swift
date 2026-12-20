import EspansoUICore
import SwiftUI

struct TrayView: View {
    @Bindable var viewModel: TrayViewModel

    var body: some View {
        GlassEffectContainer {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    EspansoLogo()
                        .frame(width: 20, height: 20)
                    Text("espanso")
                        .font(.system(size: 14, weight: .semibold))
                    if viewModel.isEnabled {
                        ActiveBadge()
                    }
                    Spacer()
                    Toggle("", isOn: $viewModel.isEnabled)
                        .toggleStyle(.switch)
                        .labelsHidden()
                }
                .padding(.horizontal, 6)
                .padding(.top, 6)
                .padding(.bottom, viewModel.hasVersion ? 2 : 10)

                if viewModel.hasVersion {
                    Text(viewModel.version)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 10)
                        .padding(.bottom, 10)
                }

                if let secureInputApp = viewModel.secureInputApp {
                    SecureInputCard(appName: secureInputApp, viewModel: viewModel)
                        .padding(.horizontal, 4)
                        .padding(.bottom, 8)
                }

                if viewModel.hasUpdate {
                    PopoverRow(systemImage: "arrow.down.circle", label: viewModel.updateText) {
                        viewModel.restart()
                    }
                    Divider().padding(.vertical, 2)
                }

                PopoverRow(systemImage: "magnifyingglass", label: "Open Search Bar", shortcut: "⌥Space") {
                    viewModel.openSearch()
                }
                PopoverRow(systemImage: "folder", label: "Open Config Folder") {
                    viewModel.openConfigFolder()
                }
                PopoverRow(systemImage: "doc.text", label: "Show Logs") {
                    viewModel.showLogs()
                }
                PopoverRow(systemImage: "arrow.clockwise", label: "Restart", shortcut: "⌘R") {
                    viewModel.restart()
                }

                Divider().padding(.vertical, 2)

                PopoverRow(systemImage: "power", label: "Exit Espanso", shortcut: "⌘Q", isDestructive: true) {
                    viewModel.exit()
                }
            }
            .padding(10)
            .frame(width: 320)
        }
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

private struct EspansoLogo: View {
    private static let image: NSImage? = Bundle.module
        .url(forResource: "espanso-logo", withExtension: "png")
        .flatMap { NSImage(contentsOf: $0) }

    var body: some View {
        if let image = Self.image {
            Image(nsImage: image)
                .resizable()
                .aspectRatio(contentMode: .fit)
        }
    }
}

/// Shown only when espanso is enabled: being paused isn't an error, so it gets no badge at all
/// rather than a "disabled"/red counterpart.
private struct ActiveBadge: View {
    var body: some View {
        Text("Active")
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(.green)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Color.green.opacity(0.18), in: Capsule())
    }
}

private struct SecureInputCard: View {
    let appName: String
    let viewModel: TrayViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("\(appName) is blocking Espanso with Secure Input", systemImage: "exclamationmark.triangle.fill")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.red)
            HStack(spacing: 8) {
                Button("Why?") { viewModel.explainSecureInput() }
                    .buttonStyle(.glass)
                    .controlSize(.small)
                Button("Auto-fix") { viewModel.fixSecureInput() }
                    .buttonStyle(.glassProminent)
                    .controlSize(.small)
            }
        }
        .padding(10)
        .background(Color.red.opacity(0.14), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

/// A row of the popover: an icon, a label, and an optional keyboard shortcut hint, matching
/// macOS's own menu bar popovers (e.g. Control Center).
private struct PopoverRow: View {
    let systemImage: String
    let label: String
    var shortcut: String?
    var isDestructive: Bool = false
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack {
                HStack(spacing: 10) {
                    Image(systemName: systemImage)
                        .foregroundStyle(.secondary)
                        .frame(width: 16)
                    Text(label)
                }
                Spacer()
                if let shortcut {
                    Text(shortcut)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(isDestructive && isHovering ? Color.red : Color.primary)
        .background(
            isHovering ? (isDestructive ? Color.red.opacity(0.14) : Color.primary.opacity(0.08)) : .clear,
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
        .onHover { isHovering = $0 }
    }
}
