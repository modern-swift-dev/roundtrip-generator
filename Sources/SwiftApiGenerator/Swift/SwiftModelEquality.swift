import Foundation
import GeneratorModels

/// How a generated model is compared and hashed.
///
/// Flagged properties are the only ones that count. Without any, every property of a struct counts, and
/// a class is compared by identity.
package enum SwiftModelEquality {
    /// The model is not `Equatable`.
    case none
    /// Swift writes the members of the struct, which use every property.
    case synthesized
    /// The class is equal to itself only.
    case identity
    /// The generator writes the members, which use the named properties.
    case properties(equality: [String], hash: [String])

    package init(equatable: [String], hashable: [String], protocols: [String], isValueType: Bool) {
        if !equatable.isEmpty {
            // A flagged property without a flag for hashing still tells different values apart.
            self = .properties(equality: equatable, hash: hashable.isEmpty ? equatable : hashable)
        } else if !protocols.contains("Equatable"), !protocols.contains("Hashable") {
            self = .none
        } else {
            self = isValueType ? .synthesized : .identity
        }
    }

    /// The expression that compares `lhs` with `rhs`, unless Swift writes it.
    package var comparison: String? {
        switch self {
            case .none,
                 .synthesized:
                nil
            case .identity:
                "lhs === rhs"
            case let .properties(equality, _):
                equality.map { "lhs.\($0) == rhs.\($0)" }.joined(separator: " &&\n")
        }
    }

    /// The statements that add the model to `hasher`, unless Swift writes them.
    package var hashing: String? {
        switch self {
            case .none,
                 .synthesized:
                nil
            case .identity:
                "hasher.combine(ObjectIdentifier(self))"
            case let .properties(_, hash):
                hash.map { "hasher.combine(self.\($0))" }.joined(separator: "\n")
        }
    }
}

/// A protocol of the standard library that a generated type can compare its values with.
package enum SwiftEqualityProtocol: String {
    case equatable = "Equatable"
    case hashable = "Hashable"
}

package extension ApiTypeSchema {
    /// Whether the Swift type of the schema conforms to `equality`.
    ///
    /// - parameter externalTypes: The answer for types that the generator does not declare.
    func conforms(to equality: SwiftEqualityProtocol, externalTypes: Bool) -> Bool {
        var seen = Set<UUID>()
        return conforms(to: equality, externalTypes: externalTypes, declarations: reachableDeclarations, seen: &seen)
    }

    private func conforms(to equality: SwiftEqualityProtocol, externalTypes: Bool, declarations: [UUID: ApiTypeSchema], seen: inout Set<UUID>) -> Bool {
        switch self {
            case let .keyedByString(type, _),
                 let .array(type):
                return type.conforms(to: equality, externalTypes: externalTypes, declarations: declarations, seen: &seen)
            case let .object(_, properties, protocols, _, _, _):
                let published = properties.filter(\.publishedAsField)
                return switch equality {
                    case .equatable:
                        protocols.contains("Equatable") || protocols.contains("Hashable")
                            || published.contains { $0.equatable || $0.hashable }
                    case .hashable:
                        protocols.contains("Hashable") || published.contains(where: \.hashable)
                }
            case let .dynamicObject(_, _, _, _, objectTypes, _, _, uuid, extraProperties):
                guard seen.insert(uuid).inserted else {
                    return true
                }
                return (objectTypes.map(\.objectType) + extraProperties.map(\.dataType))
                    .allSatisfy { $0.conforms(to: equality, externalTypes: externalTypes, declarations: declarations, seen: &seen) }
            case let .reference(_, _, _, id, dataType):
                return (dataType ?? declarations[id])?.conforms(to: equality, externalTypes: externalTypes, declarations: declarations, seen: &seen) ?? externalTypes
            case let .genericReference(typeName, types):
                guard typeName == "PatchableValue" else {
                    return externalTypes
                }
                return types.allSatisfy { $0.conforms(to: equality, externalTypes: externalTypes, declarations: declarations, seen: &seen) }
            default:
                return true
        }
    }
}
