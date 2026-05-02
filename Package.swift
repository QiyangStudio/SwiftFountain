// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SwiftFountain",
    platforms: [
        .macOS(.v12),
        .iOS(.v15),
        .tvOS(.v15),
        .watchOS(.v8),
    ],
    products: [
        .library(
            name: "SwiftFountain",
            targets: ["SwiftFountain"]
        ),
        .library(
            name: "SwiftFountainSwiftUI",
            targets: ["SwiftFountainSwiftUI"]
        ),
    ],
    targets: [
        .target(
            name: "SwiftFountain"
        ),
        .target(
            name: "SwiftFountainSwiftUI",
            dependencies: ["SwiftFountain"]
        ),
        .testTarget(
            name: "SwiftFountainTests",
            dependencies: ["SwiftFountain"]
        ),
    ]
)
