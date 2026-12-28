import Foundation
import GeneratorBuilder
import GeneratorModels
import SwiftSyntax
import SwiftSyntaxBuilder

struct ApiTypeSchemasGenerator {
    let dataTypes: [ApiTypeSchema]

    func write(
        to directory: SwiftOutputDirectory,
        extensionName: String,
        fileNamePrefix: String,
        imports: [ApiImport],
    ) throws {
        for dataType in dataTypes {
            try ApiTypeSchemaGenerator(dataType: dataType)
                .write(
                    to: directory,
                    extensionName: extensionName,
                    fileNamePrefix: fileNamePrefix,
                    imports: dataType.allImports + imports,
                )
        }
    }
}

// swiftlint:disable cyclomatic_complexity
// swiftlint:disable function_body_length
struct ApiTypeSchemaGenerator {
    let dataType: ApiTypeSchema

    /// Adds generated code to the specified directory.
    ///
    /// - parameter directory: The directory to add the file to
    /// - parameter extensionName: The name of the extension for the code
    /// - parameter fileNamePrefix: The filename prefix for the file
    /// - parameter imports: The list of imports to add to the generated code
    func write(
        to directory: SwiftOutputDirectory,
        extensionName: String,
        fileNamePrefix: String,
        imports: [ApiImport],
    ) throws {
        let imports = dataType.allImports + imports
        var outputTypeName = ""
        switch dataType {
            case let .object(typeName, _, _, _, _, _):
                outputTypeName = typeName
            case let .stringEnum(typeName, _, _, _, _):
                outputTypeName = typeName
            case let .intEnum(typeName, _, _, _):
                outputTypeName = typeName
            case let .dynamicObject(typeName, _, _, _, _, _, _, _, _):
                outputTypeName = typeName
            default:
                break
        }

        if outputTypeName.isEmpty {
            return
        }

        let safeFileName = try "\(fileNamePrefix)\(outputTypeName).generated.swift".safeFilePathComponent()
        guard let code = getSwiftDeclaration(parentClassName: extensionName, outputWithExtension: !extensionName.isEmpty) else {
            return
        }

        let source = SourceFileSyntax {
            for value in imports.swiftUniqueImports {
                SwiftImport(name: value.name, annotation: value.annotation).declaration
            }
            code
        }

        directory.add(SwiftSyntaxNode(source), named: safeFileName)
    }

    /// Method that generats the swift `class` or `struct` representation
    /// of the current data-type
    ///
    /// - parameter parentClassName: The parent class name if any.
    /// - parameter outputWithExtension: Output as an extension to the parent
    /// - returns The `NodeConvertible` representation
    func getSwiftClass(parentClassName: String?, outputWithExtension: Bool) -> any NodeConvertible? {
        getSwiftDeclaration(parentClassName: parentClassName, outputWithExtension: outputWithExtension)
            .map { SwiftSyntaxNode($0) }
    }

    func getSwiftDeclaration(parentClassName: String?, outputWithExtension: Bool) -> DeclSyntax? {
        switch dataType {
            case .uuid: return nil
            case .string: return nil
            case .int: return nil
            case .int64: return nil
            case .int32: return nil
            case .int16: return nil
            case .int8: return nil
            case .uint: return nil
            case .uint64: return nil
            case .uint32: return nil
            case .uint16: return nil
            case .uint8: return nil
            case .double: return nil
            case .date: return nil
            case .time: return nil
            case .timelessDate: return nil
            case .url: return nil
            case .bool: return nil
            case .binary: return nil
            case let .keyedByString(type, _):
                return Self(dataType: type).getSwiftDeclaration(parentClassName: parentClassName, outputWithExtension: outputWithExtension)
            case let .stringEnum(typeName, values, _, _, supportGarbage):
                let enumValues = values.map { (name: $0.name.swiftEnumValueDeclaration, raw: "\($0.rawName)") }
                return SwiftStringEnum(
                    extensionName: outputWithExtension ? parentClassName : nil,
                    visibility: .public,
                    name: SwiftTypeMark.mark(typeName.swiftTypeName, uuid: dataType.uuid),
                    values: enumValues,
                    supportGarbage: supportGarbage,
                ).declaration
            case let .intEnum(typeName, values, _, _):
                let enumValues = values.map { value -> (name: String, raw: String) in
                    let valueName = if let name = value.name, !name.isEmpty {
                        name.swiftEnumValueDeclaration
                    } else {
                        value.rawValue.swiftEnumValueDeclaration
                    }
                    let rawValue = "\(value.rawValue)"
                    return (name: valueName, raw: rawValue)
                }
                return SwiftIntEnum(
                    extensionName: outputWithExtension ? parentClassName : nil,
                    visibility: .public,
                    name: SwiftTypeMark.mark(typeName.swiftTypeName, uuid: dataType.uuid),
                    values: enumValues,
                ).declaration
            case let .array(type):
                return Self(dataType: type).getSwiftDeclaration(parentClassName: parentClassName, outputWithExtension: outputWithExtension)
            case let .object(typeName, properties, protocols, _, isValueType, _):
                let publishedProperties = properties.filter(\.publishedAsField)
                let swiftProperties: [SwiftProperty] = publishedProperties.map(\.swiftProperty)
                let swiftTypeName = SwiftTypeMark.mark(typeName.swiftTypeName, uuid: dataType.uuid)

                let innerTypes = dataType.nestedDeclarations.compactMap {
                    Self(dataType: $0).getSwiftDeclaration(parentClassName: swiftTypeName, outputWithExtension: false)
                }

                return SwiftClass(
                    extensionName: outputWithExtension ? parentClassName : nil,
                    name: swiftTypeName,
                    classAnnotations: [],
                    protocols: protocols,
                    properties: swiftProperties,
                    innerTypes: innerTypes,
                    isValueType: isValueType,
                    includeSendable: dataType.isSwiftSendable,
                    identifier: publishedProperties.swiftIdentifier(protocols: protocols)?.swiftProperty,
                ).declaration
            case let .dynamicObject(typeName, objectTypePropertyName, objectDataPropertyName, alternateObjectDataPropertyName, objectTypes, garbage, _, _, extraProperties):
                let swiftTypeName = SwiftTypeMark.mark(typeName.swiftTypeName, uuid: dataType.uuid)
                var stringEnumValues = objectTypes.map { (name: "\($0.objectTypeName.swiftEnumValueDeclaration)", raw: "\($0.objectTypeRawName)") }
                if garbage {
                    stringEnumValues.insert((name: "garbage", raw: "__garbage__"), at: 0)
                }

                let stringEnum = SwiftStringEnum(name: "ObjectType", values: stringEnumValues, supportGarbage: false)

                let subTypes = dataType.nestedDeclarations.compactMap { Self(dataType: $0).getSwiftDeclaration(parentClassName: parentClassName, outputWithExtension: false) }

                let allIdentifiable = objectTypes.map(\.objectType).allSatisfy(Self.supportsDynamicObjectIdentifiable)

                let visibilityPrefix = outputWithExtension ? "" : "public "
                var conformances = ["Codable"]
                if dataType.isSwiftSendable {
                    conformances.append("Sendable")
                }
                if allIdentifiable {
                    conformances.append("Identifiable")
                }
                conformances += [SwiftEqualityProtocol.equatable, .hashable]
                    .filter { dataType.conforms(to: $0, externalTypes: false) }
                    .map(\.rawValue)
                let enumDeclaration = SwiftGeneratedSyntax.parse("data type \(swiftTypeName)") {
                    try EnumDeclSyntax("\(raw: visibilityPrefix)enum \(raw: swiftTypeName): \(raw: conformances.joined(separator: ", "))") {
                        if garbage {
                            Self.dynamicObjectGarbageCaseDeclaration(typeName: swiftTypeName)
                        }

                        for objectType in objectTypes {
                            Self.dynamicObjectCaseDeclaration(
                                typeName: swiftTypeName,
                                objectTypeName: objectType.objectTypeName,
                                objectDataType: objectType.objectType,
                                extraProperties: extraProperties,
                            )
                        }

                        Self.dynamicObjectInitDeclaration(
                            context: swiftTypeName,
                            objectTypes: objectTypes,
                            garbage: garbage,
                            objectDataPropertyName: objectDataPropertyName,
                            extraProperties: extraProperties,
                        )

                        Self.dynamicObjectEncodeDeclaration(
                            context: swiftTypeName,
                            objectTypes: objectTypes,
                            garbage: garbage,
                            objectDataPropertyName: objectDataPropertyName,
                            extraProperties: extraProperties,
                        )

                        if objectDataPropertyName != "__self__" {
                            Self.dynamicObjectDecodeCustomTypeDeclaration(
                                context: swiftTypeName,
                                hasAlternateObjectData: alternateObjectDataPropertyName != objectDataPropertyName,
                                extraProperties: extraProperties,
                            )
                            Self.dynamicObjectCodingKeysDeclaration(
                                context: swiftTypeName,
                                objectTypePropertyName: objectTypePropertyName,
                                objectDataPropertyName: objectDataPropertyName,
                                alternateObjectDataPropertyName: alternateObjectDataPropertyName == objectDataPropertyName ? nil : alternateObjectDataPropertyName,
                                extraProperties: extraProperties,
                            )
                        } else {
                            Self.dynamicObjectCodingKeysDeclaration(
                                context: swiftTypeName,
                                objectTypePropertyName: objectTypePropertyName,
                                objectDataPropertyName: nil,
                                alternateObjectDataPropertyName: nil,
                                extraProperties: extraProperties,
                            )
                        }

                        stringEnum.enumDeclaration(includeVisibility: true)
                            .with(\.leadingTrivia, .docLineComment("/// The list of supported object types\n"))
                        Self.dynamicObjectTypeDeclaration(
                            context: swiftTypeName,
                            objectTypes: objectTypes,
                            garbage: garbage,
                        )

                        if allIdentifiable {
                            for declaration in Self.dynamicObjectIdentifiableDeclarations(
                                context: swiftTypeName,
                                objectTypes: objectTypes,
                                garbage: garbage,
                                extraProperties: extraProperties,
                            ) {
                                declaration
                            }
                        }

                        for subType in subTypes {
                            subType
                        }
                    }
                }

                if outputWithExtension, let extensionName = parentClassName, !extensionName.isEmpty {
                    let extensionDeclaration = SwiftGeneratedSyntax.parse("data type \(extensionName).\(swiftTypeName) extension") {
                        try ExtensionDeclSyntax("public extension \(raw: extensionName)") {
                            enumDeclaration
                        }
                    }

                    return DeclSyntax(extensionDeclaration)
                }

                return DeclSyntax(enumDeclaration)
            case .reference:
                return nil
            case .genericReference:
                return nil
        }
    }

    /// Return the default value for the current type name.
    func getDefaultValue(required: Bool) -> String? {
        if dataType.isSwiftPatchableValue {
            return ".unmodified"
        }

        var defaultValue: String?
        switch dataType {
            case let .string(initialValue):
                if let value = initialValue {
                    defaultValue = value.swiftStringLiteral
                }
            case let .int(initialValue):
                if let value = initialValue {
                    defaultValue = "\(value)"
                }
            case let .int8(initialValue):
                if let value = initialValue {
                    defaultValue = "\(value)"
                }
            case let .int16(initialValue):
                if let value = initialValue {
                    defaultValue = "\(value)"
                }
            case let .int32(initialValue):
                if let value = initialValue {
                    defaultValue = "\(value)"
                }
            case let .int64(initialValue):
                if let value = initialValue {
                    defaultValue = "\(value)"
                }
            case let .uint(initialValue):
                if let value = initialValue {
                    defaultValue = "\(value)"
                }
            case let .uint8(initialValue):
                if let value = initialValue {
                    defaultValue = "\(value)"
                }
            case let .uint16(initialValue):
                if let value = initialValue {
                    defaultValue = "\(value)"
                }
            case let .uint32(initialValue):
                if let value = initialValue {
                    defaultValue = "\(value)"
                }
            case let .uint64(initialValue):
                if let value = initialValue {
                    defaultValue = "\(value)"
                }
            case let .double(initialValue):
                if let value = initialValue {
                    defaultValue = "\(value)"
                }
            case let .url(initialValue):
                if let value = initialValue {
                    defaultValue = "URL(string: \(value.absoluteString.swiftStringLiteral))!"
                }
            case let .date(initialValue):
                if let value = initialValue {
                    defaultValue = "Date(timeIntervalSince1970: \(value.timeIntervalSince1970))"
                }
            case let .bool(initialValue):
                defaultValue = String(describing: initialValue)
            case let .stringEnum(_, values, initialValue, _, _):
                if let value = initialValue,
                   let selectedCase = values.first(where: { $0.name == value }) {
                    defaultValue = ".\(selectedCase.name.swiftEnumValueDeclaration)"
                }
            case let .intEnum(_, values, initialValue, _):
                if let value = initialValue,
                   let selectedCase = values.first(where: { $0.rawValue == value }) {
                    defaultValue = ".\(SwiftIntEnum.intEnumCaseName(selectedCase))"
                }
            default:
                break
        }

        if !required, defaultValue == nil {
            return "nil"
        }

        return defaultValue
    }

    /// The Swift type as written in a contract without other types, for messages and to compare names.
    var swiftTypeDeclaration: String {
        SwiftTypeMark.strip(swiftTypeReference)
    }

    /// The Swift type for generated code. Contract types are marked, see ``SwiftTypeMark``.
    var swiftTypeReference: String {
        switch dataType {
            case .uuid: return String(describing: UUID.self)
            case .string: return String(describing: String.self)
            case .int: return String(describing: Int.self)
            case .int64: return String(describing: Int64.self)
            case .int32: return String(describing: Int32.self)
            case .int16: return String(describing: Int16.self)
            case .int8: return String(describing: Int8.self)
            case .uint: return String(describing: UInt.self)
            case .uint64: return String(describing: UInt64.self)
            case .uint32: return String(describing: UInt32.self)
            case .uint16: return String(describing: UInt16.self)
            case .uint8: return String(describing: UInt8.self)
            case .double: return String(describing: Double.self)
            case .date: return String(describing: Date.self)
            case .time: return "Time"
            case .timelessDate: return "TimelessDate"
            case .url: return String(describing: URL.self)
            case .bool: return String(describing: Bool.self)
            case .binary: return String(describing: Data.self)
            case let .keyedByString(type, isOptional):
                if isOptional {
                    return "[\(String(describing: String.self)): \(Self(dataType: type).swiftTypeReference)?]"
                }
                return "[\(String(describing: String.self)): \(Self(dataType: type).swiftTypeReference)]"
            case let .stringEnum(typeName, _, _, _, _):
                return SwiftTypeMark.mark(ApiTypeNameResolver.shared.scopedName(for: dataType) ?? typeName.swiftTypeName, uuid: dataType.uuid)
            case let .intEnum(typeName, _, _, _):
                return SwiftTypeMark.mark(ApiTypeNameResolver.shared.scopedName(for: dataType) ?? typeName.swiftTypeName, uuid: dataType.uuid)
            case let .array(type):
                return "[\(Self(dataType: type).swiftTypeReference)]"
            case let .object(typeName, _, _, _, _, _):
                return SwiftTypeMark.mark(ApiTypeNameResolver.shared.scopedName(for: dataType) ?? typeName.swiftTypeName, uuid: dataType.uuid)
            case let .dynamicObject(typeName, _, _, _, _, _, _, _, _):
                return SwiftTypeMark.mark(ApiTypeNameResolver.shared.scopedName(for: dataType) ?? typeName.swiftTypeName, uuid: dataType.uuid)
            case let .reference(typeName, strict, _, _, referencedDataType):
                if let scopedName = ApiTypeNameResolver.shared.scopedName(for: dataType) {
                    return SwiftTypeMark.mark(scopedName, uuid: dataType.referenceUUID)
                }
                if let referencedDataType {
                    return Self(dataType: referencedDataType).swiftTypeReference
                }
                return strict ? SwiftTypeMark.mark(typeName.swiftTypeName, uuid: nil) : typeName
            case let .genericReference(typeName, types):
                let type = types.map { Self(dataType: $0).swiftTypeReference }.joined(separator: ", ")
                return "\(typeName)<\(type)>"
        }
    }

    private static func dynamicObjectCaseDeclaration(
        typeName: String,
        objectTypeName: String,
        objectDataType: ApiTypeSchema,
        extraProperties: [ApiModelProperty],
    ) -> EnumCaseDeclSyntax {
        let caseName = objectTypeName.swiftEnumValueDeclaration
        let associatedTypes = extraProperties.map(Self.swiftTypeReference(for:))
            + [Self(dataType: objectDataType).swiftTypeReference]
        let associatedValues = associatedTypes.isEmpty ? "" : "(\(associatedTypes.joined(separator: ", ")))"

        return SwiftGeneratedSyntax.parse("data type \(typeName) \(caseName) case") {
            try EnumCaseDeclSyntax("case \(raw: caseName)\(raw: associatedValues)")
        }
    }

    private static func dynamicObjectGarbageCaseDeclaration(typeName: String) -> EnumCaseDeclSyntax {
        SwiftGeneratedSyntax.parse("data type \(typeName) garbage case") {
            try EnumCaseDeclSyntax(
                """
                /// An object of a type this version does not know, with its full JSON.
                case garbage(\(raw: SwiftJSONValue.typeName))
                """,
            )
        }
    }

    private static func swiftTypeReference(for property: ApiModelProperty) -> String {
        let declaration = ApiTypeSchemaGenerator(dataType: property.dataType).swiftTypeReference
        return property.required ? declaration : "\(declaration)?"
    }

    private static func supportsDynamicObjectIdentifiable(_ dataType: ApiTypeSchema) -> Bool {
        switch dataType {
            case let .object(_, _, protocols, _, _, _):
                protocols.contains("Identifiable")
            case let .reference(_, _, _, _, dataType):
                dataType.map(supportsDynamicObjectIdentifiable) ?? false
            case .stringEnum,
                 .intEnum:
                true
            default:
                false
        }
    }

    private static func dynamicObjectDecodeCustomTypeDeclaration(
        context: String,
        hasAlternateObjectData: Bool,
        extraProperties: [ApiModelProperty],
    ) -> FunctionDeclSyntax {
        let keys = SwiftDynamicObjectKeys(extraPropertyNames: extraProperties.map(\.propertyName))
        let decodes = ([keys.objectData] + (hasAlternateObjectData ? [keys.alternateObjectData] : [])).map { key in
            """
            if let value = try container.decodeIfPresent(T.self, forKey: .\(key)) {
                    return value
                }
            """
        }.joined(separator: "\n\n    ")
        return SwiftGeneratedSyntax.parse("data type \(context) decode custom type") {
            try FunctionDeclSyntax(
                """
                /// Utility method that allows to decode from `\(raw: keys.objectData)`
                private static func decodeCustomType<T: Decodable>(_ container: KeyedDecodingContainer<CodingKeys>) throws -> T {
                    \(raw: decodes)

                    throw DecodingError.dataCorrupted(
                        DecodingError.Context(codingPath: container.codingPath, debugDescription: "Missing object data")
                    )
                }
                """,
            )
        }
    }

    private static func dynamicObjectCodingKeysDeclaration(
        context: String,
        objectTypePropertyName: String,
        objectDataPropertyName: String?,
        alternateObjectDataPropertyName: String?,
        extraProperties: [ApiModelProperty],
    ) -> EnumDeclSyntax {
        let keys = SwiftDynamicObjectKeys(extraPropertyNames: extraProperties.map(\.propertyName))
        return SwiftGeneratedSyntax.parse("data type \(context) coding keys") {
            try EnumDeclSyntax(
                """
                /// The coding keys
                public enum CodingKeys: String, CodingKey
                """,
            ) {
                try EnumCaseDeclSyntax("case \(raw: keys.objectType) = \(raw: objectTypePropertyName.debugDescription)")
                if let objectDataPropertyName {
                    try EnumCaseDeclSyntax("case \(raw: keys.objectData) = \(raw: objectDataPropertyName.debugDescription)")
                }
                if let alternateObjectDataPropertyName {
                    try EnumCaseDeclSyntax("case \(raw: keys.alternateObjectData) = \(raw: alternateObjectDataPropertyName.debugDescription)")
                }
                for prop in extraProperties {
                    try EnumCaseDeclSyntax("case \(raw: prop.propertyName) = \(raw: prop.rawName.debugDescription)")
                }
            }
        }
    }

    private static func dynamicObjectTypeDeclaration(
        context: String,
        objectTypes: [(objectTypeName: String, objectTypeRawName: String, objectType: ApiTypeSchema)],
        garbage: Bool,
    ) -> VariableDeclSyntax {
        let garbageCase = garbage ? "case .garbage: return .garbage\n" : ""
        let objectTypeCases = objectTypes.map {
            let caseName = $0.objectTypeName.swiftEnumValueDeclaration
            return "case .\(caseName): return .\(caseName)"
        }.joined(separator: "\n")

        return SwiftGeneratedSyntax.parse("data type \(context) object type") {
            try VariableDeclSyntax(
                """
                public var objectType: ObjectType {
                    switch self {
                    \(raw: garbageCase)\(raw: objectTypeCases)
                    }
                }
                """,
            )
        }
    }

    private static func dynamicObjectEncodeDeclaration(
        context: String,
        objectTypes: [(objectTypeName: String, objectTypeRawName: String, objectType: ApiTypeSchema)],
        garbage: Bool,
        objectDataPropertyName: String,
        extraProperties: [ApiModelProperty],
    ) -> FunctionDeclSyntax {
        let keys = SwiftDynamicObjectKeys(extraPropertyNames: extraProperties.map(\.propertyName))
        let payloadVariableName = dynamicObjectPayloadVariableName(extraProperties: extraProperties)
        let containerVariableName = "container".swiftUniqueName(besides: Set(extraProperties.map(\.propertyName) + [payloadVariableName]))
        let extraBindings = dynamicObjectExtraBindings(
            extraProperties: extraProperties,
            reservedNames: [payloadVariableName, containerVariableName, "encoder", .selfProperty],
        )
        let garbageCase = garbage ? "case let .garbage(\(payloadVariableName)): try \(payloadVariableName).encode(to: encoder)\n" : ""
        let objectTypeCases = objectTypes.map { objectType in
            let caseName = objectType.objectTypeName.swiftEnumValueDeclaration
            let associatedValues = extraBindings.map(\.localName).joined(separator: ", ")
            let patternValues = associatedValues.isEmpty ? payloadVariableName : "\(associatedValues), \(payloadVariableName)"
            let extraEncodes = extraBindings.map { binding in
                if binding.property.required {
                    return "try \(containerVariableName).encode(\(binding.localName), forKey: .\(binding.property.propertyName))"
                }
                return "try \(containerVariableName).encodeIfPresent(\(binding.localName), forKey: .\(binding.property.propertyName))"
            }.joined(separator: "\n")
            let valueEncode = if objectDataPropertyName == "__self__" {
                "try \(payloadVariableName).encode(to: encoder)"
            } else {
                "try \(containerVariableName).encode(\(payloadVariableName), forKey: .\(keys.objectData))"
            }

            return """
            case let .\(caseName)(\(patternValues)):
                var \(containerVariableName) = encoder.container(keyedBy: CodingKeys.self)
                try \(containerVariableName).encode(objectType, forKey: .\(keys.objectType))
            \(extraEncodes)
                \(valueEncode)
            """
        }.joined(separator: "\n")

        return SwiftGeneratedSyntax.parse("data type \(context) encode") {
            try FunctionDeclSyntax(
                """
                /// Encoder to JSON
                public func encode(to encoder: Encoder) throws {
                    switch self {
                    \(raw: garbageCase)\(raw: objectTypeCases)
                    }
                }
                """,
            )
        }
    }

    private static func dynamicObjectExtraBindings(
        extraProperties: [ApiModelProperty],
        reservedNames: Set<String>,
    ) -> [(property: ApiModelProperty, localName: String)] {
        var usedNames = reservedNames
        return extraProperties.map { property in
            let localName = property.propertyName.swiftUniqueName(besides: usedNames)
            usedNames.insert(localName)
            return (property: property, localName: localName)
        }
    }

    private static func dynamicObjectPayloadVariableName(extraProperties: [ApiModelProperty]) -> String {
        let usedNames = Set(extraProperties.map(\.propertyName))
        guard usedNames.contains("value") else {
            return "value"
        }

        var index = 0
        var candidate = "payload"
        while usedNames.contains(candidate) {
            index += 1
            candidate = "payload\(index)"
        }
        return candidate
    }

    private static func dynamicObjectInitDeclaration(
        context: String,
        objectTypes: [(objectTypeName: String, objectTypeRawName: String, objectType: ApiTypeSchema)],
        garbage: Bool,
        objectDataPropertyName: String,
        extraProperties: [ApiModelProperty],
    ) -> InitializerDeclSyntax {
        let keys = SwiftDynamicObjectKeys(extraPropertyNames: extraProperties.map(\.propertyName))
        let containerVariableName = "container".swiftUniqueName(besides: Set(extraProperties.map(\.propertyName) + ["decoder"]))
        let contentTypeVariableName = "contentType".swiftUniqueName(besides: Set(extraProperties.map(\.propertyName)))
        let extraBindings = dynamicObjectExtraBindings(
            extraProperties: extraProperties,
            reservedNames: [containerVariableName, contentTypeVariableName, "decoder", .selfProperty],
        )
        let extraDecodes = extraBindings.map { binding -> String in
            let typeName = ApiTypeSchemaGenerator(dataType: binding.property.dataType).swiftTypeReference
            if binding.property.required {
                return "let \(binding.localName) = try \(containerVariableName).decode(\(typeName).self, forKey: .\(binding.property.propertyName))"
            }
            return "let \(binding.localName) = try \(containerVariableName).decodeIfPresent(\(typeName).self, forKey: .\(binding.property.propertyName))"
        }.joined(separator: "\n")
        // Only a text that no case declares is garbage. Anything else that does not fit is a decoding error.
        let contentType = garbage
            ? "try ObjectType(rawValue: \(containerVariableName).decode(String.self, forKey: .\(keys.objectType))) ?? .garbage"
            : "try \(containerVariableName).decode(ObjectType.self, forKey: .\(keys.objectType))"
        let garbageCase = garbage ? "case .garbage: self = try .garbage(\(SwiftJSONValue.typeName)(from: decoder))\n" : ""
        let objectTypeCases = objectTypes.map { objectType -> String in
            let caseName = objectType.objectTypeName.swiftEnumValueDeclaration
            let decodedObjectArgument = if objectDataPropertyName == "__self__" {
                "try .init(from: decoder)"
            } else {
                "try \(context).decodeCustomType(\(containerVariableName))"
            }
            let arguments = (extraBindings.map(\.localName) + [decodedObjectArgument]).joined(separator: ", ")

            return """
            case .\(caseName):
            \(extraDecodes)
                self = .\(caseName)(\(arguments))
            """
        }.joined(separator: "\n")

        return SwiftGeneratedSyntax.parse("data type \(context) init") {
            try InitializerDeclSyntax(
                """
                public init(from decoder: Decoder) throws {
                    let \(raw: containerVariableName) = try decoder.container(keyedBy: CodingKeys.self)
                    let \(raw: contentTypeVariableName) = \(raw: contentType)
                    switch \(raw: contentTypeVariableName) {
                    \(raw: garbageCase)\(raw: objectTypeCases)
                    }
                }
                """,
            )
        }
    }

    private static func dynamicObjectIdentifiableDeclarations(
        context: String,
        objectTypes: [(objectTypeName: String, objectTypeRawName: String, objectType: ApiTypeSchema)],
        garbage: Bool,
        extraProperties: [ApiModelProperty],
    ) -> [DeclSyntax] {
        let garbageCase = garbage ? "case .garbage: return ObjectType.garbage.rawValue\n" : ""
        let ignoredExtraValues = extraProperties.map { _ in "_, " }.joined()
        let objectTypeCases = objectTypes.map {
            let caseName = $0.objectTypeName.swiftEnumValueDeclaration
            return "case let .\(caseName)(\(ignoredExtraValues)value): return \"\\(ObjectType.\(caseName).rawValue)_\\(value.id)\""
        }.joined(separator: "\n")

        return [
            DeclSyntax(SwiftGeneratedSyntax.parse("data type \(context) id") {
                try VariableDeclSyntax(
                    """
                    public var id: String {
                        switch self {
                        \(raw: garbageCase)\(raw: objectTypeCases)
                        }
                    }
                    """,
                )
            })
        ]
    }
}
