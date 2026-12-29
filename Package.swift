// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "skip-the-rest-swift",
    platforms: [.macOS(.v12), .iOS(.v15), .tvOS(.v15), .watchOS(.v8), .visionOS(.v1)],
    products: [.library(name: "SkipTheRest", targets: ["SkipTheRest"])],
    targets: [
        .target(name: "SkipTheRest"),
        .testTarget(name: "SkipTheRestTests", dependencies: ["SkipTheRest"]),
    ]
)
