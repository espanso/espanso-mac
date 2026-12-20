import Foundation
import Testing
@testable import EspansoUICore

@Suite
struct WelcomeViewModelTests {
    @Test
    func headingWhenStartingFresh() {
        let viewModel = WelcomeViewModel(request: WelcomeRequest(isAlreadyRunning: false))

        #expect(viewModel.heading == "Espanso is running!")
        #expect(viewModel.isAlreadyRunning == false)
    }

    @Test
    func headingWhenAlreadyRunning() {
        let viewModel = WelcomeViewModel(request: WelcomeRequest(isAlreadyRunning: true))

        #expect(viewModel.heading == "Espanso is already running!")
        #expect(viewModel.isAlreadyRunning == true)
    }

    @Test
    func requestDecodesWithDefaultProtocolVersion() throws {
        let json = #"{"is_already_running":true}"#.data(using: .utf8)!
        let request = try JSONDecoder().decode(WelcomeRequest.self, from: json)

        #expect(request.protocolVersion == 1)
        #expect(request.isAlreadyRunning == true)
    }
}
