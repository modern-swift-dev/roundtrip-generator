import Foundation
import GeneratorModels

/// A command-line entry point that generates the Vapor server and exits the process.
///
/// Use ``SwiftVaporApiPackageGenerator`` to handle errors yourself.
public struct SwiftVaporApiGeneratorTool {
    /// The package to generate.
    public let package: ApiPackage
    /// The layout and naming of the generated server.
    public let options: SwiftVaporGeneratorOptions

    /// Creates a tool for `package`. The default options generate a standalone project.
    public init(package: ApiPackage, options: SwiftVaporGeneratorOptions = .init()) {
        self.package = package
        self.options = options
    }

    /// Writes the server to the package's `targetDirUrl` and ends the process.
    ///
    /// It does not return: it calls `exit(0)` on success, and on failure prints the error and calls
    /// `exit(1)`. The arguments are ignored.
    public func execute(_: [String]) {
        do {
            try SwiftVaporApiPackageGenerator(package: package, options: options).write()
            print("Success!")
            exit(0)
        } catch {
            print(error.localizedDescription)
            exit(1)
        }
    }

    /// The tool's display name.
    public var description: String {
        "Swift Vapor API Code Generator"
    }
}
