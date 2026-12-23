// swift-tools-version: 6.0
// Sert seulement aux tests des calculs : l'appli est compilée par build.sh.
import PackageDescription

let package = Package(
    name: "FabQuit",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "Noyau", path: "Sources/Noyau"),
        .testTarget(name: "NoyauTests", dependencies: ["Noyau"], path: "Tests/NoyauTests"),
    ]
)
