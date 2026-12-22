import Foundation
import GeneratorModels

/// An entry point for command-line tools that writes the Express server code.
public struct TypeScriptBackendGeneratorTool {
    /// The API package to generate.
    public let package: ApiPackage
    /// The generator options.
    public let options: TypeScriptBackendGeneratorOptions

    /// Creates the tool.
    public init(package: ApiPackage, options: TypeScriptBackendGeneratorOptions = .init()) {
        self.package = package
        self.options = options
    }

    /// Generates and writes the files. Unlike the tools of the other generators, it returns to the caller.
    ///
    /// - Throws: Whatever ``TypeScriptBackendApiPackageGenerator/write()`` throws.
    public func run() throws {
        try TypeScriptBackendApiPackageGenerator(package: package, options: options).write()
    }
}
