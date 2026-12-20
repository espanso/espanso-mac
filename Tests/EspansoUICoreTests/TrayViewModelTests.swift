import Foundation
import Testing
@testable import EspansoUICore

@Suite
struct TrayViewModelTests {
    @Test
    func togglingSendsEnableAndDisable() {
        var sent: [TrayAction] = []
        let request = TrayRequest(version: "2.4.1", enabled: true)
        let viewModel = TrayViewModel(request: request) { sent.append($0) }

        viewModel.isEnabled = false
        viewModel.isEnabled = true

        #expect(sent == [.disable, .enable])
    }

    @Test
    func firstActionWins() {
        let request = TrayRequest(version: "2.4.1", enabled: true)
        let viewModel = TrayViewModel(request: request) { _ in }

        viewModel.openSearch()
        viewModel.exit()

        #expect(viewModel.finalAction == .openSearch)
    }

    @Test
    func versionTextIsEmptyWhenMissing() {
        let request = TrayRequest(version: "", enabled: true)
        let viewModel = TrayViewModel(request: request) { _ in }

        #expect(viewModel.hasVersion == false)
        #expect(viewModel.version == "")
    }

    @Test
    func noSecureInputWarningWhenAppIsMissing() {
        let request = TrayRequest(version: "2.4.1", enabled: true)
        let viewModel = TrayViewModel(request: request) { _ in }

        #expect(viewModel.hasSecureInputWarning == false)
        #expect(viewModel.secureInputApp == nil)
    }

    @Test
    func secureInputWarningSurfacesTheOffendingApp() {
        let request = TrayRequest(version: "2.4.1", enabled: true, secureInputApp: "1Password")
        let viewModel = TrayViewModel(request: request) { _ in }

        #expect(viewModel.hasSecureInputWarning == true)
        #expect(viewModel.secureInputApp == "1Password")
    }

    @Test
    func fixSecureInputClosesWithTheFixAction() {
        let request = TrayRequest(version: "2.4.1", enabled: true, secureInputApp: "1Password")
        let viewModel = TrayViewModel(request: request) { _ in }

        viewModel.fixSecureInput()

        #expect(viewModel.finalAction == .fixSecureInput)
    }

    @Test
    func requestDecodesWithoutSecureInputApp() throws {
        let json = #"{"protocol_version":1,"version":"2.4.1","enabled":true}"#.data(using: .utf8)!
        let request = try JSONDecoder().decode(TrayRequest.self, from: json)

        #expect(request.secureInputApp == nil)
    }

    @Test
    func requestDecodesWithSecureInputApp() throws {
        let json = #"{"protocol_version":1,"version":"2.4.1","enabled":true,"secure_input_app":"1Password"}"#
            .data(using: .utf8)!
        let request = try JSONDecoder().decode(TrayRequest.self, from: json)

        #expect(request.secureInputApp == "1Password")
    }
}
