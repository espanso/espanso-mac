import AppKit
import EspansoUICore
import SwiftUI

struct WizardView: View {
    @Bindable var viewModel: WizardViewModel
    let onQuit: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack {
                    switch viewModel.page {
                    case .welcome:
                        WelcomePage(version: viewModel.version)
                    case .moveBundle:
                        MoveBundlePage()
                    case .autoStart:
                        AutoStartPage(autoStart: $viewModel.autoStart, isIdle: !viewModel.isBusy)
                    case .addToPath:
                        AddToPathPage(addToPath: $viewModel.addToPath, isIdle: !viewModel.isBusy)
                    case .accessibility:
                        AccessibilityPage(
                            isWaiting: viewModel.isWaitingForAccessibility,
                            isBusy: viewModel.isBusy
                        ) {
                            await viewModel.promptAccessibility()
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
            }

            if viewModel.hasError {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                    Text(viewModel.error)
                        .font(.subheadline)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Color.red.opacity(0.14), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .padding(.horizontal, 24)
            }

            Divider()

            HStack(spacing: 8) {
                if viewModel.isBusy {
                    ProgressView()
                        .controlSize(.small)
                }
                Spacer()
                if !viewModel.hasContinueButton {
                    Button("Quit", action: onQuit)
                } else {
                    if viewModel.hasError {
                        Button("Continue Without It") { viewModel.skip() }
                    }
                    Button(viewModel.continueText) {
                        Task { await viewModel.continueTapped() }
                    }
                    .buttonStyle(.glassProminent)
                    .keyboardShortcut(.defaultAction)
                    .disabled(viewModel.isBusy)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
        }
        .frame(width: 584, height: 540)
    }
}

private struct WelcomePage: View {
    let version: String

    var body: some View {
        VStack(spacing: 12) {
            EspansoLogo()
                .frame(width: 96, height: 96)
            Text("Welcome to Espanso!")
                .font(.title.weight(.semibold))
                .multilineTextAlignment(.center)
            if !version.isEmpty {
                Text(version)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Text("This wizard will help you get started with espanso.")
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 24)
    }
}

private struct MoveBundlePage: View {
    var body: some View {
        VStack(spacing: 20) {
            HStack(spacing: 20) {
                EspansoLogo()
                    .frame(width: 72, height: 72)
                Image(systemName: "arrow.right")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.secondary)
                ApplicationsFolderIcon()
                    .frame(width: 72, height: 72)
            }
            Text("Move to the Applications Folder")
                .font(.title2.weight(.semibold))
                .multilineTextAlignment(.center)
            Text("""
            espanso needs to run from the Applications folder to work correctly. Quit this \
            wizard, drag espanso.app into Applications, and open it again from there.
            """)
            .multilineTextAlignment(.center)
        }
        .padding(.vertical, 24)
    }
}

private struct AutoStartPage: View {
    @Binding var autoStart: Bool
    let isIdle: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Launch on Login")
                .font(.title2.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .center)
            Text("espanso can start automatically when you log in. Do you want to proceed?")
            Toggle("Launch espanso on login (recommended)", isOn: $autoStart)
                .disabled(!isIdle)
            Text("You can always change this later.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

private struct AddToPathPage: View {
    @Binding var addToPath: Bool
    let isIdle: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Add to PATH")
                .font(.title2.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .center)
            Text("""
            espanso has a rich CLI, which comes in handy when debugging configuration \
            problems. To make it easy to reach, espanso can add itself to the PATH \
            environment variable. Do you want to proceed?
            """)
            Toggle("Add espanso to PATH", isOn: $addToPath)
                .disabled(!isIdle)
            Text("If you don't know what PATH is, you should probably keep this checked.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

private struct AccessibilityPage: View {
    let isWaiting: Bool
    let isBusy: Bool
    let onPrompt: () async -> Void

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "accessibility")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("Accessibility Access")
                .font(.title2.weight(.semibold))
                .multilineTextAlignment(.center)
            Text("""
            espanso needs the Accessibility permission to expand your text in other \
            applications. Open System Settings, and turn it on for espanso.
            """)
            .multilineTextAlignment(.center)

            Button("Open Accessibility Settings") {
                Task { await onPrompt() }
            }
            .buttonStyle(.glassProminent)
            .disabled(isBusy)

            if isWaiting {
                HStack(spacing: 8) {
                    ProgressView()
                        .controlSize(.small)
                    Text("Waiting for the permission…")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 8)
            }
        }
        .padding(.vertical, 24)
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

/// The real icon of /Applications, the same one Finder shows, so the wizard actually looks like
/// the folder the user is being asked to use.
private struct ApplicationsFolderIcon: View {
    private static let image = NSWorkspace.shared.icon(forFile: "/Applications")

    var body: some View {
        Image(nsImage: Self.image)
            .resizable()
            .aspectRatio(contentMode: .fit)
    }
}
