/// Drives the welcome window. There's nothing to change while it's open, so unlike the other
/// windows this isn't `@Observable`.
public struct WelcomeViewModel: Sendable {
    public let heading: String
    public let isAlreadyRunning: Bool

    public init(request: WelcomeRequest) {
        self.heading = request.isAlreadyRunning ? "Espanso is already running!" : "Espanso is running!"
        self.isAlreadyRunning = request.isAlreadyRunning
    }
}
