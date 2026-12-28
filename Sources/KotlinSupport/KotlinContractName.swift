import Foundation

/// A type name from the contract in generated Kotlin code. It stays marked until every file is generated, when
/// ``KotlinNameResolver`` knows which names each file uses and writes it so that no other name can hide it.
package enum KotlinContractName {
    /// The name of a type where it is declared, or where it is used inside the type it is nested in.
    package static func declaration(_ name: String) -> String {
        mark(kind: "d", name)
    }

    /// The name of a constant, such as an enum's. It never hides a type.
    package static func constant(_ name: String) -> String {
        mark(kind: "c", name)
    }

    /// The use of the type with this id, which has a file of its own or is nested in the type that uses it.
    package static func reference(_ name: String, id: UUID) -> String {
        mark(kind: "r\(id.uuidString)", name)
    }

    /// The use of the type with this id, which may be nested in another type than the one that uses it.
    package static func outerReference(_ name: String, id: UUID) -> String {
        mark(kind: "o\(id.uuidString)", name)
    }

    /// The use of a type that the contract only names.
    package static func reference(_ name: String, apiTypeName: String) -> String {
        mark(kind: "n\(apiTypeName)", name)
    }

    private static func mark(kind: String, _ name: String) -> String {
        "\(start)\(kind)\(separator)\(name)\(end)"
    }

    // Private-use characters, which no contract name can hold.
    static let start = "\u{E000}"
    static let separator = "\u{E001}"
    static let end = "\u{E002}"
}

package extension String {
    /// The code as written when no name in it is hidden, to measure how long a line gets.
    var withoutKotlinNameMarks: String {
        guard contains(KotlinContractName.start) else {
            return self
        }
        return components(separatedBy: KotlinContractName.start).enumerated().map { index, part in
            guard index > 0, let separator = part.range(of: KotlinContractName.separator) else {
                return part
            }
            return part[separator.upperBound...].replacingOccurrences(of: KotlinContractName.end, with: "")
        }
        .joined()
    }
}
