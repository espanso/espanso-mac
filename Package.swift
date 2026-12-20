// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "espanso-mac",
    platforms: [.macOS(.v26)],
    targets: [
        .target(name: "EspansoUICore"),
        .executableTarget(
            name: "EspansoUI",
            dependencies: ["EspansoUICore"],
            resources: [.copy("Resources/espanso-logo.png")]
        ),
        .testTarget(
            name: "EspansoUICoreTests",
            dependencies: ["EspansoUICore"]
        ),
    ]
)
