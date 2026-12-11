// swift-tools-version: 6.0
import PackageDescription

/// The module is named `DataLayer` because a module called `Data` would shadow `Foundation.Data`.
let package = Package(
    name: "Data",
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
    ],
    targets: [
        .target(
            name: "DataLayer",
            dependencies: [.product(name: "Domain", package: "Domain")]
        ),
        .testTarget(
            name: "DataLayerTests",
            dependencies: ["DataLayer", .product(name: "Domain", package: "Domain")]
        ),
    ]
)
