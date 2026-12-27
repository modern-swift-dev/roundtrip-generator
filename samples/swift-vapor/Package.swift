// swift-tools-version:6.4
// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import PackageDescription

let package = Package(
    name: "GeneratedApi",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .library(name: "App", targets: ["App"]),
        .executable(name: "Run", targets: ["Run"])
    ],
    dependencies: [
        .package(url: "https://github.com/vapor/vapor.git", from: "4.122.4")
    ],
    targets: [
        .target(
            name: "App",
            dependencies: [
                .product(name: "Vapor", package: "vapor")
            ]
        ),
        .executableTarget(
            name: "Run",
            dependencies: [
                .target(name: "App")
            ]
        )
    ]
)
