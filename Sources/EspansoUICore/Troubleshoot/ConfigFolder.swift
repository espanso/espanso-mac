import Foundation

/// Finds espanso's configuration folder, because the `troubleshoot` request doesn't carry it.
/// Mirrors the search order in `espanso/src/path/mod.rs`.
public enum ConfigFolder {
    public static func find(
        environment: [String: String] = ProcessInfo.processInfo.environment,
        home: String = NSHomeDirectory(),
        fileManager: FileManager = .default
    ) -> String? {
        if let override_ = environment["ESPANSO_CONFIG_DIR"], isDirectory(override_, fileManager) {
            return override_
        }

        let candidates = [
            "\(home)/.espanso",
            "\(home)/.config/espanso",
            // Legacy location, from before espanso moved to the two paths above.
            "\(home)/Library/Preferences/espanso",
            "\(home)/Library/Application Support/espanso",
        ]
        return candidates.first { isDirectory($0, fileManager) }
    }

    private static func isDirectory(_ path: String, _ fileManager: FileManager) -> Bool {
        var isDirectory: ObjCBool = false
        return fileManager.fileExists(atPath: path, isDirectory: &isDirectory) && isDirectory.boolValue
    }
}
