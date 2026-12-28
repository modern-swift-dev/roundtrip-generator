// swift-tools-version: 6.4
import PackageDescription

/// HTTP tests for the generated Vapor sample in `../swift-vapor`.
let package = Package(
    name: "SwiftVaporSampleTests",
    platforms: [
        .macOS(.v13)
    ],
    dependencies: [
        .package(path: "../swift-vapor"),
        .package(url: "https://github.com/vapor/vapor.git", from: "4.122.4"),
        .package(url: "https://github.com/swift-server/async-http-client.git", from: "1.37.1"),
        .package(url: "https://github.com/apple/swift-nio.git", from: "2.106.1")
    ],
    targets: [
        .testTarget(
            name: "TenantProjectHTTPTests",
            dependencies: [
                .product(name: "App", package: "swift-vapor"),
                .product(name: "Vapor", package: "vapor"),
                .product(name: "AsyncHTTPClient", package: "async-http-client"),
                .product(name: "NIOCore", package: "swift-nio"),
                .product(name: "NIOPosix", package: "swift-nio")
            ]
        ),
        .testTarget(
            name: "ShowcaseMessageChannelTests",
            dependencies: [
                .product(name: "App", package: "swift-vapor"),
                .product(name: "Vapor", package: "vapor"),
                .product(name: "NIOCore", package: "swift-nio"),
                .product(name: "NIOPosix", package: "swift-nio"),
                .product(name: "NIOWebSocket", package: "swift-nio")
            ]
        ),
        .testTarget(
            name: "ShowcaseEventStreamTests",
            dependencies: [
                .product(name: "App", package: "swift-vapor"),
                .product(name: "Vapor", package: "vapor"),
                .product(name: "AsyncHTTPClient", package: "async-http-client"),
                .product(name: "NIOCore", package: "swift-nio")
            ]
        )
    ]
)
