// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FlatUI",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "FlatUI", targets: ["FlatUI"])
    ],
    targets: [
        .target(name: "FlatUI"),
        .testTarget(name: "FlatUITests", dependencies: ["FlatUI"])
    ]
)
