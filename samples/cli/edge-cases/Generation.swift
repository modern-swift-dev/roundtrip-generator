import Foundation
import GeneratorModels
import OpenApiYamlGenerator
import SwiftApiGenerator
import SwiftVaporGenerator
import TypeScriptApiGenerator
import TypeScriptBackendGenerator

struct GeneratedFile {
    let path: String
    let contents: String
}

extension EdgeCase {
    func generate(_ check: Check) throws -> [GeneratedFile] {
        // Servers serve every API major; clients and OpenAPI documents are for one, here the newest.
        let clientPackage = package.majors.last.map { package.major($0) } ?? package
        return switch check.target {
            case .swift:
                try ApiPackageGenerator(package: clientPackage).generatedFiles().map { .init(path: $0.relativePath, contents: $0.contents) }
            case .vapor:
                // `Run` and the manifest are the same for every contract, and the Vapor sample compiles them.
                try SwiftVaporApiPackageGenerator(
                    package: package,
                    options: .init(moduleName: check.moduleName, generatePackage: false, generateRunTarget: false),
                ).generatedFiles().map { .init(path: $0.relativePath, contents: $0.contents) }
            case .typescript:
                try TypeScriptApiPackageGenerator(package: clientPackage, options: .standaloneProject(flavor: .tanStackQuery))
                    .generatedFiles().map { .init(path: $0.relativePath, contents: $0.contents) }
            case .express:
                try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles().map { .init(path: $0.relativePath, contents: $0.contents) }
            case .openapi:
                try OpenApiYamlPackageGenerator(package: clientPackage).generatedFiles().map { .init(path: $0.relativePath, contents: $0.contents) }
        }
    }
}

/// Makes `directory` hold exactly these files. Unchanged files are not touched, so the next build can skip them.
func write(_ files: [GeneratedFile], to directory: URL) throws {
    let fileManager = FileManager.default
    try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
    let paths = Set(files.map(\.path))
    for path in try fileManager.subpathsOfDirectory(atPath: directory.path) where !paths.contains(path) {
        let url = directory.appendingPathComponent(path)
        if try url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true {
            try fileManager.removeItem(at: url)
        }
    }
    for file in files {
        let url = directory.appendingPathComponent(file.path)
        if (try? String(contentsOf: url, encoding: .utf8)) != file.contents {
            try fileManager.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try file.contents.write(to: url, atomically: true, encoding: .utf8)
        }
    }
}
