import AppKit
import EspansoUICore
import Foundation
import SwiftUI

/// Runs the `form` window: reads the request from stdin, lets the user fill it in, and writes
/// the answer to stdout once, right before exiting. Unlike the wizard or the troubleshoot
/// window, espanso waits for the process to exit rather than for the window to close.
enum FormCommand {
    @MainActor
    static func run() throws {
        let input = FileHandle.standardInput.readDataToEndOfFile()
        let request = try JSONDecoder().decode(FormRequest.self, from: input)

        let app = NSApplication.shared
        app.setActivationPolicy(.regular)

        let delegate = FormAppDelegate(request: request)
        app.delegate = delegate
        app.run()
    }
}

private final class FormAppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private static let minSize = NSSize(width: 360, height: 220)

    private let request: FormRequest
    private var window: NSWindow?
    private var viewModel: FormViewModel?
    private var keyMonitor: Any?

    init(request: FormRequest) {
        self.request = request
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let viewModel = FormViewModel(request: request) { answer in
            Self.writeAnswer(answer)
        }
        self.viewModel = viewModel

        let maxSize = NSSize(
            width: max(CGFloat(request.maxFormWidth), Self.minSize.width),
            height: max(CGFloat(request.maxFormHeight), Self.minSize.height)
        )

        let hostingView = NSHostingView(rootView: FormView(viewModel: viewModel))
        // The window should hug its content, up to max_form_width/max_form_height, not always
        // open at that maximum size.
        let fittingSize = hostingView.fittingSize
        let size = NSSize(
            width: min(max(fittingSize.width, Self.minSize.width), maxSize.width),
            height: min(max(fittingSize.height, Self.minSize.height), maxSize.height)
        )

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = request.title
        window.isReleasedWhenClosed = false
        window.minSize = Self.minSize
        window.maxSize = maxSize
        window.delegate = self
        window.contentView = hostingView
        window.setContentSize(size)
        window.center()

        viewModel.onClose = { [weak window] in window?.close() }

        self.window = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard event.keyCode == 53 else { return event } // Escape
            self?.viewModel?.cancel()
            return nil
        }
    }

    private static func writeAnswer(_ answer: [String: String]) {
        guard let data = try? JSONEncoder().encode(answer) else { return }
        FileHandle.standardOutput.write(data)
        FileHandle.standardOutput.write(Data([0x0A]))
    }

    func windowWillClose(_ notification: Notification) {
        // Covers every way of leaving besides Submit and Esc: the traffic-light close button,
        // or Cmd+W. A no-op if `submit()` or `cancel()` already ran.
        viewModel?.cancel()
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
        }
        NSApp.terminate(nil)
    }
}
