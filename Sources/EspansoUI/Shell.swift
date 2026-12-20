import AppKit

/// Opens a file or folder in its default application (Finder, for a folder), the way the user
/// would by double-clicking it. There's no protocol action for this: unlike the tray's "Open
/// Config Folder", which asks espanso to do it, the troubleshoot window has nothing to ask.
enum Shell {
    static func open(_ path: String) {
        NSWorkspace.shared.open(URL(fileURLWithPath: path))
    }
}
