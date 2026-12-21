// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "WhimsUI",
    platforms: [.iOS("26.0"), .macOS(.v15)],
    products: [
        .library(name: "WhimsUI", targets: ["WhimsUI"])
    ],
    dependencies: [
        .package(path: "../WhimsCore")
    ],
    targets: [
        .target(
            name: "WhimsUI",
            dependencies: ["WhimsCore"],
            resources: [.copy("Resources/Fonts"), .process("Resources/Characters.xcassets")],
            swiftSettings: [.enableUpcomingFeature("ExistentialAny")]
        ),
        .testTarget(
            name: "WhimsUITests",
            dependencies: ["WhimsUI"]
        )
    ],
    swiftLanguageModes: [.v6]
)
