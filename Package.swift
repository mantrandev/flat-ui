// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FlatKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "FlatKit", targets: ["FlatKit"])
    ],
    targets: [
        .target(name: "FlatKit"),
        .testTarget(name: "FlatKitTests", dependencies: ["FlatKit"])
    ]
)
