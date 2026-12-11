// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CapgoCapacitorEdgeToEdge",
    platforms: [.iOS(.v16)],
    products: [
        .library(
            name: "CapgoCapacitorEdgeToEdge",
            targets: ["EdgeToEdgePlugin"])
    ],
    dependencies: [
        .package(url: "https://github.com/ionic-team/capacitor.git", from: "9.0.0")
    ],
    targets: [
        .target(
            name: "EdgeToEdgePlugin",
            dependencies: [
                .product(name: "Capacitor", package: "capacitor")
            ],
            path: "ios/Sources/EdgeToEdgePlugin"),
        .testTarget(
            name: "EdgeToEdgePluginTests",
            dependencies: ["EdgeToEdgePlugin"],
            path: "ios/Tests/EdgeToEdgePluginTests")
    ]
)
