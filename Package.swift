// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "TabBarKit",
    platforms: [.macOS(.v27)],
    products: [
        .library(name: "TabRouting", targets: ["TabRouting"]),
        .library(name: "TabBarKit", targets: ["TabBarKit"]),
    ],
    targets: [
        .target(name: "TabRouting"),
        .target(name: "TabBarKit", dependencies: ["TabRouting"]),
        .testTarget(name: "TabBarKitTests", dependencies: ["TabBarKit", "TabRouting"]),
    ]
)
