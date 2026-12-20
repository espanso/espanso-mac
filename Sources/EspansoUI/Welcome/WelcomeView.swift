import EspansoUICore
import SwiftUI

struct WelcomeView: View {
    let viewModel: WelcomeViewModel
    let onClose: () -> Void

    @State private var tryText = ""

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 20) {
                Spacer(minLength: 0)

                VStack(spacing: 8) {
                    Text(viewModel.heading)
                        .font(.title.weight(.semibold))
                        .multilineTextAlignment(.center)

                    Text("You should see its icon in the menu bar, near the clock.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                MenuBarIllustration()

                Color.clear.frame(height: 180)

                VStack(spacing: 6) {
                    Text("Type :espanso here to try it")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    TextField("", text: $tryText)
                        .textFieldStyle(.roundedBorder)
                        .disableAutocorrection(true)
                        .frame(width: 220)
                }

                Link("Read the Documentation", destination: URL(string: "https://espanso.org/docs/get-started/")!)
                    .font(.subheadline)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Divider()

            HStack {
                Spacer()
                Button("Got it", action: onClose)
                    .buttonStyle(.glassProminent)
                    .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
        }
        .frame(width: 460, height: 520)
    }
}

/// The corner of a Mac's menu bar, drawn so that it follows the system theme, with espanso's icon
/// highlighted among the status items near the clock.
private struct MenuBarIllustration: View {
    var body: some View {
        HStack(spacing: 14) {
            Spacer()
            Image(systemName: "wifi")
            Image(systemName: "battery.75")
            ZStack {
                Circle()
                    .strokeBorder(Color.accentColor, lineWidth: 2)
                    .frame(width: 26, height: 26)
                EspansoMenuBarGlyph()
                    .frame(width: 16, height: 16)
            }
            Text("9:41")
                .font(.system(size: 11))
                .monospacedDigit()
        }
        .font(.system(size: 13))
        .foregroundStyle(.secondary)
        .padding(.horizontal, 14)
        .frame(width: 360, height: 30)
        .background(.quaternary.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(.separator)
        )
        .shadow(color: .black.opacity(0.25), radius: 10, y: 6)
    }
}

/// The uncolored glyph espanso actually shows in the menu bar (a template image, so the system
/// tints it to match the other status items), not the colored app icon.
private struct EspansoMenuBarGlyph: View {
    private static let image: NSImage? = {
        guard let url = Bundle.module.url(forResource: "espanso-menubar-icon", withExtension: "png") else {
            return nil
        }
        let image = NSImage(contentsOf: url)
        image?.isTemplate = true
        return image
    }()

    var body: some View {
        if let image = Self.image {
            Image(nsImage: image)
                .resizable()
                .aspectRatio(contentMode: .fit)
        }
    }
}
