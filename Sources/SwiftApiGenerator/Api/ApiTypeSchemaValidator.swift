import Foundation
import GeneratorBuilder
import GeneratorModels

struct ApiTypeSchemaValidator {
    let dataType: ApiTypeSchema

    /// Validates the names of the Swift types and cases generated for the data type and its sub-types.
    /// `ApiPackage.validateContract()` already checked the declaration itself.
    func validate() throws {
        var seen = Set<UUID>()
        try validate(seen: &seen)
    }

    // swiftlint:disable:next cyclomatic_complexity
    private func validate(seen: inout Set<UUID>) throws {
        if case let .reference(_, _, _, _, dataType) = dataType {
            if let dataType {
                try Self(dataType: dataType).validate(seen: &seen)
            }
            return
        }

        if let uuid = dataType.uuid ?? dataType.referenceUUID {
            guard seen.insert(uuid).inserted else {
                return
            }
        }

        switch dataType {
            case let .object(typeName, properties, _, _, _, _):
                let customTypes = properties.map(\.dataType).filter(Self.declaresSwiftType)
                if customTypes.hasDuplicates {
                    throw ApiValidationError.failed("Object Type named \(typeName) has type duplication: \(customTypes.map { ApiTypeSchemaGenerator(dataType: $0).swiftTypeDeclaration })")
                }

                if customTypes.hasDuplicateDeclarations {
                    throw ApiValidationError.failed("Object Type named \(typeName) has type duplication: \(customTypes.map { ApiTypeSchemaGenerator(dataType: $0).swiftTypeDeclaration })")
                }

                for property in properties {
                    try Self(dataType: property.dataType).validate(seen: &seen)
                }
            case let .keyedByString(type, _),
                 let .array(type):
                try Self(dataType: type).validate(seen: &seen)
            case let .genericReference(_, types):
                for type in types {
                    try Self(dataType: type).validate(seen: &seen)
                }
            case let .stringEnum(typeName, values, _, _, supportGarbage):
                if Set(values.map(\.name.swiftEnumValueDeclaration)).count != values.count {
                    throw ApiValidationError.failed("Enum Type named \(typeName) has value duplication")
                }

                if supportGarbage, values.map(\.name.swiftEnumValueDeclaration).contains("garbage") {
                    throw ApiValidationError.failed(
                        "Enum Type named \(typeName) declares the reserved garbage case; pass supportGarbage: false to declare it",
                    )
                }
            case let .intEnum(typeName, values, _, _):
                if Set(values.map { SwiftIntEnum.intEnumCaseName($0) }).count != values.count {
                    throw ApiValidationError.failed("Enum Type named \(typeName) has value duplication")
                }
            case let .dynamicObject(typeName, objectTypePropertyName, objectDataPropertyName, alternateObjectDataPropertyName, objectTypes, supportGarbage, _, _, extraProperties):
                let objectTypeNames = objectTypes.map(\.objectTypeName.swiftEnumValueDeclaration)
                if Set(objectTypeNames).count != objectTypeNames.count {
                    throw ApiValidationError.failed("Dynamic Object Type named \(typeName) has object type duplication")
                }

                if supportGarbage, objectTypeNames.contains("garbage") {
                    throw ApiValidationError.failed(
                        "Dynamic Object Type named \(typeName) declares the reserved garbage variant; pass supportGarbage: false to declare it",
                    )
                }

                let customTypes = objectTypes.map(\.objectType).filter(Self.declaresSwiftType)
                if customTypes.hasDuplicates {
                    throw ApiValidationError.failed("Dynamic Object Type named \(typeName) has type duplication: \(customTypes.map { ApiTypeSchemaGenerator(dataType: $0).swiftTypeDeclaration })")
                }

                if customTypes.hasDuplicateDeclarations {
                    throw ApiValidationError.failed("Dynamic Object Type named \(typeName) has type duplication: \(customTypes.map { ApiTypeSchemaGenerator(dataType: $0).swiftTypeDeclaration })")
                }

                let extraPropertyNames = extraProperties.map(\.propertyName)
                let reservedRawNames = objectDataPropertyName == "__self__"
                    ? [objectTypePropertyName]
                    : [objectTypePropertyName, objectDataPropertyName, alternateObjectDataPropertyName]
                let reservedPropertyNames = reservedRawNames.map(\.swiftPropertyName)
                if extraPropertyNames.contains(where: { reservedPropertyNames.contains($0) }) {
                    throw ApiValidationError.failed("Dynamic Object Type named \(typeName) has extra property duplication: \(extraPropertyNames)")
                }

                for objectType in objectTypes {
                    try Self(dataType: objectType.objectType).validate(seen: &seen)
                }

                for property in extraProperties {
                    try Self(dataType: property.dataType).validate(seen: &seen)
                }
            default:
                break
        }
    }

    private static func declaresSwiftType(_ dataType: ApiTypeSchema) -> Bool {
        switch dataType {
            case .object,
                 .stringEnum,
                 .intEnum,
                 .dynamicObject:
                true
            case let .keyedByString(type, _),
                 let .array(type):
                declaresSwiftType(type)
            default:
                false
        }
    }
}
