// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "BaseViewLoaded",
    platforms: [.iOS(.v27), .macOS(.v27)],
    products: [
        .library(
            name: "BaseViewLoaded",
            targets: ["BaseViewLoaded"]
        ),
    ],
    targets: [
        .target(
            name: "BaseViewLoaded",
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
        .testTarget(
            name: "BaseViewLoadedTests",
            dependencies: ["BaseViewLoaded"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
    ]
)
