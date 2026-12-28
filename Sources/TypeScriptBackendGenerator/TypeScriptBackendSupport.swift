import Foundation
import GeneratorBuilder
import GeneratorModels

/// Why ``TypeScriptBackendApiPackageGenerator`` can't generate a package.
///
/// Problems that apply to every target are reported as `ApiValidationError` instead.
public enum TypeScriptBackendGeneratorError: Error, LocalizedError, Equatable {
    /// The package name of a standalone project isn't a valid lowercase npm name.
    case invalidPackageName(String)
    /// The source directory isn't a plain relative path, or makes generated file paths collide.
    case invalidSourceDirectory(String)
    /// The API package can't be generated, for example because of duplicate names, parameters or response statuses, or a
    /// channel message that needs a schema binding. The reason says which.
    case invalidPackage(reason: String)
    /// An operation needs an authentication integration. The generator doesn't currently throw this.
    case unsupportedSecurity(operationName: String)
    /// An operation doesn't use a relative path. The generator doesn't currently throw this; it skips such operations.
    case unsupportedPath(operationName: String)
    /// An operation's request body isn't supported. The generator doesn't currently throw this.
    case unsupportedRequest(operationName: String)
    /// An operation's response body isn't supported. The generator doesn't currently throw this.
    case unsupportedResponse(operationName: String)
    /// A data type isn't supported. The generator doesn't currently throw this.
    case unsupportedDataType(String)
    /// An external type has no schema. The generator doesn't currently throw this; the generated code asks for a schema binding
    /// when it registers the routes.
    case unresolvedExternalType(String)
    /// Two different types have the same generated TypeScript name.
    case typeNameCollision(generatedName: String, firstType: String, secondType: String)

    /// A message describing the problem.
    public var errorDescription: String? {
        switch self {
            case let .invalidPackageName(value):
                "Invalid TypeScript backend package name: \(value)"
            case let .invalidSourceDirectory(value):
                "Invalid TypeScript backend source directory: \(value). Use a relative path, such as src/generated, that does not clash with the project's own files."
            case let .invalidPackage(reason):
                "Invalid TypeScript backend package: \(reason)"
            case let .unsupportedSecurity(operationName):
                "TypeScript backend operation \(operationName) requires authentication integration"
            case let .unsupportedPath(operationName):
                "TypeScript backend operation \(operationName) must use a relative path"
            case let .unsupportedRequest(operationName):
                "TypeScript backend operation \(operationName) must use a supported request body (none, JSON, raw binary, or file)"
            case let .unsupportedResponse(operationName):
                "TypeScript backend operation \(operationName) must use a supported response body (none, JSON, or raw binary)"
            case let .unsupportedDataType(description):
                "TypeScript backend does not support \(description) in this slice"
            case let .unresolvedExternalType(typeName):
                "Missing TypeScript backend schema for external type: \(typeName)"
            case let .typeNameCollision(generatedName, firstType, secondType):
                "TypeScript backend type name collision for \(generatedName): \(firstType) and \(secondType)"
        }
    }
}

extension String {
    /// The string as the name of a property. A name that the contract escaped, because it is a keyword in Swift, is kept.
    var backendPropertyName: String {
        unescapedSwiftKeyword ?? camelized
            .backendIdentifierWithValidLeadingCharacter
            .backendIdentifier
    }

    /// The string as the name of an extra property of a dynamic object, whose variants have members of their own.
    var backendExtraPropertyName: String {
        ["objectType", "payload"].contains(backendPropertyName) ? "\(backendPropertyName)_" : backendPropertyName
    }

    var backendTypeName: String {
        capitalCased
            .backendIdentifierWithValidLeadingCharacter
            .backendIdentifier
    }

    var backendStringLiteral: String {
        javaScriptStringLiteral
    }

    var isValidBackendPackageName: Bool {
        let pattern = #"^(@[a-z0-9][a-z0-9._~-]*/)?[a-z0-9][a-z0-9._~-]*$"#
        return range(of: pattern, options: .regularExpression) != nil
    }

    private var backendIdentifier: String {
        let keywords: Set = [
            "any", "as", "boolean", "break", "case", "class", "const", "continue", "default",
            "delete", "do", "else", "enum", "export", "extends", "false", "for", "from", "function",
            "if", "implements", "import", "in", "interface", "let", "new", "null", "number", "object",
            "of", "package", "private", "protected", "public", "return", "string", "super", "this",
            "true", "type", "undefined", "unknown", "var", "void", "while", "with"
        ]
        return keywords.contains(self) ? "\(self)_" : self
    }

    private var backendIdentifierWithValidLeadingCharacter: String {
        first?.isNumber == true ? "_\(self)" : self
    }
}

extension ApiTypeSchema {
    var isBackendPatchableValue: Bool {
        if case let .genericReference(typeName, types) = self {
            return typeName == "PatchableValue" && types.count == 1
        }
        return false
    }

    var backendPatchableValueType: ApiTypeSchema? {
        guard case let .genericReference(typeName, types) = self,
              typeName == "PatchableValue",
              types.count == 1 else {
            return nil
        }
        return types[0]
    }

    var containsBackendCustomizableType: Bool {
        switch self {
            case let .reference(_, strict, _, _, resolved):
                // A strict reference without its declaration is in a model that leads back to itself and has it elsewhere.
                resolved?.containsBackendCustomizableType ?? !strict
            case let .genericReference(typeName, types):
                typeName != "PatchableValue" || types.contains(where: \.containsBackendCustomizableType)
            case let .array(type),
                 let .keyedByString(type, _):
                type.containsBackendCustomizableType
            case let .object(_, properties, _, _, _, _):
                properties
                    .filter(\.publishedAsField)
                    .contains { $0.dataType.containsBackendCustomizableType }
            case let .dynamicObject(_, _, _, _, objectTypes, _, _, _, extraProperties):
                objectTypes.contains { $0.objectType.containsBackendCustomizableType }
                    || extraProperties
                    .filter(\.publishedAsField)
                    .contains { $0.dataType.containsBackendCustomizableType }
            default:
                false
        }
    }

    var backendDeclaredTypeID: UUID? {
        switch self {
            case let .object(_, _, _, _, _, uuid),
                 let .stringEnum(_, _, _, uuid, _),
                 let .intEnum(_, _, _, uuid),
                 let .dynamicObject(_, _, _, _, _, _, _, uuid, _),
                 let .reference(_, _, _, uuid, _):
                uuid
            default:
                nil
        }
    }

    var backendDeclaredTypeName: String? {
        switch self {
            case let .object(typeName, _, _, _, _, _),
                 let .stringEnum(typeName, _, _, _, _),
                 let .intEnum(typeName, _, _, _),
                 let .dynamicObject(typeName, _, _, _, _, _, _, _, _),
                 let .reference(typeName, _, _, _, _):
                typeName
            default:
                nil
        }
    }

    func appendBackendDeclaredTypes(to result: inout [ApiTypeSchema], seen: inout Set<UUID>) {
        if case let .reference(_, _, _, _, dataType) = self {
            dataType?.appendBackendDeclaredTypes(to: &result, seen: &seen)
            return
        }
        if let id = backendDeclaredTypeID, seen.insert(id).inserted {
            result.append(self)
        }
        switch self {
            case let .object(_, properties, _, _, _, _):
                for property in properties where property.publishedAsField {
                    property.dataType.appendBackendDeclaredTypes(to: &result, seen: &seen)
                }
            case let .dynamicObject(_, _, _, _, objectTypes, _, _, _, extraProperties):
                for objectType in objectTypes {
                    objectType.objectType.appendBackendDeclaredTypes(to: &result, seen: &seen)
                }
                for property in extraProperties where property.publishedAsField {
                    property.dataType.appendBackendDeclaredTypes(to: &result, seen: &seen)
                }
            case let .array(type),
                 let .keyedByString(type, _):
                type.appendBackendDeclaredTypes(to: &result, seen: &seen)
            case let .genericReference(_, types):
                for type in types {
                    type.appendBackendDeclaredTypes(to: &result, seen: &seen)
                }
            default:
                break
        }
    }

    /// The name of the first type in this one that the generated code cannot validate, because only the application knows it.
    var backendExternalTypeName: String? {
        switch self {
            case let .reference(typeName, _, _, _, dataType):
                dataType == nil ? typeName : dataType?.backendExternalTypeName
            case let .genericReference(typeName, types):
                ["PatchableValue", "PagedResults"].contains(typeName)
                    ? types.lazy.compactMap(\.backendExternalTypeName).first
                    : typeName
            case let .array(type),
                 let .keyedByString(type, _):
                type.backendExternalTypeName
            case let .object(_, properties, _, _, _, _):
                properties
                    .lazy
                    .filter(\.publishedAsField)
                    .compactMap(\.dataType.backendExternalTypeName)
                    .first
            case let .dynamicObject(_, _, _, _, objectTypes, _, _, _, extraProperties):
                objectTypes.lazy.compactMap(\.objectType.backendExternalTypeName).first
                    ?? extraProperties
                    .lazy
                    .filter(\.publishedAsField)
                    .compactMap(\.dataType.backendExternalTypeName)
                    .first
            default:
                nil
        }
    }
}

extension ApiOperation {
    var backendDataTypes: [ApiTypeSchema] {
        [request.dataType]
            .compactMap(\.self)
            + response.dataTypes
            + successResponses.flatMap(\.response.dataTypes)
            + publicErrors.flatMap(\.response.dataTypes)
            + backendParameters.compactMap(\.dataType.backendDataType)
    }

    /// The handler input parameters: the declared and security parameters, plus `lastEventId`
    /// (read from `Last-Event-ID`) for a resumable event stream.
    var backendParameters: [ApiParameter] {
        guard response.eventStream?.resumable == true else {
            return expandedParameters
        }
        return expandedParameters + [.header("Last-Event-ID", .string(), propertyName: "lastEventId").optional]
    }
}

extension ApiParameter.DataType {
    var backendDataType: ApiTypeSchema? {
        switch self {
            case let .stringEnumValue(type, _),
                 let .stringEnumArray(type, _),
                 let .intEnumValue(type, _),
                 let .intEnumArray(type, _):
                type
            default:
                nil
        }
    }

    var arrayItemDataType: ApiParameter.DataType {
        switch self {
            case .boolArray: .bool()
            case .stringArray: .string()
            case .intArray: .int()
            case .int16Array: .int16()
            case .int32Array: .int32()
            case .int64Array: .int64()
            case .uintArray: .uint()
            case .uint16Array: .uint16()
            case .uint32Array: .uint32()
            case .uint64Array: .uint64()
            default: self
        }
    }

}
