import Foundation
import GeneratorModels
import SwiftApiGenerator
import SwiftVaporGenerator
import Testing

/// Compiles the models of the Swift client and of Vapor, and compares their values.
struct SwiftModelEqualityTests {
    enum Generator: CaseIterable {
        case client
        case vapor

        func files(for package: ApiPackage) throws -> [(path: String, contents: String)] {
            switch self {
                case .client: try ApiPackageGenerator(package: package).generatedFiles().map { ($0.relativePath, $0.contents) }
                case .vapor: try SwiftVaporApiPackageGenerator(package: package).generatedFiles().map { ($0.relativePath, $0.contents) }
            }
        }
    }

    @Test(arguments: Generator.allCases) func `models are compared by their flagged properties, or by all of them`(generator: Generator) throws {
        let point = ApiTypeSchema.object("Point", protocols: ["Hashable"]) {
            ApiModelProperty.int("x")
            ApiModelProperty.int("y")
        }
        let label = ApiTypeSchema.object("Label", protocols: ["Equatable"]) {
            ApiModelProperty.string("text")
            ApiModelProperty.ref("point", of: point)
        }
        let row = ApiTypeSchema.object("Row", protocols: ["Hashable"]) {
            ApiModelProperty.int("id", equatable: true)
            ApiModelProperty.object("cells", of: .object("Cells") { ApiModelProperty.string("first") })
        }
        let mixed = ApiTypeSchema.object("Mixed") {
            ApiModelProperty.int("id", hashable: true)
            ApiModelProperty.string("name", equatable: true)
            ApiModelProperty.string("note")
        }
        let shape = ApiTypeSchema.dynamicObject(
            typeName: "Shape",
            objectTypes: [(objectTypeName: "point", objectTypeRawName: "point", objectType: point.asRef)],
            supportGarbage: false,
            extraProperties: [.string("name")],
        )
        let box = ApiTypeSchema.object("Box", protocols: ["Hashable"], isValueType: false) { ApiModelProperty.int("id") }
        let layer = ApiTypeSchema.object("Layer", protocols: ["Hashable"], isValueType: false) {
            ApiModelProperty.int("id", equatable: true)
            ApiModelProperty.string("note")
        }

        try run(generator, models: [point, label, row, mixed, shape, box, layer], """
        check(Point(x: 1, y: 2) == Point(x: 1, y: 2))
        check(Point(x: 1, y: 2) != Point(x: 9, y: 9))
        check(Set([Point(x: 1, y: 2), Point(x: 9, y: 9), Point(x: 1, y: 2)]).count == 2)

        check(Label(text: "a", point: Point(x: 1, y: 2)) == Label(text: "a", point: Point(x: 1, y: 2)))
        check(Label(text: "a", point: Point(x: 1, y: 2)) != Label(text: "a", point: Point(x: 1, y: 3)))

        let cells = try JSONDecoder().decode(Row.self, from: Data(#"{"id": 1, "cells": {"first": "a"}}"#.utf8))
        let otherCells = try JSONDecoder().decode(Row.self, from: Data(#"{"id": 1, "cells": {"first": "b"}}"#.utf8))
        let otherRow = try JSONDecoder().decode(Row.self, from: Data(#"{"id": 2, "cells": {"first": "a"}}"#.utf8))
        check(cells == otherCells)
        check(cells != otherRow)
        check(Set([cells, otherCells, otherRow]).count == 2)

        check(Mixed(id: 1, name: "a", note: "x") == Mixed(id: 1, name: "a", note: "y"))
        check(Mixed(id: 1, name: "a", note: "x") != Mixed(id: 1, name: "b", note: "x"))
        check(Mixed(id: 1, name: "a", note: "x") != Mixed(id: 2, name: "a", note: "x"))
        check(Mixed(id: 1, name: "a", note: "x").hashValue == Mixed(id: 1, name: "b", note: "y").hashValue)

        check(Shape.point("a", Point(x: 1, y: 2)) == Shape.point("a", Point(x: 1, y: 2)))
        check(Set([Shape.point("a", Point(x: 1, y: 2)), .point("b", Point(x: 1, y: 2))]).count == 2)

        let box = Box(id: 1)
        check(box == box)
        check(box != Box(id: 1))
        check(Layer(id: 1, note: "a") == Layer(id: 1, note: "b"))
        check(Set([Layer(id: 1, note: "a"), Layer(id: 1, note: "b"), Layer(id: 2, note: "a")]).count == 2)
        """)
    }

    @Test(arguments: Generator.allCases) func `defaults have the values of the contract`(generator: Generator) throws {
        let page = ApiTypeSchema.object("Page") {
            ApiModelProperty.url("home", initialValue: URL(string: "https://example.com/a?b=c"))
            ApiModelProperty.string("title", initialValue: "None")
            ApiModelProperty.url("next", initialValue: URL(string: "https://example.com/next"))
        }

        try run(generator, models: [page], """
        check(Page().home.absoluteString == "https://example.com/a?b=c")
        check(Page().title == "None")
        check(Page().next.absoluteString == "https://example.com/next")
        """)
    }

    @Test(arguments: Generator.allCases) func `a model compared by a type without equality is refused`(generator: Generator) {
        let size = ApiTypeSchema.object("Size") { ApiModelProperty.int("width") }
        let shelves: [ApiTypeSchema] = [
            .object("Shelf") { ApiModelProperty.object("size", of: size, equatable: true) },
            .object("Shelf") { ApiModelProperty.array("size", of: size, hashable: true) },
            .object("Shelf", protocols: ["Equatable"]) { ApiModelProperty.object("size", of: size) },
            .object("Shelf", protocols: ["Hashable"], isValueType: false) { ApiModelProperty.object("size", of: size, equatable: true) }
        ]
        for shelf in shelves {
            let error = #expect(throws: ApiValidationError.self) {
                try generator.files(for: package(models: [shelf]))
            }
            #expect(error?.localizedDescription.contains("Object Type named Shelf is Equatable, but the type") == true)
            #expect(error?.localizedDescription.contains("of its property size is not") == true)
        }

        let point = ApiTypeSchema.object("Point", protocols: ["Equatable"]) { ApiModelProperty.int("x") }
        let error = #expect(throws: ApiValidationError.self) {
            try generator.files(for: package(models: [point, .object("Line", protocols: ["Hashable"]) { ApiModelProperty.ref("start", of: point) }]))
        }
        #expect(error?.localizedDescription.contains("Object Type named Line is Hashable, but the type Point of its property start is not") == true)
    }

    private func package(models: [ApiTypeSchema]) -> ApiPackage {
        ApiPackage(name: "Example", targetDirUrl: FileManager.default.temporaryDirectory, references: models) {
            ApiModule(name: "Work") {
                ApiService(name: "Items") {
                    ApiOperation.delete(name: "clear", path: .relative("/items"))
                }
            }
        }
    }

    /// Compiles the models without the libraries of their package, which they do not use, and runs `script` with them.
    private func run(_ generator: Generator, models: [ApiTypeSchema], _ script: String) throws {
        let declarations = try generator.files(for: package(models: models))
            .filter { file in
                // Vapor has a file for every model, also for inline ones. The client nests those in their parent.
                file.path.contains("/Models/") || models.contains { file.path.hasSuffix("/\($0.typeName ?? "").generated.swift") }
            }
            .map { $0.contents.split(separator: "\n").filter { !$0.contains("import ") }.joined(separator: "\n") }
        #expect(declarations.count >= models.count)
        let source = """
        import Foundation

        \(declarations.joined(separator: "\n\n"))

        func check(_ condition: Bool, line: Int = #line) {
            guard condition else { fatalError("line \\(line)") }
        }

        \(script)
        """
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let main = directory.appendingPathComponent("main.swift")
        let program = directory.appendingPathComponent("program")
        try source.write(to: main, atomically: true, encoding: .utf8)
        try execute("swiftc", "-swift-version", "6", main.path, "-o", program.path)
        try execute(program.path)
    }

    private func execute(_ arguments: String...) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = arguments
        let output = Pipe()
        process.standardOutput = output
        process.standardError = output
        try process.run()
        let text = String(data: output.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        process.waitUntilExit()
        try #require(process.terminationStatus == 0, "\(text)")
    }
}
