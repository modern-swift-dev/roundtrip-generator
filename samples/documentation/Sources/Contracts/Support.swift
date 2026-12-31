import Foundation
import GeneratorModels
import KotlinAndroidApiGenerator
import KotlinApiGenerator
import KotlinSpringBootGenerator
import OpenApiYamlGenerator
import SwiftApiGenerator
import SwiftVaporGenerator
import TypeScriptApiGenerator
import TypeScriptBackendGenerator

typealias Sample = @Sendable () async throws -> Void

/// Runs one sample, in an empty directory, because samples write to relative paths.
///
/// The argument is a key of `samples`, which `Scripts/test-documentation-samples.py` writes: the page and the line.
@main
enum Contracts {
    static func main() async throws {
        let name = CommandLine.arguments[1]
        guard let sample = samples[name] else {
            fatalError("No sample at \(name)")
        }
        let files = FileManager.default
        let directory = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        // One level down, so a sample can also write next to its own package.
        let packageDirectory = directory.appendingPathComponent("api-generator")
        try files.createDirectory(at: packageDirectory, withIntermediateDirectories: true)
        _ = files.changeCurrentDirectoryPath(packageDirectory.path)

        var failure: any Error?
        do {
            try await sample()
        } catch {
            failure = error
        }
        try files.removeItem(at: directory)
        if let failure {
            FileHandle.standardError.write(Data("\(name): error: \(failure.localizedDescription)\n".utf8))
            exit(1)
        }
    }
}

/// Generates the contracts that a sample declares for all eight targets, whatever the sample does with them.
///
/// - parameter values: Every constant of the sample. Operations, services and modules get a package of their own.
func generate(_ values: [Any]) throws {
    let types = values.compactMap { $0 as? ApiTypeSchema }
    for value in values {
        switch value {
            case let package as ApiPackage:
                try generate(package)
            case let module as ApiModule:
                try generate(ApiPackage(name: "Example", targetDirUrl: .temporaryDirectory, modules: [module]))
            case let service as ApiService:
                try generate([ApiModule(name: "Samples", definitions: [service])])
            case let operation as ApiOperation:
                try generate([ApiModule(name: "Samples", definitions: [ApiService(name: "Sample", operations: [operation], references: types)])])
            case let resource as ApiRestResource:
                try generate([ApiRestResourceGroup(name: "Samples", resources: [resource]).module()])
            default:
                break
        }
    }
}

private func generate(_ package: ApiPackage) throws {
    // Servers serve every API major. Clients and OpenAPI documents are for one.
    for package in package.majors.isEmpty ? [package] : package.majors.map({ package.major($0) }) {
        _ = try ApiPackageGenerator(package: package).generatedFiles()
        _ = try KotlinApiPackageGenerator(package: package).generatedFiles()
        _ = try KotlinAndroidApiPackageGenerator(package: package).generatedFiles()
        _ = try TypeScriptApiPackageGenerator(package: package, options: .init(flavor: .tanStackQuery)).generatedFiles()
        _ = try OpenApiYamlPackageGenerator(package: package).generatedFiles()
    }
    _ = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
    _ = try KotlinSpringBootApiPackageGenerator(package: package).generatedFiles()
    _ = try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles()
}
