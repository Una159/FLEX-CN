// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "VisualLab",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "VisualLabCore", targets: ["VisualLabCore"]),
        .library(name: "VisualLabUI", targets: ["VisualLabUI"])
    ],
    targets: [
        .target(name: "VisualLabCore"),
        .target(name: "VisualLabUI", dependencies: ["VisualLabCore"]),
        .testTarget(name: "VisualLabCoreTests", dependencies: ["VisualLabCore"])
    ]
)
