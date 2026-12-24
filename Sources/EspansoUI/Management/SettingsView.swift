import AppKit
import EspansoUICore
import SwiftUI

/// The Settings window's content. The tab strip isn't `TabView`'s own chrome: it's a plain row
/// drawn at the top of this view, centered and icon-over-label like the prototype's
/// `.toolbar-tab` buttons and like macOS's own Settings window, with the current tab's name
/// where the window title would be. `ManagementCommand` hides the native title bar's own title
/// and makes it transparent, so this header sits right under the traffic lights instead of a
/// second, native title bar appearing above it.
struct SettingsView: View {
    private enum Tab: String, CaseIterable, Identifiable {
        case general = "General"
        case shortcuts = "Shortcuts"
        case injection = "Injection"
        case appearance = "Appearance"
        case about = "About"

        var id: String { rawValue }

        var systemImage: String {
            switch self {
            case .general: "gearshape"
            case .shortcuts: "keyboard"
            case .injection: "character.cursor.ibeam"
            case .appearance: "paintpalette"
            case .about: "info.circle"
            }
        }
    }

    private static let documentationURL = URL(string: "https://espanso.org/docs")!
    private static let githubURL = URL(string: "https://github.com/espanso/espanso-mac")!

    @Environment(\.openURL) private var openURL
    @State private var selectedTab: Tab = .general

    @State private var launchAtLogin = true
    @State private var autoRestart = true
    @State private var showNotifications = true

    @State private var toggleKey = "Double-tap Option (⌥)"
    @State private var searchBarShortcut = "⌥ Space"
    @State private var searchTrigger = ":search"

    @State private var injectionBackend = "Auto"
    @State private var preserveClipboard = true
    @State private var restoreDelay: Double = 300
    @State private var backspaceLimit = 5

    @State private var theme = "Dark"
    @State private var density = "Comfortable"
    @State private var accent = Color(red: 0.04, green: 0.52, blue: 1.0)

    private static let toggleKeyOptions = ["Double-tap Option (⌥)", "Double-tap Alt", "Double-tap Shift (⇧)", "Disabled"]
    private static let injectionOptions = ["Auto", "Clipboard", "Inject"]
    private static let accentOptions: [Color] = [
        Color(red: 0.04, green: 0.52, blue: 1.0),
        Color(red: 0.75, green: 0.35, blue: 0.95),
        Color(red: 1.0, green: 0.22, blue: 0.37),
        Color(red: 1.0, green: 0.62, blue: 0.04),
        Color(red: 0.19, green: 0.82, blue: 0.35),
    ]

    @State private var toastMessage: String?

    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                header
                Divider()

                ScrollView {
                    Group {
                        switch selectedTab {
                        case .general: generalTab
                        case .shortcuts: shortcutsTab
                        case .injection: injectionTab
                        case .appearance: appearanceTab
                        case .about: aboutTab
                        }
                    }
                    .padding(20)
                }
            }

            if let toastMessage {
                Text(toastMessage)
                    .font(.caption)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.thinMaterial, in: Capsule())
                    .shadow(radius: 6)
                    .padding(.bottom, 16)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .frame(width: 560, height: 460)
        .animation(.easeInOut(duration: 0.2), value: toastMessage)
    }

    /// Shows a message near the bottom of the window for a couple of seconds, like the
    /// prototype's own toast — there's no real shortcut recorder here yet, just the nudge.
    private func showToast(_ message: String) {
        toastMessage = message
        Task {
            try? await Task.sleep(for: .seconds(2))
            if toastMessage == message {
                toastMessage = nil
            }
        }
    }

    private func revealConfigFolder() {
        guard let path = ConfigFolder.find() else {
            showToast("espanso's config folder wasn't found")
            return
        }
        NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: path)])
    }

    /// Traffic lights float over the left of this, since the window's own title bar is
    /// transparent and full-size-content: see `ManagementCommand`.
    private var header: some View {
        VStack(spacing: 10) {
            // Lines up with the traffic lights, which float over this at a fixed height.
            Text(selectedTab.rawValue)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 6) {
                ForEach(Tab.allCases) { tab in
                    let isSelected = selectedTab == tab

                    Button {
                        selectedTab = tab
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: tab.systemImage).font(.system(size: 17))
                            Text(tab.rawValue).font(.system(size: 11, weight: .medium))
                        }
                        .frame(minWidth: 78)
                    }
                    .buttonStyle(.plain)
                    .padding(.vertical, 7)
                    .padding(.horizontal, 14)
                    .foregroundStyle(isSelected ? Color.accentColor : .secondary)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(isSelected ? Color.accentColor.opacity(0.18) : .clear)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(isSelected ? Color.accentColor.opacity(0.35) : .clear)
                    )
                }
            }
        }
        .padding(.top, 2)
        .padding(.bottom, 12)
        .padding(.horizontal, 18)
        .frame(maxWidth: .infinity)
        .background(.bar)
    }

    // MARK: - Tabs

    private var generalTab: some View {
        VStack(alignment: .leading, spacing: 14) {
            card {
                toggleRow("Launch at Login", "Start the Espanso daemon automatically when macOS starts.", $launchAtLogin)
                Divider()
                toggleRow("Auto-restart on Config Change", "Reload matches automatically when YAML files are edited externally.", $autoRestart)
                Divider()
                toggleRow("Show Notifications", "Display macOS banners when toggling expansion or reloading config.", $showNotifications)
            }

            card {
                row {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Config Folder").font(.system(size: 13.5, weight: .semibold))
                        Text(ConfigFolder.find() ?? "~/Library/Application Support/espanso")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Reveal in Finder") {
                        revealConfigFolder()
                    }
                    .controlSize(.small)
                }
            }
        }
    }

    private var shortcutsTab: some View {
        card {
            row {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Toggle Key").font(.system(size: 13.5, weight: .semibold))
                    Text("Quickly pause or resume text expansion globally.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Picker("", selection: $toggleKey) {
                    ForEach(Self.toggleKeyOptions, id: \.self) { Text($0) }
                }
                .labelsHidden()
                .frame(width: 185)
            }
            Divider()
            row {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Search Bar Shortcut").font(.system(size: 13.5, weight: .semibold))
                    Text("Global hotkey to summon the Spotlight-style Search Bar.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    showToast("Press a new shortcut to record…")
                } label: {
                    Text(searchBarShortcut)
                        .font(.system(.body, design: .monospaced)).bold()
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(.quaternary, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            Divider()
            row {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Search Trigger").font(.system(size: 13.5, weight: .semibold))
                    Text("Type this trigger in any app to open the Search Bar.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                TextField("", text: $searchTrigger)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(.body, design: .monospaced))
                    .multilineTextAlignment(.center)
                    .frame(width: 100)
            }
        }
    }

    private var injectionTab: some View {
        card {
            row {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Injection Backend").font(.system(size: 13.5, weight: .semibold))
                    Text("How Espanso inserts expanded text into target apps.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Picker("", selection: $injectionBackend) {
                    ForEach(Self.injectionOptions, id: \.self) { Text($0) }
                }
                .labelsHidden()
                .frame(width: 140)
            }
            Divider()
            toggleRow("Preserve Clipboard", "Restore previous pasteboard contents after clipboard expansions.", $preserveClipboard)
            Divider()
            row {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Restore Clipboard Delay").font(.system(size: 13.5, weight: .semibold))
                    Text("Wait time before restoring original pasteboard contents.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Slider(value: $restoreDelay, in: 100...800, step: 50).frame(width: 110)
                Text("\(Int(restoreDelay))ms")
                    .font(.system(.caption, design: .monospaced))
                    .frame(width: 48, alignment: .trailing)
            }
            Divider()
            row {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Backspace Limit").font(.system(size: 13.5, weight: .semibold))
                    Text("Maximum buffered keystrokes for undo/correction tracking.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Stepper("\(backspaceLimit)", value: $backspaceLimit, in: 1...20)
                    .fixedSize()
            }
        }
    }

    private var appearanceTab: some View {
        card {
            row {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Theme").font(.system(size: 13.5, weight: .semibold))
                    Text("Adapts all Liquid Glass surfaces across Espanso.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Picker("", selection: $theme) {
                    ForEach(["System", "Light", "Dark"], id: \.self) { Text($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 180)
            }
            Divider()
            row {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Search Bar Density").font(.system(size: 13.5, weight: .semibold))
                    Text("Adjust row spacing inside the Spotlight-style Search Bar.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Picker("", selection: $density) {
                    ForEach(["Comfortable", "Compact"], id: \.self) { Text($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 180)
            }
            Divider()
            row {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Accent Tint").font(.system(size: 13.5, weight: .semibold))
                    Text("Highlight color for trigger pills and active controls.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                HStack(spacing: 8) {
                    ForEach(Self.accentOptions, id: \.self) { color in
                        Button {
                            accent = color
                        } label: {
                            Circle()
                                .fill(color)
                                .frame(width: 20, height: 20)
                                .overlay(Circle().strokeBorder(.primary, lineWidth: accent == color ? 2 : 0))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var aboutTab: some View {
        card {
            VStack(spacing: 10) {
                EspansoLogo().frame(width: 48, height: 48)
                Text("Espanso").font(.title2).bold()

                VStack(spacing: 2) {
                    LabeledContent("espanso (CLI)", value: ManagementSampleData.cliVersion)
                    LabeledContent("espanso-mac (UI)", value: espansoMacVersion)
                }
                .font(.callout)
                .foregroundStyle(.secondary)
                .frame(width: 220)

                HStack(spacing: 8) {
                    Button("Check for Updates") {
                        showToast("espanso-mac \(espansoMacVersion) is up to date")
                    }
                    .buttonStyle(.borderedProminent)
                    Button("Documentation") {
                        openURL(Self.documentationURL)
                    }
                    Button("GitHub") {
                        openURL(Self.githubURL)
                    }
                }
                .controlSize(.small)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
    }

    // MARK: - Row helpers

    private func toggleRow(_ title: String, _ subtitle: String, _ isOn: Binding<Bool>) -> some View {
        row {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 13.5, weight: .semibold))
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Toggle("", isOn: isOn).labelsHidden().toggleStyle(.switch)
        }
    }

    private func row(@ViewBuilder _ content: () -> some View) -> some View {
        HStack {
            content()
        }
        .padding(12)
    }

    private func card(@ViewBuilder _ content: () -> some View) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 10))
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
