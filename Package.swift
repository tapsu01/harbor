// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Harbor",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "HarborCore",
            targets: ["HarborCore"]
        ),
        .executable(
            name: "HarborApp",
            targets: ["HarborApp"]
        )
    ],
    targets: [
        .target(
            name: "HarborCore"
        ),
        .executableTarget(
            name: "HarborApp",
            dependencies: ["HarborCore"],
            exclude: ["Resources/Info.plist"]
        ),
        .testTarget(
            name: "HarborCoreTests",
            dependencies: ["HarborCore"]
        )
    ]
)
