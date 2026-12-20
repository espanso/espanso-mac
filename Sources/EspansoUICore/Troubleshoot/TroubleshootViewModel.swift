import Foundation
import Observation

/// Drives the troubleshoot window. Unlike the tray and search, there's no action to send when it
/// closes: espanso keeps running (or not) based on whether `isFatalError` was true when it
/// started, and on whether the configuration still has problems once it changes.
@Observable
public final class TroubleshootViewModel {
    private let sendAnswer: (TroubleshootAnswer) -> Void

    public let heading: String
    public let description: String
    public let groups: [TroubleshootGroup]
    public let configFolder: String?
    public var hasConfigFolder: Bool { configFolder != nil }

    /// espanso always shows the problems that don't let it work.
    public let canHide: Bool

    private var _dontShowAgain = false
    /// "Don't show again". espanso saves each change immediately.
    public var dontShowAgain: Bool {
        get { _dontShowAgain }
        set {
            guard newValue != _dontShowAgain else { return }
            _dontShowAgain = newValue
            sendAnswer(TroubleshootAnswer(dontShowAgain: newValue))
        }
    }

    public init(request: TroubleshootRequest, configFolder: String?, sendAnswer: @escaping (TroubleshootAnswer) -> Void) {
        self.sendAnswer = sendAnswer
        self.heading = request.isFatalError
            ? "Espanso can't load its configuration"
            : "Some of your configuration has problems"
        self.description = request.isFatalError
            ? "It won't work until you fix this. This window closes when you save the changes."
            : "Espanso works, but it may ignore some of your matches or settings. This window closes when you save the changes."
        self.groups = request.errorSets.map(TroubleshootGroup.init)
        self.configFolder = configFolder
        self.canHide = !request.isFatalError
    }
}

/// An `ErrorSet`, as the window shows it.
public struct TroubleshootGroup: Identifiable, Sendable {
    public let id = UUID()
    public let file: String
    public let hasFile: Bool
    /// False if the problem is that the file is missing.
    public let canOpen: Bool
    public let errors: [ConfigError]

    public init(_ set: ErrorSet) {
        self.file = set.file ?? ""
        self.hasFile = set.file?.isEmpty == false
        self.canOpen = set.file.map { FileManager.default.fileExists(atPath: $0) } ?? false
        self.errors = set.errors
    }
}
