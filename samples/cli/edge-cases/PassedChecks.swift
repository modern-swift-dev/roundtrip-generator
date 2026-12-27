import Foundation

/// Remembers which checks passed, so that a check with the same generated files is not compiled again.
struct PassedChecks {
    enum Memory {
        /// The same build of the harness, and so of the generators and contracts, passed the check.
        case sameGenerator
        /// Another build of the harness passed the check. It passes again if the generated files are the same.
        case otherGenerator
        case none
    }

    /// Holds a file per passed check, with the version of the harness it passed with.
    private let directory: URL
    private let version: String

    /// - Parameter inputs: The files besides the generated ones that decide whether a check passes. All checks are forgotten
    ///   when one of them changes.
    init(output: URL, inputs: [URL]) throws {
        directory = output.appendingPathComponent(".passed")
        let executable = try FileManager.default.attributesOfItem(atPath: Bundle.main.executablePath ?? CommandLine.arguments[0])
        version = "\((executable[.modificationDate] as? Date ?? .now).timeIntervalSince1970)"
        let contents = try inputs.map { try String(contentsOf: $0, encoding: .utf8) }.joined()
        let known = directory.appendingPathComponent("inputs")
        if (try? String(contentsOf: known, encoding: .utf8)) != contents {
            try? FileManager.default.removeItem(at: directory)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try contents.write(to: known, atomically: true, encoding: .utf8)
        }
    }

    /// Forgets the check until it passes again, and returns what was known.
    func forget(_ check: Check) -> Memory {
        let file = directory.appendingPathComponent(check.moduleName)
        guard let known = try? String(contentsOf: file, encoding: .utf8) else {
            return .none
        }
        try? FileManager.default.removeItem(at: file)
        return known == version ? .sameGenerator : .otherGenerator
    }

    func remember(_ check: Check) throws {
        try version.write(to: directory.appendingPathComponent(check.moduleName), atomically: true, encoding: .utf8)
    }
}
