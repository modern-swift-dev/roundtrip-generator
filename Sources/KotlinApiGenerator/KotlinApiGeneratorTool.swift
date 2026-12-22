import Foundation
import GeneratorModels

/// A command-line entry point that writes the Kotlin Multiplatform client and exits the process.
public struct KotlinApiGeneratorTool {
    /// The API package to generate.
    public let package: ApiPackage
    /// The generator options.
    public let options: KotlinGeneratorOptions

    /// Creates the tool.
    public init(package: ApiPackage, options: KotlinGeneratorOptions = .init()) {
        self.package = package
        self.options = options
    }

    /// Writes the client, prints the outcome and ends the process. The arguments are ignored.
    ///
    /// The process exits with status 0 on success. On failure it prints the error and exits with status 1.
    public func execute(_: [String]) {
        do {
            try KotlinApiPackageGenerator(package: package, options: options).write()
            print("Success!")
            exit(0)
        } catch {
            print(error.localizedDescription)
            exit(1)
        }
    }

    /// The name of the tool.
    public var description: String {
        "Kotlin API Code Generator"
    }
}
