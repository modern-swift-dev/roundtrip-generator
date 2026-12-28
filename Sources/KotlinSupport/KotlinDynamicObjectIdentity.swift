import GeneratorModels

/// What identifies a dynamic object. Only one whose payloads are all identifiable has an identity.
package enum KotlinDynamicObjectIdentity {
    /// The identifier of the payload, after the name of the variant.
    case payload
    /// The object's own `id` property, and what identifies a `Garbage` value, which does not have the property.
    case property(ApiModelProperty, garbageID: String?)

    package init?(
        objectTypes: [(objectTypeName: String, objectTypeRawName: String, objectType: ApiTypeSchema)],
        extraProperties: [ApiModelProperty],
        supportGarbage: Bool,
    ) {
        guard objectTypes.allSatisfy(\.objectType.isKotlinIdentifiable) else {
            return nil
        }
        guard let id = extraProperties.first(where: { $0.propertyName.kotlinPropertyName == "id" }) else {
            self = .payload
            return
        }
        if !id.required {
            self = .property(id, garbageID: "null")
        } else if case .string = id.dataType {
            self = .property(id, garbageID: "__garbage__".kotlinStringLiteral)
        } else if !supportGarbage {
            self = .property(id, garbageID: nil)
        } else {
            return nil
        }
    }
}

private extension ApiTypeSchema {
    var isKotlinIdentifiable: Bool {
        switch self {
            case let .object(_, properties, protocols, _, _, _):
                protocols.contains("Identifiable") && properties.contains { $0.propertyName.kotlinPropertyName == "id" }
            case let .reference(_, _, _, _, dataType):
                dataType?.isKotlinIdentifiable ?? false
            case .stringEnum,
                 .intEnum:
                true
            default:
                false
        }
    }
}
