import Foundation
import GeneratorModels

/// A command-line entry point that generates the Swift client and exits the process.
///
/// Use ``ApiPackageGenerator`` to handle errors yourself or to choose a ``SwiftOutputPolicy``.
public struct ApiGeneratorTool {
    /// The package to generate.
    public let package: ApiPackage

    /// Creates a tool for `package`.
    public init(package: ApiPackage) {
        self.package = package
    }

    /// Validates the package, writes the client to its `targetDirUrl` and ends the process.
    ///
    /// It does not return: it calls `exit(0)` on success, and on failure prints the error and calls
    /// `exit(1)`. The arguments are ignored. The whole output directory is replaced, as with
    /// ``SwiftOutputPolicy/replaceDirectory``.
    public func execute(_: [String]) {
        do {
            try ApiPackageValidator(package: package).validate()

            let generator = ApiPackageGenerator(package: package)
            try generator.write()

            print("Success! ✅")
            exit(0)
        } catch {
            print(error.localizedDescription)
            exit(1)
        }
    }

    /// Description displayed in Help
    public var description: String {
        "API Code Generator"
    }
}
