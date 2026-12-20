import AppKit
import EspansoUICore
import Foundation
import SwiftUI

/// Runs the `tray` window: reads the request from stdin, shows the flyout near the mouse, and
/// writes the chosen action to stdout when it closes. Exits 0 if the user closes it without
/// choosing anything, so espanso knows not to fall back to a native menu.
enum TrayCommand {
    @MainActor
    static func run() throws {
        let input = FileHandle.standardInput.readDataToEndOfFile()
        let request = try JSONDecoder().decode(TrayRequest.self, from: input)

        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)

        let delegate = TrayAppDelegate(request: request)
        app.delegate = delegate
        app.run()
    }
}

/// Owns the panel for the lifetime of the process: there is nothing else keeping it alive.
private final class TrayAppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let request: TrayRequest
    private var panel: NSPanel?
    private var viewModel: TrayViewModel?

    init(request: TrayRequest) {
        self.request = request
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let viewModel = TrayViewModel(request: request) { action in
            action.write()
        }
        viewModel.onClose = { [weak self] _ in
            self?.panel?.close()
        }
        self.viewModel = viewModel

        let panel = NSPanel(
            contentRect: .zero,
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.level = .popUpMenu
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        // Lets the glassEffect in TrayView show the desktop through it, instead of the panel's
        // own opaque backing.
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.delegate = self
        panel.contentView = NSHostingView(rootView: TrayView(viewModel: viewModel))
        panel.setContentSize(panel.contentView?.fittingSize ?? NSSize(width: 220, height: 200))

        let origin = Self.flyoutOrigin(for: panel.frame.size)
        panel.setFrameOrigin(origin)

        self.panel = panel
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    /// Anchors the flyout under the mouse, near the top of its screen, the way a menu bar flyout
    /// would appear. There's no shared protocol for this: each platform positions it on its own.
    private static func flyoutOrigin(for size: NSSize) -> NSPoint {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) } ?? NSScreen.main
        let frame = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        let x = min(max(mouse.x - size.width / 2, frame.minX), frame.maxX - size.width)
        let y = frame.maxY - size.height
        return NSPoint(x: x, y: y)
    }

    func windowDidResignKey(_ notification: Notification) {
        panel?.close()
    }

    func windowWillClose(_ notification: Notification) {
        viewModel?.finalAction?.write()
        NSApp.terminate(nil)
    }
}
