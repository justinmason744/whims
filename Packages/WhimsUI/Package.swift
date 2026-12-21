// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "WhimsUI",
    platforms: [.iOS("26.0"), .macOS(.v15)],
    products: [
        .library(name: "WhimsUI", targets: ["WhimsUI"])
    ],
    dependencies: [
        .package(path: "../WhimsCore"),
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.19.7")
    ],
    targets: [
        .target(
            name: "WhimsUI",
            dependencies: ["WhimsCore"],
            resources: [.copy("Resources/Fonts")],
            swiftSettings: [.enableUpcomingFeature("ExistentialAny")]
        ),
        .testTarget(
            name: "WhimsUITests",
            dependencies: ["WhimsUI"]
        ),
        // Image snapshots: run on an iOS simulator with `make test-ui`, not `swift test`.
        .testTarget(
            name: "WhimsUISnapshotTests",
            dependencies: [
                "WhimsUI",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing")
            ],
            exclude: ["__Snapshots__"]
        )
    ],
    swiftLanguageModes: [.v6]
)
