// swift-tools-version:6.0
// Only for testing the rules on any computer with `swift test`. The app itself is built from project.yml.
import PackageDescription

let package = Package(
    name: "PalmsDownCore",
    targets: [
        .target(name: "PalmsDownCore", path: "Core/Sources"),
        .testTarget(name: "PalmsDownCoreTests", dependencies: ["PalmsDownCore"], path: "Core/Tests"),
    ],
    swiftLanguageModes: [.v5]
)
