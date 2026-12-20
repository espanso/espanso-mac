import EspansoUICore
import SwiftUI

struct TrayView: View {
    @Bindable var viewModel: TrayViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let secureInputApp = viewModel.secureInputApp {
                VStack(alignment: .leading, spacing: 4) {
                    Label("Espanso can't type right now", systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                    Text("\(secureInputApp) is using Secure Input.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button("Why is Espanso not working?") { viewModel.explainSecureInput() }
                    Button("Launch Secure Input auto-fix") { viewModel.fixSecureInput() }
                }
                Divider()
            }

            Toggle(viewModel.status, isOn: $viewModel.isEnabled)
                .toggleStyle(.switch)

            if viewModel.hasVersion {
                Text(viewModel.version)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if viewModel.hasUpdate {
                Button(viewModel.updateText) { viewModel.restart() }
            }

            Divider()

            Button("Search") { viewModel.openSearch() }
            Button("Open Config Folder") { viewModel.openConfigFolder() }
            Button("Show Logs") { viewModel.showLogs() }
            Button("Restart") { viewModel.restart() }
            Button("Exit") { viewModel.exit() }
        }
        .buttonStyle(.plain)
        .padding(12)
        .frame(width: 220)
    }
}
