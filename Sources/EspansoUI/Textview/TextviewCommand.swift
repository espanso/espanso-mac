import AppKit
import EspansoUICore
import Foundation
import SwiftUI

/// Runs the `textview` window: shows plain, read-only text from a file or from stdin. Unlike
/// every other window, there's no JSON and no answer, and espanso doesn't wait for the process —
/// so per the protocol, this never writes to stdout or stderr, even on failure.
enum TextviewCommand {
    @MainActor
    static func run(arguments: [String]) throws {
        guard
            let options = TextviewOptions.parse(arguments),
            let text = readText(from: options.inputPath)
        else {
            exit(1)
        }

        let app = NSApplication.shared
        app.setActivationPolicy(.regular)

        let delegate = TextviewAppDelegate(title: options.title, text: text)
        app.delegate = delegate
        app.run()
    }

    private static func readText(from inputPath: String) -> String? {
        if inputPath == "-" {
            let data = FileHandle.standardInput.readDataToEndOfFile()
            return String(decoding: data, as: UTF8.self)
        }
        guard let data = FileManager.default.contents(atPath: inputPath) else { return nil }
        return String(decoding: data, as: UTF8.self)
    }
}

private final class TextviewAppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private static let size = NSSize(width: 700, height: 520)
    private static let minSize = NSSize(width: 420, height: 280)

    private let title: String
    private let text: String
    private var window: NSWindow?
    private var keyMonitor: Any?

    init(title: String, text: String) {
        self.title = title
        self.text = text
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: Self.size),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = title.isEmpty ? "espanso" : title
        window.isReleasedWhenClosed = false
        window.minSize = Self.minSize
        window.delegate = self
        window.contentView = NSHostingView(rootView: TextviewView(text: text) { [weak window] in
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
