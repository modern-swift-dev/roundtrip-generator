import Foundation
import GeneratorBuilder
import Testing

struct GeneratedFilesTests {
    /// Runs `body` with an empty output directory next to an empty directory outside it.
    private func withDirectories(_ body: (_ output: URL, _ outside: URL) throws -> Void) throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let output = root.appendingPathComponent("output", isDirectory: true)
        let outside = root.appendingPathComponent("outside", isDirectory: true)
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: outside, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        try body(output, outside)
    }

    private func write(_ contents: String = "// Generated code. Do not edit.\n", to path: String, in output: URL, replacing: Bool = true) throws {
        try GeneratedFiles.write(contents, to: path, in: output, generator: .springBoot, replacesGeneratedFiles: replacing)
    }

    @Test(arguments: ["", "/absolute", "../sibling", "a/../../b"])
    func `paths out of the output directory are refused`(path: String) throws {
        try withDirectories { output, _ in
            #expect(throws: GeneratedFiles.Failure.invalidRelativePath) { try write(to: path, in: output) }
        }
    }

    @Test(arguments: ["linked/file.txt", "linked/new/directory/file.txt"])
    func `a linked directory does not lead out of the output directory`(path: String) throws {
        try withDirectories { output, outside in
            try FileManager.default.createSymbolicLink(at: output.appendingPathComponent("linked"), withDestinationURL: outside)

            #expect(throws: GeneratedFiles.Failure.invalidRelativePath) { try write(to: path, in: output) }
            #expect(try FileManager.default.contentsOfDirectory(atPath: outside.path).isEmpty)
        }
    }

    @Test(arguments: [
        "// Generated code. Do not edit.\n",
        "root = true\n# Generated code. Do not edit.\n",
        "<!-- Generated code. Do not edit. -->\n",
        "{\n  \"x-generated\": \"Generated code. Do not edit.\",\n}\n"
    ])
    func `only generated files are replaced`(generated: String) throws {
        try withDirectories { output, _ in
            try write(generated, to: "generated", in: output)
            try write("new", to: "generated", in: output)
            #expect(try String(contentsOf: output.appendingPathComponent("generated"), encoding: .utf8) == "new")

            #expect(throws: GeneratedFiles.Failure.refusingToOverwriteUserFile) { try write(to: "generated", in: output) }
        }
    }

    @Test func `generated files are kept when replacing is not allowed`() throws {
        try withDirectories { output, _ in
            try write(to: "file", in: output, replacing: false)
            #expect(throws: GeneratedFiles.Failure.refusingToOverwriteUserFile) { try write(to: "file", in: output, replacing: false) }
        }
    }

    @Test func `only stale generated files the caller owns are removed`() throws {
        try withDirectories { output, _ in
            for path in ["src/kept.kt", "src/stale.kt", "src/sub/stale.kt", "src/other.txt", "elsewhere/stale.kt"] {
                try write(to: path, in: output)
            }
            try write("class User\n", to: "src/user.kt", in: output)

            func remaining() throws -> [String] {
                try FileManager.default.subpathsOfDirectory(atPath: output.path).filter { $0.contains(".") }.sorted()
            }
            try GeneratedFiles.removeStale(in: "src", of: output, generator: .springBoot, includingSubdirectories: false, keeping: ["src/kept.kt"]) { path, _ in path.hasSuffix(".kt") }
            #expect(try remaining() == ["elsewhere/stale.kt", "src/kept.kt", "src/other.txt", "src/sub/stale.kt", "src/user.kt"])

            try GeneratedFiles.removeStale(in: "src", of: output, generator: .springBoot, keeping: ["src/kept.kt"]) { path, _ in path.hasSuffix(".kt") }
            #expect(try remaining() == ["elsewhere/stale.kt", "src/kept.kt", "src/other.txt", "src/user.kt"])
        }
    }

    @Test(arguments: [
        ("// Generated code. Do not edit.\nclass A", "// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.\nclass A\n"),
        ("root = true\n# Generated code. Do not edit.\n", "root = true\n# Generated code. Do not edit. Generator: KotlinSpringBootGenerator.\n"),
        ("<!-- Generated code. Do not edit. -->\n", "<!-- Generated code. Do not edit. Generator: KotlinSpringBootGenerator. -->\n"),
        ("{\n  \"x-generated\": \"Generated code. Do not edit.\"\n}\n", "{\n  \"x-generated\": \"Generated code. Do not edit. Generator: KotlinSpringBootGenerator.\"\n}\n")
    ])
    func `the marker names the generator in every format`(contents: String, expected: String) {
        let marked = GeneratedFiles.contents(contents, of: .springBoot)
        #expect(marked == expected)
        #expect(GeneratedFiles.contents(marked, of: .springBoot) == expected)
        #expect(GeneratedFiles.owner(of: marked) == .known(.springBoot))
        #expect(GeneratedFiles.owner(of: contents) == nil)
    }

    @Test func `files of a generator that only a newer version has are not replaced or removed`() throws {
        let contents = "// Generated code. Do not edit. Generator: RustApiGenerator.\n"
        #expect(GeneratedFiles.owner(of: contents) == .unknown("RustApiGenerator"))
        try withDirectories { output, _ in
            try write(contents, to: "src/other.kt", in: output)
            #expect(throws: GeneratedFileOwnershipError(relativePath: "src/other.kt", generator: "RustApiGenerator")) {
                try GeneratedFiles.write(contents, to: "src/other.kt", in: output, generator: .springBoot, replacesGeneratedFiles: true)
            }
            try GeneratedFiles.removeStale(in: "src", of: output, generator: .springBoot, keeping: [])
            #expect(FileManager.default.fileExists(atPath: output.appendingPathComponent("src/other.kt").path))
        }
    }

    @Test func `stale files of another generator are kept`() throws {
        try withDirectories { output, _ in
            try GeneratedFiles.write(
                GeneratedFiles.contents("// Generated code. Do not edit.\n", of: .android),
                to: "src/other.kt",
                in: output,
                generator: .android,
                replacesGeneratedFiles: true,
            )
            try GeneratedFiles.removeStale(in: "src", of: output, generator: .springBoot, keeping: [])
            #expect(FileManager.default.fileExists(atPath: output.appendingPathComponent("src/other.kt").path))
        }
    }

    @Test func `contents end with one newline and lines without spaces`() {
        #expect(GeneratedFiles.normalized("\na  \n\n\tb\t\n\n") == "a\n\n\tb\n")
    }
}
