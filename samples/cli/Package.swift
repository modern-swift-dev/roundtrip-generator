// swift-tools-version: 6.4
import PackageDescription

let generators: [Target.Dependency] = [
    .product(name: "SwiftApiGenerator", package: "roundtrip-generator"),
    .product(name: "SwiftVaporGenerator", package: "roundtrip-generator"),
    .product(name: "KotlinApiGenerator", package: "roundtrip-generator"),
    .product(name: "KotlinAndroidApiGenerator", package: "roundtrip-generator"),
    .product(name: "KotlinSpringBootGenerator", package: "roundtrip-generator"),
    .product(name: "OpenApiYamlGenerator", package: "roundtrip-generator"),
    .product(name: "TypeScriptApiGenerator", package: "roundtrip-generator"),
    .product(name: "TypeScriptBackendGenerator", package: "roundtrip-generator")
]

let package = Package(
    name: "RoundtripGeneratorSample",
    defaultLocalization: "en",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .executable(name: "cli", targets: ["cli"]),
        .executable(name: "edge-cases", targets: ["edge-cases"])
    ],
    dependencies: [
        // Named, because the default name is the checkout folder's.
        .package(name: "roundtrip-generator", path: "../..")
    ],
    targets: [
        .executableTarget(
            name: "cli",
            dependencies: generators,
            path: "src",
        ),
        // Generates and compiles the edge-case contracts; see docs/edge-cases.md.
        .executableTarget(
            name: "edge-cases",
            dependencies: generators,
            path: "edge-cases",
            exclude: ["gradle"],
            plugins: ["ListContracts"],
        ),
        .plugin(
            name: "ListContracts",
            capability: .buildTool(),
            path: "list-contracts",
        )
    ],
    swiftLanguageModes: [.v6],
)
