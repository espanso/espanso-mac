import Foundation
import Testing
@testable import EspansoUICore

@Suite
struct TroubleshootViewModelTests {
    private func makeRequest(isFatalError: Bool = false) -> TroubleshootRequest {
        TroubleshootRequest(
            isFatalError: isFatalError,
            errorSets: [
                ErrorSet(
                    file: "/home/user/.espanso/match/base.yml",
                    errors: [ConfigError(level: "error", message: "unable to parse match")]
                ),
                ErrorSet(file: nil, errors: [ConfigError(level: "warning", message: "a global warning")]),
            ]
        )
    }

    @Test
    func fatalErrorCantBeHidden() {
        let viewModel = TroubleshootViewModel(request: makeRequest(isFatalError: true), configFolder: nil) { _ in }

        #expect(viewModel.canHide == false)
        #expect(viewModel.heading == "Espanso can't load its configuration")
    }

    @Test
    func nonFatalErrorCanBeHidden() {
        let viewModel = TroubleshootViewModel(request: makeRequest(), configFolder: nil) { _ in }

        #expect(viewModel.canHide == true)
        #expect(viewModel.heading == "Some of your configuration has problems")
    }

    @Test
    func groupsMirrorTheErrorSets() {
        let viewModel = TroubleshootViewModel(request: makeRequest(), configFolder: nil) { _ in }

        #expect(viewModel.groups.count == 2)
        #expect(viewModel.groups[0].file == "/home/user/.espanso/match/base.yml")
        #expect(viewModel.groups[0].hasFile == true)
        #expect(viewModel.groups[0].canOpen == false) // the file doesn't actually exist
        #expect(viewModel.groups[1].hasFile == false)
    }

    @Test
    func configFolderIsOptional() {
        let withFolder = TroubleshootViewModel(request: makeRequest(), configFolder: "/home/user/.espanso") { _ in }
        let withoutFolder = TroubleshootViewModel(request: makeRequest(), configFolder: nil) { _ in }

        #expect(withFolder.hasConfigFolder == true)
        #expect(withoutFolder.hasConfigFolder == false)
    }

    @Test
    func togglingDontShowAgainSendsTheAnswerOnce() {
        var sent: [Bool] = []
        let viewModel = TroubleshootViewModel(request: makeRequest(), configFolder: nil) { sent.append($0.dontShowAgain) }

        viewModel.dontShowAgain = true
        viewModel.dontShowAgain = true // no change, shouldn't send again
        viewModel.dontShowAgain = false

        #expect(sent == [true, false])
    }

    @Test
    func requestDecodesWithDefaultProtocolVersion() throws {
        let json = #"""
        {
          "is_fatal_error": false,
          "error_sets": [
            { "file": "base.yml", "errors": [{ "level": "error", "message": "boom" }] }
          ]
        }
        """#.data(using: .utf8)!
        let request = try JSONDecoder().decode(TroubleshootRequest.self, from: json)

        #expect(request.protocolVersion == 1)
        #expect(request.isFatalError == false)
        #expect(request.errorSets.count == 1)
        #expect(request.errorSets[0].file == "base.yml")
    }
}
