import Foundation

/// Writes `espanso-mac`'s `Version.swift`, with `espansoMacVersion` set from `git describe`:
/// the nearest tag, with a suffix if the checkout has unstaged changes or extra commits.
/// Outside a git checkout, or before the first tag exists, it falls back to "99.9.9", so a
/// release build never ships a version that looks like a tag but isn't one.
///
/// Usage: GenerateVersionTool <repo-directory> <output-file>

let arguments = CommandLine.arguments
guard arguments.count == 3 else {
    FileHandle.standardError.write(Data("usage: GenerateVersionTool <repo-directory> <output-file>\n".utf8))
    exit(1)
}
let repoDirectory = arguments[1]
let outputFile = URL(fileURLWithPath: arguments[2])

func gitDescribe(in directory: String) -> String? {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
    process.arguments = ["git", "-C", directory, "describe", "--tags", "--dirty"]

    let stdout = Pipe()
    process.standardOutput = stdout
    process.standardError = Pipe()

    do {
        try process.run()
    } catch {
        return nil
    }
    process.waitUntilExit()
    guard process.terminationStatus == 0 else { return nil }

    let data = stdout.fileHandleForReading.readDataToEndOfFile()
    let output = String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
    return output.isEmpty ? nil : output
}

let version = gitDescribe(in: repoDirectory) ?? "99.9.9"

let source = """
// Generated at build time by the GenerateVersion plugin, from `git describe --tags --dirty`.
// Don't edit by hand: it's overwritten on every build.

/// espanso-mac's own version: the nearest git tag, or "99.9.9" outside a git checkout (for
/// example, a downloaded source archive) or before the first tag exists.
public let espansoMacVersion = "\(version)"

"""

try FileManager.default.createDirectory(
    at: outputFile.deletingLastPathComponent(),
    withIntermediateDirectories: true
)
try source.write(to: outputFile, atomically: true, encoding: .utf8)
