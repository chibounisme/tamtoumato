// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "tamtoumato",
    platforms: [.macOS("27.0")],
    targets: [
        .executableTarget(name: "tamtoumato"),
        .testTarget(name: "tamtoumatoTests", dependencies: ["tamtoumato"])
    ]
)
