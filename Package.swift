// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "espanso-mac",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "EspansoUICore"),
        .executableTarget(
            name: "EspansoUI",
            dependencies: ["EspansoUICore"]
        ),
        .testTarget(
            name: "EspansoUICoreTests",
            dependencies: ["EspansoUICore"]
        ),
    ]
)
