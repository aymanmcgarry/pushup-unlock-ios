// swift-tools-version:6.0
// Only for testing the rules on any computer with `swift test`. The app itself is built from project.yml.
import PackageDescription

let package = Package(
    name: "LockInCore",
    targets: [
        .target(name: "LockInCore", path: "Core/Sources"),
        .testTarget(name: "LockInCoreTests", dependencies: ["LockInCore"], path: "Core/Tests"),
    ],
    swiftLanguageModes: [.v5]
)
