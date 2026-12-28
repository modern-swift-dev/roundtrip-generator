import Foundation

/// A type declared inline in a model, and the names that lead to it from the model: `["Project", "Status"]`.
package struct ApiInlineType {
    package let uuid: UUID
    package let path: [String]
}

package extension ApiTypeSchema {
    /// The types written out where this type is used: the type itself, or those in its array elements, map values and
    /// generic arguments. Empty for references, whose type is declared elsewhere.
    var inlineDeclarations: [ApiTypeSchema] {
        switch self {
            case .object,
                 .stringEnum,
                 .intEnum,
                 .dynamicObject:
                [self]
            case let .array(type),
                 let .keyedByString(type, _):
                type.inlineDeclarations
            case let .genericReference(_, types):
                types.flatMap(\.inlineDeclarations)
            default:
                []
        }
    }

    /// The types declared directly inside this model, by its published properties or by its payloads.
    var nestedDeclarations: [ApiTypeSchema] {
        switch self {
            case let .object(_, properties, _, _, _, _):
                properties.filter(\.publishedAsField).flatMap(\.dataType.inlineDeclarations)
            case let .dynamicObject(_, _, _, _, objectTypes, _, _, _, extraProperties):
                (objectTypes.map(\.objectType) + extraProperties.map(\.dataType)).flatMap(\.inlineDeclarations)
            default:
                []
        }
    }

    /// Every type declared inside this model, at any depth.
    var inlineTypes: [ApiInlineType] {
        inlineTypes(path: [])
    }

    private func inlineTypes(path: [String]) -> [ApiInlineType] {
        guard let typeName else {
            return []
        }
        let path = path + [typeName]
        return nestedDeclarations.flatMap { type -> [ApiInlineType] in
            guard let uuid = type.uuid, let name = type.typeName else {
                return []
            }
            return [ApiInlineType(uuid: uuid, path: path + [name])] + type.inlineTypes(path: path)
        }
    }
}
