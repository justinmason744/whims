// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "WhimsCore",
    platforms: [.iOS("26.0"), .macOS(.v15)],
    products: [
        .library(name: "WhimsCore", targets: ["WhimsCore"])
    ],
    targets: [
        .target(
            name: "WhimsCore",
            resources: [.process("Resources")],
            swiftSettings: [.enableUpcomingFeature("ExistentialAny")]
        ),
        .testTarget(
            name: "WhimsCoreTests",
            dependencies: ["WhimsCore"]
        )
    ],
    swiftLanguageModes: [.v6]
)
