import Foundation
import Testing
@testable import EspansoUICore

@MainActor
@Suite
struct WizardViewModelTests {
    private func makeViewModel(
        pages: [String],
        run: @escaping (WizardAction) async -> WizardReply = { _ in WizardReply(ok: true) },
        send: @escaping (WizardAction) -> Void = { _ in }
    ) throws -> WizardViewModel {
        let request = WizardRequest(version: "2.4.1", pages: pages)
        return try #require(WizardViewModel(request: request, run: run, send: send))
    }

    @Test
    func failsToInitializeWithNoKnownPages() {
        let request = WizardRequest(version: "2.4.1", pages: ["wrong_edition"])
        let viewModel = WizardViewModel(request: request, run: { _ in WizardReply(ok: true) }, send: { _ in })

        #expect(viewModel == nil)
    }

    @Test
    func unknownPagesAreSkipped() throws {
        let viewModel = try makeViewModel(pages: ["welcome", "wrong_edition", "add_to_path"])

        #expect(viewModel.isWelcome == true)
    }

    @Test
    func welcomeContinuesWithoutAnAction() async throws {
        var actions: [WizardAction] = []
        let viewModel = try makeViewModel(pages: ["welcome", "add_to_path"]) { action in
            actions.append(action)
            return WizardReply(ok: true)
        }

        await viewModel.continueTapped()

        #expect(actions.isEmpty)
        #expect(viewModel.isAddToPath == true)
    }

    @Test
    func autoStartSendsTheChoice() async throws {
        var actions: [WizardAction] = []
        let viewModel = try makeViewModel(pages: ["auto_start"]) { action in
            actions.append(action)
            return WizardReply(ok: true)
        }
        viewModel.autoStart = false

        await viewModel.continueTapped()

        #expect(actions == [.setAutoStart(false)])
    }

    @Test
    func addToPathIsSkippedWhenTheUserSaysNo() async throws {
        var actions: [WizardAction] = []
        let viewModel = try makeViewModel(pages: ["add_to_path"]) { action in
            actions.append(action)
            return WizardReply(ok: true)
        }
        viewModel.addToPath = false

        await viewModel.continueTapped()

        #expect(actions.isEmpty)
        #expect(viewModel.isCompleted == true)
    }

    @Test
    func failedActionShowsTheErrorAndStaysOnThePage() async throws {
        let viewModel = try makeViewModel(pages: ["auto_start", "add_to_path"]) { _ in
            WizardReply(ok: false, error: "denied")
        }

        await viewModel.continueTapped()

        #expect(viewModel.hasError == true)
        #expect(viewModel.error == "denied")
        #expect(viewModel.isAutoStart == true)
    }

    @Test
    func skipMovesPastAFailedAction() async throws {
        let viewModel = try makeViewModel(pages: ["auto_start", "add_to_path"]) { _ in
            WizardReply(ok: false, error: "denied")
        }

        await viewModel.continueTapped()
        viewModel.skip()

        #expect(viewModel.hasError == false)
        #expect(viewModel.isAddToPath == true)
    }

    @Test
    func lastPageSendsCompleteAndCloses() async throws {
        var sent: [WizardAction] = []
        var closed = false
        let viewModel = try makeViewModel(pages: ["welcome"], send: { sent.append($0) })
        viewModel.onClose = { closed = true }

        await viewModel.continueTapped()

        #expect(sent == [.complete])
        #expect(viewModel.isCompleted == true)
        #expect(closed == true)
    }

    @Test
    func moveBundleAndAccessibilityHaveNoContinueButton() throws {
        let moveBundle = try makeViewModel(pages: ["move_bundle"])
        let accessibility = try makeViewModel(pages: ["accessibility"])

        #expect(moveBundle.hasContinueButton == false)
        #expect(accessibility.hasContinueButton == false)
    }

    @Test
    func accessibilityPollsUntilGrantedThenAdvances() async throws {
        let checkCount = Mutex(0)
        var sent: [WizardAction] = []
        let viewModel = try makeViewModel(pages: ["accessibility", "welcome"], run: { action in
            checkCount.increment()
            return WizardReply(ok: checkCount.value >= 2)
        }, send: { sent.append($0) })

        viewModel.start()

        // The polling task loops with a 1-second sleep, so give it a moment to run twice.
        try await Task.sleep(for: .milliseconds(1100))

        #expect(viewModel.isWelcome == true)
    }
}

/// A tiny thread-safe counter, since the polling task runs off the main actor between awaits.
private final class Mutex: @unchecked Sendable {
    private let lock = NSLock()
    private var _value: Int

    init(_ value: Int) {
        _value = value
    }

    var value: Int {
        lock.withLock { _value }
    }

    func increment() {
        lock.withLock { _value += 1 }
    }
}
