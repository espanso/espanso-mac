import AppKit
import EspansoUICore
import Foundation
import SwiftUI

/// Runs the `troubleshoot` window: reads the request from stdin, shows the problems in a regular
/// window, and writes a `dont_show_again` line to stdout each time the user toggles it. Unlike
/// the tray and search, espanso keeps running while this is open, and kills the process outright
/// once the configuration changes — so there is nothing to do, and nothing to send, when the
/// window closes on its own.
enum TroubleshootCommand {
    @MainActor
    static func run() throws {
        let input = FileHandle.standardInput.readDataToEndOfFile()
        let request = try JSONDecoder().decode(TroubleshootRequest.self, from: input)

        let app = NSApplication.shared
        app.setActivationPolicy(.regular)

        let delegate = TroubleshootAppDelegate(request: request)
        app.delegate = delegate
        app.run()
    }
}

private final class TroubleshootAppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private static let size = NSSize(width: 760, height: 520)

    private let request: TroubleshootRequest
    private var window: NSWindow?

    init(request: TroubleshootRequest) {
        self.request = request
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let viewModel = TroubleshootViewModel(
            request: request,
            configFolder: ConfigFolder.find()
        ) { answer in
            answer.write()
        }

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: Self.size),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        // Esc doesn't close this window, because that can also stop espanso: only the Close
        // button, or the traffic-light button, do.
        window.title = "espanso"
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.contentView = NSHostingView(rootView: TroubleshootView(viewModel: viewModel) { [weak window] in
            window?.close()
        })
        window.center()

        self.window = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.terminate(nil)
    }
}
