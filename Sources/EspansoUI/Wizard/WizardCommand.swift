import AppKit
import EspansoUICore
import Foundation
import SwiftUI

/// Runs the `wizard` window: a conversation over stdin/stdout, one line of JSON per message.
/// Esc doesn't close this window, because then espanso wouldn't start.
enum WizardCommand {
    @MainActor
    static func run() throws {
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)

        let delegate = WizardAppDelegate()
        app.delegate = delegate
        app.run()
    }
}

private final class WizardAppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private static let size = NSSize(width: 584, height: 540)

    private let lineReader = LineReader()
    private var window: NSWindow?
    private var viewModel: WizardViewModel?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard
            let firstLine = lineReader.readLine(),
            let request = try? JSONDecoder().decode(WizardRequest.self, from: firstLine)
        else {
            // espanso starts anyway, and doesn't retry: a malformed first message won't parse
            // better next time either.
            exit(1)
        }

        let lineReader = self.lineReader
        guard let viewModel = WizardViewModel(
            request: request,
            run: { action in
                await Task.detached(priority: .userInitiated) {
                    Self.runAction(action, lineReader: lineReader)
                }.value
            },
            send: { action in
                action.write()
            }
        ) else {
            // None of the pages are known: espanso starts anyway, and opens the wizard again
            // next time, in case that version knows a page this one doesn't.
            exit(1)
        }
        viewModel.onClose = { [weak self] in self?.window?.close() }
        self.viewModel = viewModel

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: Self.size),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "espanso"
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.contentView = NSHostingView(rootView: WizardView(viewModel: viewModel) { [weak window] in
            window?.close()
        })
        window.center()

        self.window = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        viewModel.start()
    }

    /// Runs on a background thread: reading the reply blocks until espanso sends it.
    private static func runAction(_ action: WizardAction, lineReader: LineReader) -> WizardReply {
        action.write()
        guard
            let line = lineReader.readLine(),
            let reply = try? JSONDecoder().decode(WizardReply.self, from: line)
        else {
            return WizardReply(ok: false, error: "espanso closed the connection")
        }
        return reply
    }

    func windowWillClose(_ notification: Notification) {
        // Exit code 0 either way: after .complete, or when the user closes the window before
        // the end (then espanso just doesn't start). Both are already NSApp.terminate's default.
        NSApp.terminate(nil)
    }
}
