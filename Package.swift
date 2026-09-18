// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Casement",
    platforms: [.macOS(.v14)],
    targets: [
        // Domain: pure window geometry, no AppKit. Testable.
        .target(name: "CasementCore"),
        // App + infrastructure: menu bar, global hotkeys, Accessibility API.
        .executableTarget(name: "Casement", dependencies: ["CasementCore"]),
        .testTarget(name: "CasementCoreTests", dependencies: ["CasementCore"]),
    ]
)
