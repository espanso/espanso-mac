import AppKit
import EspansoUICore
import Foundation
import SwiftUI

/// Runs the `search` window: reads the request from stdin, lets the user filter and choose an
/// item, and writes the answer to stdout once, right before exiting. Unlike `tray`, there's only
/// ever one line of output, and espanso waits for the process to exit rather than for the window
/// to close.
enum SearchCommand {
    @MainActor
    static func run() throws {
        let input = FileHandle.standardInput.readDataToEndOfFile()
        let request = try JSONDecoder().decode(SearchRequest.self, from: input)

        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)

        let delegate = SearchAppDelegate(request: request)
        app.delegate = delegate
        app.run()
    }
}

private final class SearchAppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private static let size = NSSize(width: 680, height: 480)

    private let request: SearchRequest
    private var panel: NSPanel?
    private var viewModel: SearchViewModel?
    private var answer: String?
    private var keyMonitor: Any?

    init(request: SearchRequest) {
        self.request = request
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let viewModel = SearchViewModel(request: request)
        viewModel.onClose = { [weak self] selected in
            self?.answer = selected
            self?.panel?.close()
        }
        self.viewModel = viewModel

        let panel = NSPanel(
            contentRect: NSRect(origin: .zero, size: Self.size),
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        // Lets the glassEffect in SearchView show the desktop through it, instead of the
        // panel's own opaque backing.
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.delegate = self

        panel.contentView = NSHostingView(rootView: SearchView(viewModel: viewModel))
        panel.center()

        self.panel = panel
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleKeyDown(event)
        }
    }

    /// Returns nil to swallow the event, or the event itself to let the search field handle it.
    private func handleKeyDown(_ event: NSEvent) -> NSEvent? {
        guard let viewModel else { return event }
        let modifiers = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

        switch event.keyCode {
        case 53: // Escape
            viewModel.cancel()
            return nil
        case 36, 76: // Return, numpad Enter
            viewModel.submit()
            return nil
        case 125: // Down arrow
            viewModel.selectNext()
            return nil
        case 126: // Up arrow
            viewModel.selectPrevious()
            return nil
        case 48: // Tab
            if modifiers.contains(.shift) {
                viewModel.selectPrevious()
            } else {
                viewModel.selectNext()
            }
            return nil
        case let code where modifiers == .option && Self.digitIndex(forKeyCode: code) != nil:
            viewModel.submit(at: Self.digitIndex(forKeyCode: code)!)
            return nil
        default:
            if modifiers == .control, event.charactersIgnoringModifiers == "n" {
                viewModel.selectNext()
                return nil
            }
            if modifiers == .control, event.charactersIgnoringModifiers == "p" {
                viewModel.selectPrevious()
                return nil
            }
            return event
        }
    }

    /// Maps the key codes of the top-row digits 1-9 to a 0-based index.
    private static func digitIndex(forKeyCode keyCode: UInt16) -> Int? {
        let order: [UInt16] = [18, 19, 20, 21, 23, 22, 26, 28, 25] // 1,2,3,4,5,6,7,8,9
        return order.firstIndex(of: keyCode)
    }

    func windowDidResignKey(_ notification: Notification) {
        // Like modulo, losing the focus cancels the search.
        viewModel?.cancel()
    }

    func windowWillClose(_ notification: Notification) {
        if let monitor = keyMonitor {
            NSEvent.removeMonitor(monitor)
        }
        let data = (try? JSONEncoder().encode(SearchResponse(selected: answer))) ?? Data()
        FileHandle.standardOutput.write(data)
        NSApp.terminate(nil)
    }
}
