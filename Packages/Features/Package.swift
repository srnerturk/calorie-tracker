// swift-tools-version: 6.0
import PackageDescription

/// One target per feature. Features depend only on Domain and DesignSystem, never on Data.
let package = Package(
    name: "Features",
    defaultLocalization: "en",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "Navigation", targets: ["Navigation"]),
        .library(name: "Placeholder", targets: ["Placeholder"]),
        .library(name: "Launch", targets: ["Launch"]),
        .library(name: "Onboarding", targets: ["Onboarding"]),
        .library(name: "Paywall", targets: ["Paywall"]),
        .library(name: "PermissionsSetup", targets: ["PermissionsSetup"]),
    ],
    dependencies: [
        .package(path: "../Domain"),
        .package(path: "../DesignSystem"),
    ],
    targets: [
        .target(name: "Navigation"),
        .target(
            name: "Placeholder",
            dependencies: [
                .product(name: "Domain", package: "Domain"),
                .product(name: "DesignSystem", package: "DesignSystem"),
            ],
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "PlaceholderTests",
            dependencies: [
                "Placeholder",
                .product(name: "Domain", package: "Domain"),
            ]
        ),
        .target(
            name: "Launch",
            dependencies: [
                .product(name: "Domain", package: "Domain"),
                .product(name: "DesignSystem", package: "DesignSystem"),
            ],
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "LaunchTests",
            dependencies: [
                "Launch",
                .product(name: "Domain", package: "Domain"),
            ]
        ),
        .target(
            name: "Onboarding",
            dependencies: [
                .product(name: "Domain", package: "Domain"),
                .product(name: "DesignSystem", package: "DesignSystem"),
            ],
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "OnboardingTests",
            dependencies: [
                "Onboarding",
                .product(name: "Domain", package: "Domain"),
            ]
        ),
        .target(
            name: "Paywall",
            dependencies: [
                .product(name: "Domain", package: "Domain"),
                .product(name: "DesignSystem", package: "DesignSystem"),
            ],
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "PaywallTests",
            dependencies: [
                "Paywall",
                .product(name: "Domain", package: "Domain"),
            ]
        ),
        .target(
            name: "PermissionsSetup",
            dependencies: [
                .product(name: "Domain", package: "Domain"),
                .product(name: "DesignSystem", package: "DesignSystem"),
            ],
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "PermissionsSetupTests",
            dependencies: [
                "PermissionsSetup",
                .product(name: "Domain", package: "Domain"),
            ]
        ),
    ]
)
