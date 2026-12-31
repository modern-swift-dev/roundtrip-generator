// swift-tools-version: 6.4
import PackageDescription

/// Compiles the Swift samples of the README and the site. `Scripts/test-documentation-samples.py` writes them into the three
/// targets as `*.generated.swift`, by what a sample imports.
let settings: [SwiftSetting] = [
    .enableUpcomingFeature("MemberImportVisibility"),
    // Errors point to the guides, which are all called index.md. The compiler warns about that in every file.
    .unsafeFlags(["-suppress-warnings"])
]

let package = Package(
    name: "DocumentationSamples",
    platforms: [
        .macOS(.v15)
    ],
    dependencies: [
        // Named, because the default name is the checkout folder's.
        .package(name: "roundtrip-generator", path: "../.."),
        .package(path: "../swift-client"),
        .package(path: "../swift-vapor"),
        .package(url: "https://github.com/modern-swift-dev/roundtrip-swift.git", from: "4.0.0"),
        .package(url: "https://github.com/vapor/vapor.git", from: "4.122.4")
    ],
    targets: [
        // Contracts, which it also runs.
        .executableTarget(
            name: "Contracts",
            dependencies: [
                .product(name: "GeneratorModels", package: "roundtrip-generator"),
                .product(name: "SwiftApiGenerator", package: "roundtrip-generator"),
                .product(name: "SwiftVaporGenerator", package: "roundtrip-generator"),
                .product(name: "KotlinApiGenerator", package: "roundtrip-generator"),
                .product(name: "KotlinAndroidApiGenerator", package: "roundtrip-generator"),
                .product(name: "KotlinSpringBootGenerator", package: "roundtrip-generator"),
                .product(name: "OpenApiYamlGenerator", package: "roundtrip-generator"),
                .product(name: "TypeScriptApiGenerator", package: "roundtrip-generator"),
                .product(name: "TypeScriptBackendGenerator", package: "roundtrip-generator")
            ],
            swiftSettings: settings,
        ),
        // Code that uses the generated Swift client in `../swift-client`.
        .target(
            name: "Client",
            dependencies: [
                .product(name: "Api", package: "swift-client"),
                .product(name: "RoundTrip", package: "roundtrip-swift"),
                .product(name: "RoundTripREST", package: "roundtrip-swift")
            ],
            swiftSettings: settings,
        ),
        // Code that uses the generated Vapor server in `../swift-vapor`.
        .target(
            name: "Server",
            dependencies: [
                .product(name: "App", package: "swift-vapor"),
                .product(name: "Vapor", package: "vapor")
            ],
            swiftSettings: settings,
        )
    ],
    swiftLanguageModes: [.v6],
)
