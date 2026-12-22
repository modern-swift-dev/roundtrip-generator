import Foundation

/// Options for the OpenAPI document that ``OpenApiYamlPackageGenerator`` writes.
public struct OpenApiYamlGeneratorOptions: Sendable, Equatable {
    /// The `info.title` of the document. `nil` uses the package name.
    public let title: String?
    /// The `info.version` of the document.
    public let version: String
    /// The URLs listed under `servers`. An empty list leaves the section out.
    public let servers: [String]
    /// The path of the document, relative to the output directory.
    public let fileName: String

    /// Creates options.
    ///
    /// - Parameters:
    ///   - title: The `info.title`, or `nil` to use the package name.
    ///   - version: The `info.version`.
    ///   - servers: The server URLs.
    ///   - fileName: The path of the document, relative to the output directory.
    public init(
        title: String? = nil,
        version: String = "1.0.0",
        servers: [String] = [],
        fileName: String = "openapi.yaml",
    ) {
        self.title = title
        self.version = version
        self.servers = servers
        self.fileName = fileName
    }
}
