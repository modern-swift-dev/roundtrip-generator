import Foundation
import GeneratorModels

// MARK: - CodeGen

extension ApiModelProperty {
    var swiftProperty: SwiftProperty {
        SwiftProperty(
            visibility: .public,
            mutable: true,
            name: propertyName,
            dataType: ApiTypeSchemaGenerator(dataType: dataType).swiftTypeReference,
            nullable: !required,
            defaultValue: getDefaultValue(),
            rawName: rawName,
            equatable: equatable,
            hashable: hashable,
        )
    }

    /// The swift code for inclusing in an initializer signature
    func getDefaultValue() -> String? {
        if presence == .optionalNonNullable, !dataType.isSwiftPatchableValue {
            return "nil"
        }
        return ApiTypeSchemaGenerator(dataType: dataType).getDefaultValue(required: required)
    }
}

package extension [ApiModelProperty] {
    /// The property that answers `id` in a model that is `Identifiable` by a property with another name.
    func swiftIdentifier(protocols: [String]) -> ApiModelProperty? {
        guard protocols.contains("Identifiable"), !contains(where: { $0.propertyName == "id" }) else {
            return nil
        }
        return first(where: \.isIdentifier)
    }
}

extension [ApiModelProperty] {
    var swiftCodingKeys: SwiftCodingKeys {
        .init(values: map { SwiftCodingKey(name: $0.propertyName, rawName: $0.rawName) })
    }

    var swiftInit: SwiftInit {
        .init(visibility: .public, properties: map(\.swiftProperty))
    }
}
