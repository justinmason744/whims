// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "WhimsData",
    platforms: [.iOS("26.0"), .macOS(.v15)],
    products: [
        .library(name: "WhimsData", targets: ["WhimsData"])
    ],
    dependencies: [
        .package(path: "../WhimsCore")
    ],
    targets: [
        .target(
            name: "WhimsData",
            dependencies: ["WhimsCore"],
            swiftSettings: [.enableUpcomingFeature("ExistentialAny")]
        ),
        .testTarget(
            name: "WhimsDataTests",
            dependencies: ["WhimsData"]
        )
    ],
    swiftLanguageModes: [.v6]
)
