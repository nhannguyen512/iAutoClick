// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "iAutoClick",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "iAutoClick", targets: ["iAutoClick"])
    ],
    targets: [
        .executableTarget(
            name: "iAutoClick",
            path: "Sources/iAutoClick"
        )
    ]
)
