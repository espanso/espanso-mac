import AppKit
import EspansoUICore
import Foundation
import SwiftUI

/// Runs the `welcome` window: reads the request from stdin, and exits as soon as it's closed.
/// There's no answer to write; espanso only waits for the exit when `isAlreadyRunning` is true.
enum WelcomeCommand {
    @MainActor
    static func run() throws {
        let input = FileHandle.standardInput.readDataToEndOfFile()
        let request = try JSONDecoder().decode(WelcomeRequest.self, from: input)

        let app = NSApplication.shared
        app.setActivationPolicy(.regular)

        let delegate = WelcomeAppDelegate(request: request)
        app.delegate = delegate
        app.run()
    }
}

private final class WelcomeAppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private static let size = NSSize(width: 460, height: 520)

    private let request: WelcomeRequest
    private var window: NSWindow?
    private var keyMonitor: Any?

    init(request: WelcomeRequest) {
        self.request = request
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let viewModel = WelcomeViewModel(request: request)

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: Self.size),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "espanso"
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.contentView = NSHostingView(rootView: WelcomeView(viewModel: viewModel) { [weak window] in
            window?.close()
        })
        window.center()

        self.window = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard event.keyCode == 53 else { return event } // Escape
            self?.window?.close()
            return nil
        }
    }

    func windowWillClose(_ notification: Notification) {
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
        }
        NSApp.terminate(nil)
    }
}
