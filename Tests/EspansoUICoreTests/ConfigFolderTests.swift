import Foundation
import Testing
@testable import EspansoUICore

@Suite
struct ConfigFolderTests {
    @Test
    func envVariableWinsWhenItIsADirectory() throws {
        let fileManager = FileManager.default
        let tempDir = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try fileManager.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: tempDir) }

        let found = ConfigFolder.find(
            environment: ["ESPANSO_CONFIG_DIR": tempDir.path],
            home: "/nonexistent-home",
            fileManager: fileManager
        )

        #expect(found == tempDir.path)
    }

    @Test
    func envVariableIsIgnoredWhenItIsNotADirectory() {
        let found = ConfigFolder.find(
            environment: ["ESPANSO_CONFIG_DIR": "/definitely/not/a/real/path"],
            home: "/also-nonexistent-home",
            fileManager: .default
        )

        #expect(found == nil)
    }

    @Test
    func fallsBackToHomeEspansoDirectory() throws {
        let fileManager = FileManager.default
        let home = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let configDir = home.appendingPathComponent(".espanso")
        try fileManager.createDirectory(at: configDir, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: home) }

        let found = ConfigFolder.find(environment: [:], home: home.path, fileManager: fileManager)

        #expect(found == configDir.path)
    }

    @Test
    func returnsNilWhenNothingExists() {
        let found = ConfigFolder.find(environment: [:], home: "/definitely/not/a/real/home", fileManager: .default)

        #expect(found == nil)
    }
}
