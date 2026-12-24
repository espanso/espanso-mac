import AppKit
import SwiftUI

/// Runs `espanso-ui` with no subcommand: the management window. Not part of the espanso UI
/// protocol — it's espanso-mac's own app, for browsing and editing matches, variables,
/// packages and app rules, and a separate Settings window. This first pass is a visual shell:
/// every view shows sample data, with no real config parsing or persistence yet.
enum ManagementCommand {
    @MainActor
    static func run() throws {
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)

        let delegate = ManagementAppDelegate()
        app.delegate = delegate
        app.run()
    }
}

@MainActor
private final class ManagementAppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private static let size = NSSize(width: 1040, height: 680)
    private static let minSize = NSSize(width: 860, height: 560)

    private var mainWindow: NSWindow?
    private var settingsWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: Self.size),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Espanso"
        window.isReleasedWhenClosed = false
        window.minSize = Self.minSize
        window.delegate = self
        window.contentView = NSHostingView(rootView: ManagementView(onOpenSettings: { [weak self] in
            self?.openSettings()
        }))
        window.center()

        mainWindow = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func openSettings() {
        if let settingsWindow {
            settingsWindow.makeKeyAndOrderFront(nil)
            return
        }

        let window = NSWindow(contentViewController: NSHostingController(rootView: SettingsView()))
        window.styleMask = [.titled, .closable, .fullSizeContentView]
        window.title = "Settings"
        // SettingsView draws its own tab bar at the top of its content, under where the traffic
        // lights float, like the prototype and like macOS's own Settings window — so the native
        // title bar is made transparent and empty instead of showing a second, native one.
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.setContentSize(NSSize(width: 560, height: 460))
        window.center()

        settingsWindow = window
        window.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        guard (notification.object as? NSWindow) === mainWindow else { return }
        NSApp.terminate(nil)
    }
}
