import EspansoUICore
import SwiftUI

struct PackagesView: View {
    @State private var installed: Set<String> = Set(
        ManagementSampleData.packages.filter(\.installed).map(\.id)
    )

    private let columns = [GridItem(.adaptive(minimum: 220, maximum: 280), spacing: 14)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Packages (Espanso Hub)").font(.title3).bold()
                    Text("Install and manage community trigger collections.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(ManagementSampleData.packages) { package in
                        card(package)
                    }
                }
            }
            .padding(20)
        }
    }

    private func card(_ package: SamplePackage) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(package.name).bold()
            Text("by \(package.author)")
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(package.summary)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 4)

            installButton(package)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 140)
        .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 10))
    }

    @ViewBuilder
    private func installButton(_ package: SamplePackage) -> some View {
        let toggle = {
            if installed.contains(package.id) {
                installed.remove(package.id)
            } else {
                installed.insert(package.id)
            }
        }

        if installed.contains(package.id) {
            Button("Installed", action: toggle).buttonStyle(.bordered).controlSize(.small)
        } else {
            Button("Install", action: toggle).buttonStyle(.borderedProminent).controlSize(.small)
        }
    }
}
