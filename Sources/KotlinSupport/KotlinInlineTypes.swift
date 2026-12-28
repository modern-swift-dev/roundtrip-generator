import Foundation
import GeneratorModels

package extension ApiTypeSchema {
    /// The inline types of this model, which are nested in its class. Each is there once, however many properties use it.
    ///
    /// - Parameter isDeclaredElsewhere: Whether the type with this id and name has a file of its own, or the app supplies it.
    func kotlinNestedTypes(isDeclaredElsewhere: (_ id: UUID, _ typeName: String) -> Bool) -> [ApiTypeSchema] {
        var seenTypeIDs: Set<UUID> = []
        return nestedDeclarations.filter { type in
            guard let id = type.uuid, let typeName = type.typeName, !isDeclaredElsewhere(id, typeName) else {
                return false
            }
            return seenTypeIDs.insert(id).inserted
        }
    }
}
