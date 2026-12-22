import Foundation

/// A module to import in generated source files, optionally with an attribute.
public struct ApiImport: ExpressibleByStringLiteral, Sendable, Hashable {
    /// The attribute written before `import`, without the `@`. `preconcurrency` gives `@preconcurrency import`.
    /// `nil` gives a plain import.
    public let annotation: String?
    /// The name of the imported module.
    public let name: String

    /// Creates a plain import from a module name, so `["Foundation"]` works where imports are expected.
    public init(stringLiteral value: String) {
        annotation = nil
        name = value
    }

    /// Creates an import.
    ///
    /// - Parameters:
    ///   - name: The name of the imported module.
    ///   - annotation: The attribute written before `import`, without the `@`.
    public init(
        name: String,
        annotation: String? = nil,
    ) {
        self.annotation = annotation
        self.name = name
    }

    /// Hashes the annotation and the name.
    public func hash(into hasher: inout Hasher) {
        if let annotation {
            hasher.combine(annotation)
        }
        hasher.combine(name)
    }
}

extension ApiImport: Comparable {
    /// Orders imports by module name only.
    public static func < (lhs: ApiImport, rhs: ApiImport) -> Bool {
        lhs.name < rhs.name
    }
}
