// swift-tools-version: 6.4
import PackageDescription

/// HTTP tests for the generated Swift client sample in `../swift-client`.
let package = Package(
    name: "SwiftClientSampleTests",
    platforms: [
        .macOS(.v15)
    ],
    dependencies: [
        .package(path: "../swift-client"),
        .package(path: "../swift-vapor"),
        .package(url: "https://github.com/modern-swift-dev/roundtrip-swift.git", from: "2.2.0"),
        .package(url: "https://github.com/vapor/vapor.git", from: "4.122.4"),
        .package(url: "https://github.com/apple/swift-nio.git", from: "2.106.1")
    ],
    targets: [
        .testTarget(
            name: "ShowcaseEventStreamClientTests",
            dependencies: [
                .product(name: "Api", package: "swift-client"),
                .product(name: "RoundTrip", package: "roundtrip-swift"),
                .product(name: "RoundTripREST", package: "roundtrip-swift"),
                .product(name: "Vapor", package: "vapor"),
                .product(name: "NIOCore", package: "swift-nio"),
                .product(name: "NIOPosix", package: "swift-nio")
            ]
        ),
        .testTarget(
            name: "ShowcaseMessageChannelClientTests",
            dependencies: [
                .product(name: "Api", package: "swift-client"),
                .product(name: "RoundTrip", package: "roundtrip-swift"),
                .product(name: "RoundTripREST", package: "roundtrip-swift"),
                .product(name: "Vapor", package: "vapor")
            ]
        ),
        .testTarget(
            name: "IdempotencyKeyClientTests",
            dependencies: [
                .product(name: "Api", package: "swift-client"),
                .product(name: "RoundTrip", package: "roundtrip-swift"),
                .product(name: "RoundTripREST", package: "roundtrip-swift"),
                .product(name: "Vapor", package: "vapor")
            ]
        ),
        .testTarget(
            name: "ApiMajorsClientTests",
            dependencies: [
                .product(name: "Api", package: "swift-client"),
                .product(name: "ApiV1", package: "swift-client"),
                .product(name: "RoundTrip", package: "roundtrip-swift"),
                .product(name: "RoundTripREST", package: "roundtrip-swift"),
                .product(name: "Vapor", package: "vapor")
            ]
        ),
        .testTarget(
            name: "ParameterTests",
            dependencies: [
                .product(name: "Api", package: "swift-client"),
                .product(name: "App", package: "swift-vapor"),
                .product(name: "RoundTrip", package: "roundtrip-swift"),
                .product(name: "RoundTripREST", package: "roundtrip-swift"),
                .product(name: "Vapor", package: "vapor")
            ]
        ),
        .testTarget(
            name: "ModelDecodingTests",
            dependencies: [
                .product(name: "Api", package: "swift-client")
            ]
        ),
        .testTarget(
            name: "NextPageClientTests",
            dependencies: [
                .product(name: "Api", package: "swift-client"),
                .product(name: "RoundTrip", package: "roundtrip-swift"),
                .product(name: "RoundTripREST", package: "roundtrip-swift"),
                .product(name: "Vapor", package: "vapor")
            ]
        ),
        .testTarget(
            name: "UploadRequestTests",
            dependencies: [
                .product(name: "ApiUploads", package: "swift-client"),
                .product(name: "RoundTrip", package: "roundtrip-swift"),
                .product(name: "RoundTripREST", package: "roundtrip-swift"),
                .product(name: "Vapor", package: "vapor")
            ]
        ),
        .testTarget(
            name: "RequestURLTests",
            dependencies: [
                .product(name: "Api", package: "swift-client"),
                .product(name: "RoundTrip", package: "roundtrip-swift")
            ]
        )
    ]
)
