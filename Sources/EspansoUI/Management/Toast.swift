import SwiftUI

/// Lets a view anywhere under `ManagementView` show a brief message near the bottom of the
/// window, the way the prototype's own `showToast()` does. `ManagementView` is the one that
/// actually owns the message and renders it; this just lets its descendants reach it without
/// each one needing its own state and overlay.
private struct ShowToastKey: EnvironmentKey {
    // The closure captures nothing, so sharing it across actors is genuinely safe.
    nonisolated(unsafe) static let defaultValue: (String) -> Void = { _ in }
}

extension EnvironmentValues {
    var showToast: (String) -> Void {
        get { self[ShowToastKey.self] }
        set { self[ShowToastKey.self] = newValue }
    }
}

/// The toast bubble itself, to overlay at the bottom of whichever view owns `message`.
struct ToastOverlay: View {
    let message: String?

    var body: some View {
        if let message {
            Text(message)
                .font(.caption)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(.thinMaterial, in: Capsule())
                .shadow(radius: 6)
                .padding(.bottom, 16)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}
