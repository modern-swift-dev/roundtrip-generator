// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "api",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v18),
        .macCatalyst(.v18),
        .macOS(.v15),
        .tvOS(.v18),
        .watchOS(.v11),
        .visionOS(.v2)
    ],
    products: [
        .library(name: "Api", targets: ["Api"]),
        // The catalog's v1 client, carried next to the v2 client until the server stops serving v1.
        .library(name: "ApiV1", targets: ["ApiV1"]),
        // Uploads that only `../swift-client-tests` calls.
        .library(name: "ApiUploads", targets: ["ApiUploads"])
    ],
    dependencies: [
        .package(url: "https://github.com/modern-swift-dev/roundtrip-swift.git", from: "3.0.0")
    ],
    targets: [
        .target(
            name: "Api",
            dependencies: [
                .product(name: "RoundTrip", package: "roundtrip-swift"),
                .product(name: "RoundTripREST", package: "roundtrip-swift")
            ],
            path: "src",
        ),
        .target(
            name: "ApiV1",
            dependencies: [
                .product(name: "RoundTrip", package: "roundtrip-swift"),
                .product(name: "RoundTripREST", package: "roundtrip-swift")
            ],
            path: "src-v1",
        ),
        .target(
            name: "ApiUploads",
            dependencies: [
                .product(name: "RoundTrip", package: "roundtrip-swift"),
                .product(name: "RoundTripREST", package: "roundtrip-swift")
            ],
            path: "src-uploads",
        )
    ],
    swiftLanguageModes: [.v6],
)
