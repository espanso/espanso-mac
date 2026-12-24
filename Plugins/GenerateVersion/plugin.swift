import Foundation
import PackagePlugin

/// Runs `GenerateVersionTool` as part of the build, so `EspansoUICore`'s `espansoMacVersion`
/// reflects `git describe`, without anyone needing to bump it by hand. Since its one output file
/// is declared ahead of time with no inputs, SwiftPM may reuse a cached version without rerunning
/// it — `swift package clean` guarantees a fresh one, for example right after tagging a release.
@main
struct GenerateVersionPlugin: BuildToolPlugin {
    func createBuildCommands(context: PluginContext, target: Target) throws -> [Command] {
        let outputDirectory = context.pluginWorkDirectoryURL.appending(path: "GeneratedVersion")
        let outputFile = outputDirectory.appending(path: "Version.swift")

        return [
            // A prebuild command can't use an executable built from source, like
            // GenerateVersionTool, only ones already on disk (system tools, binary targets) —
            // so this runs as an ordinary build command instead, with its one output known
            // ahead of time.
            .buildCommand(
                displayName: "Generate espanso-mac's version from git",
                executable: try context.tool(named: "GenerateVersionTool").url,
                arguments: [context.package.directoryURL.path, outputFile.path],
                outputFiles: [outputFile]
            ),
        ]
    }
}
