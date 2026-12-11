// swift-tools-version: 6.0
import PackageDescription

/// The module is named `DataLayer` because a module called `Data` would shadow `Foundation.Data`.
let package = Package(
    name: "Data",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v17),
        // macOS is supported only so `swift test` runs the persistence suite without a simulator.
        .macOS(.v14),
    ],
    products: [
        .library(name: "DataLayer", targets: ["DataLayer"]),
    ],
    dependencies: [
        .package(path: "../Domain"),
        // Exact: Package.resolved is not committed, so the version is pinned here.
        .package(url: "https://github.com/RevenueCat/purchases-ios-spm.git", exact: "5.108.1"),
    ],
    targets: [
        .target(
            name: "DataLayer",
            dependencies: [
                .product(name: "Domain", package: "Domain"),
                .product(name: "RevenueCat", package: "purchases-ios-spm"),
            ],
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "DataLayerTests",
            dependencies: ["DataLayer", .product(name: "Domain", package: "Domain")]
        ),
    ]
)
