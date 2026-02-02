// swift-tools-version:5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SketchyBarGUI",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "SketchyBarGUI",
            targets: ["SketchyBarGUI"]
        )
    ],
    targets: [
        .executableTarget(
            name: "SketchyBarGUI",
            path: "SketchyBarGUI",
            sources: [
                // Sources will be handled by Xcode project
            ],
            swiftSettings: [
                .enableExperimentalFeature("StrictConcurrency")
            ]
        )
    ]
)