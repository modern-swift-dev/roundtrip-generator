import Foundation
import GeneratorModels

package extension [ApiModelProperty] {
    /// The inline types of an object with these properties, which are nested in it. Each is there once, however many properties
    /// use it.
    ///
    /// - Parameter isDeclaredElsewhere: Whether the type with this id and name has a file of its own, or the app supplies it.
    func kotlinInlineTypes(isDeclaredElsewhere: (_ id: UUID, _ typeName: String) -> Bool) -> [ApiTypeSchema] {
        var seenTypeIDs: Set<UUID> = []
        return flatMap(\.dataType.kotlinInlineTypes).filter { type in
            guard let id = type.declaredKotlinTypeID, let typeName = type.typeName, !isDeclaredElsewhere(id, typeName) else {
                return false
            }
            return seenTypeIDs.insert(id).inserted
        }
    }
}

private extension ApiTypeSchema {
    var kotlinInlineTypes: [ApiTypeSchema] {
        switch self {
            case .object,
                 .stringEnum,
                 .intEnum,
                 .dynamicObject:
                [self]
            case let .array(type),
                 let .keyedByString(type, _):
                type.kotlinInlineTypes
            default:
                []
        }
    }
}
