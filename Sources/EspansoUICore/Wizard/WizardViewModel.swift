import Foundation
import Observation

/// Drives the wizard: the current page, and the actions that commit each one. The `move_bundle`
/// and `accessibility` pages have no continue button, so `run` is never called for them;
/// `accessibility` instead polls on its own and advances once the permission is granted.
@MainActor
@Observable
public final class WizardViewModel {
    /// Sends an action, and waits for its reply. Can take long: macOS may ask the user for
    /// confirmation before granting the permission.
    private let run: (WizardAction) async -> WizardReply
    /// Sends `.complete`, without waiting for a reply.
    private let send: (WizardAction) -> Void

    private let pages: [WizardPage]
    private var index = 0
    private var accessibilityTask: Task<Void, Never>?

    public let version: String
    public private(set) var isCompleted = false
    /// Called once, after `.complete` is sent, or after the last reply if this was the last page.
    public var onClose: (() -> Void)?

    public var autoStart = true {
        didSet { error = "" }
    }
    public var addToPath = true {
        didSet { error = "" }
    }
    public private(set) var isBusy = false
    public private(set) var error = ""
    public var hasError: Bool { !error.isEmpty }

    /// - Parameters:
    ///   - request: The first message of the conversation.
    ///   - run: Sends an action, and returns its reply.
    ///   - send: Sends `.complete`, fire-and-forget.
    /// Fails if none of the pages are known: espanso starts anyway, and the process should exit
    /// with a non-zero code so espanso opens the wizard again next time.
    public init?(
        request: WizardRequest,
        run: @escaping (WizardAction) async -> WizardReply,
        send: @escaping (WizardAction) -> Void
    ) {
        let pages = request.pages.compactMap(WizardPage.init(wireValue:))
        guard !pages.isEmpty else { return nil }
        self.pages = pages
        self.run = run
        self.send = send
        self.version = request.version.isEmpty ? "" : "Version \(request.version)"
    }

    public var page: WizardPage { pages[index] }
    public var isWelcome: Bool { page == .welcome }
    public var isMoveBundle: Bool { page == .moveBundle }
    public var isAutoStart: Bool { page == .autoStart }
    public var isAddToPath: Bool { page == .addToPath }
    public var isAccessibility: Bool { page == .accessibility }

    /// `move_bundle` and `accessibility` only let the user quit, or wait: there's nothing to
    /// confirm, so no continue button.
    public var hasContinueButton: Bool { page != .moveBundle && page != .accessibility }

    public var continueText: String {
        if hasError { return "Try Again" }
        if index == pages.count - 1 { return "Finish" }
        if isWelcome { return "Get Started" }
        return "Continue"
    }

    /// Call once the window is up, in case the first page is `accessibility`.
    public func start() {
        if page == .accessibility {
            startPollingAccessibility()
        }
    }

    public func continueTapped() async {
        guard !isBusy, !isCompleted, hasContinueButton else { return }

        let action: WizardAction? = switch page {
        case .autoStart: .setAutoStart(autoStart)
        case .addToPath: addToPath ? .addToPath : nil
        case .welcome, .moveBundle, .accessibility: nil
        }

        if let action {
            error = ""
            isBusy = true
            let reply = await run(action)
            isBusy = false
            guard reply.ok else {
                error = (reply.error?.isEmpty == false) ? reply.error! : "Unknown error"
                return
            }
        }

        goToNextPage()
    }

    /// Goes to the next page although the last action failed.
    public func skip() {
        guard !isBusy, hasError else { return }
        goToNextPage()
    }

    /// True for as long as the accessibility page is polling, not just while a single check is
    /// in flight: there's no busy spinner for the whole wait otherwise.
    public private(set) var isWaitingForAccessibility = false

    public func promptAccessibility() async {
        guard !isBusy else { return }
        isBusy = true
        _ = await run(.promptAccessibility)
        isBusy = false
    }

    private func startPollingAccessibility() {
        accessibilityTask?.cancel()
        isWaitingForAccessibility = true
        accessibilityTask = Task { [weak self] in
            while let self, !Task.isCancelled {
                let reply = await self.run(.checkAccessibility)
                guard !Task.isCancelled else { return }
                if reply.ok {
                    self.isWaitingForAccessibility = false
                    self.goToNextPage()
                    return
                }
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    private func goToNextPage() {
        accessibilityTask?.cancel()
        isWaitingForAccessibility = false
        error = ""
        if index == pages.count - 1 {
            isCompleted = true
            send(.complete)
            onClose?()
            return
        }

        index += 1
        if page == .accessibility {
            startPollingAccessibility()
        }
    }
}
