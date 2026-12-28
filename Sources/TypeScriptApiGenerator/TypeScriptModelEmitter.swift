import Foundation
import GeneratorBuilder
import GeneratorModels

struct TypeScriptModelEmitter {
    /// The file the emitted code goes into, which decides how it reaches model codecs and runtime helpers.
    enum Destination {
        /// `models.ts`, which declares the model codecs and imports the runtime as a namespace, so a model
        /// whose codec is named like a runtime helper (a `Url` model's `decodeUrl`) does not clash with it.
        case models
        /// `operations.ts`, which imports the model codecs as `ModelCodecs` and the runtime helpers by name.
        case operations

        var codecPrefix: String {
            switch self {
                case .models: ""
                case .operations: "ModelCodecs."
            }
        }

        var typePrefix: String {
            switch self {
                case .models: ""
                case .operations: "Models."
            }
        }

        var runtimePrefix: String {
            switch self {
                case .models: "runtime."
                case .operations: ""
            }
        }
    }

    let dataTypes: [ApiTypeSchema]
    let options: TypeScriptGeneratorOptions
    let destination: Destination
    /// The declared types that get a strict structural check: event data and dynamic objects.
    let checkedTypeIDs: Set<UUID>
    private let declaredTypeNames: Set<String>

    init(
        dataTypes: [ApiTypeSchema],
        options: TypeScriptGeneratorOptions,
        destination: Destination = .models,
        checkedTypeIDs: Set<UUID> = [],
    ) {
        self.dataTypes = dataTypes
        self.options = options
        self.destination = destination
        self.checkedTypeIDs = checkedTypeIDs
        declaredTypeNames = Set(dataTypes.compactMap { $0.typeName?.tsTypeName })
    }

    private var recordType: String {
        "\("Record".builtInType(hiddenBy: declaredTypeNames))<string, unknown>"
    }

    private func typeDeclaration(for dataType: ApiTypeSchema) -> String {
        TypeScriptTypeEmitter(
            dataType: dataType,
            options: options,
            declaredTypePrefix: destination.typePrefix,
            declaredTypeNames: declaredTypeNames,
        ).declaration
    }

    func source() -> String {
        let declarations = dataTypes.compactMap { dataType in
            let check = checkDeclaration(for: dataType).map { "\n\n\($0)" } ?? ""
            return declaration(for: dataType).map { $0 + check }
        }
        let mappedImports = options.typeMappings
            .flatMap(\.imports)
            .withoutDuplicates()
            .joined(separator: "\n")
        return """
        // Generated code. Do not edit.

        \(mappedImports)
        import type { DateInterval, LocalizedData, PagedResults, PatchableValue } from \(options.runtimeModule.tsStringLiteral);
        import * as runtime from \(options.runtimeModule.tsStringLiteral);

        \(declarations.joined(separator: "\n\n"))
        """
    }

    private func declaration(for dataType: ApiTypeSchema) -> String? {
        switch dataType {
            case let .object(typeName, properties, _, _, _, _):
                objectDeclaration(typeName: typeName, properties: properties.filter(\.publishedAsField))
            case let .stringEnum(typeName, values, _, _, supportGarbage):
                stringEnumDeclaration(typeName: typeName, values: values, supportGarbage: supportGarbage)
            case let .intEnum(typeName, values, _, _):
                intEnumDeclaration(typeName: typeName, values: values)
            case let .dynamicObject(
                typeName,
                objectTypePropertyName,
                objectDataPropertyName,
                alternateObjectDataPropertyName,
                objectTypes,
                supportGarbage,
                _,
                _,
                extraProperties,
            ):
                dynamicObjectDeclaration(
                    typeName: typeName,
                    objectTypePropertyName: objectTypePropertyName,
                    objectDataPropertyName: objectDataPropertyName,
                    alternateObjectDataPropertyName: alternateObjectDataPropertyName,
                    objectTypes: objectTypes,
                    supportGarbage: supportGarbage,
                    extraProperties: extraProperties.filter(\.publishedAsField),
                )
            default:
                nil
        }
    }

    private func objectDeclaration(typeName: String, properties: [ApiModelProperty]) -> String {
        let name = typeName.tsTypeName
        let fields = properties.map { propertyDeclaration(for: $0, name: $0.propertyName.tsPropertyName) }.joined(separator: "\n")
        let nullChecks = decodedNullChecks(for: properties)
        let decodes = properties.map { propertyDecode(for: $0, name: $0.propertyName.tsPropertyName) }.joined(separator: "\n")
        let encodes = properties.map { propertyEncode(for: $0, name: $0.propertyName.tsPropertyName) }.joined(separator: "\n")

        return """
        export interface \(name) {
        \(fields.prepad())
        }

        export function decode\(name)(value: unknown): \(name) {
            const object = (value ?? {}) as \(recordType);
        \(nullChecks.prepad())
            return {
        \(decodes.prepad(2))
            };
        }

        export function encode\(name)(value: \(name)): unknown {
            const output: \(recordType) = {};
        \(encodes.prepad())
            return output;
        }
        """
    }

    private func stringEnumDeclaration(
        typeName: String,
        values: [(name: String, rawName: String)],
        supportGarbage: Bool,
    ) -> String {
        let name = typeName.tsTypeName
        let cases = (values.map(\.rawName) + (supportGarbage ? ["__garbage__"] : []))
            .map(\.tsStringLiteral)
            .joined(separator: " | ")
        let validCases = values.map { "case \($0.rawName.tsStringLiteral):" }.joined(separator: "\n")
        let fallback = supportGarbage ? "return \"__garbage__\";" : "throw new Error(`Unknown \(name) value: ${String(value)}`);"
        return """
        export type \(name) = \(cases);

        export function decode\(name)(value: unknown): \(name) {
            const rawValue = String(value);
            switch (rawValue) {
        \(validCases.prepad(2))
                    return rawValue as \(name);
                default:
                    \(fallback)
            }
        }

        export function encode\(name)(value: \(name)): unknown {
            return value;
        }
        """
    }

    private func intEnumDeclaration(typeName: String, values: [(name: String?, rawValue: Int)]) -> String {
        let name = typeName.tsTypeName
        let cases = values.map { String($0.rawValue) }.joined(separator: " | ")
        let validCases = values.map { "case \($0.rawValue):" }.joined(separator: "\n")
        return """
        export type \(name) = \(cases);

        export function decode\(name)(value: unknown): \(name) {
            const rawValue = Number(value);
            switch (rawValue) {
        \(validCases.prepad(2))
                    return rawValue as \(name);
                default:
                    throw new Error(`Unknown \(name) value: ${String(value)}`);
            }
        }

        export function encode\(name)(value: \(name)): unknown {
            return value;
        }
        """
    }

    private func dynamicObjectDeclaration(
        typeName: String,
        objectTypePropertyName: String,
        objectDataPropertyName: String,
        alternateObjectDataPropertyName: String,
        objectTypes: [(objectTypeName: String, objectTypeRawName: String, objectType: ApiTypeSchema)],
        supportGarbage: Bool,
        extraProperties: [ApiModelProperty],
    ) -> String {
        let name = typeName.tsTypeName
        let extraFields = extraProperties.map { propertyDeclaration(for: $0, name: $0.propertyName.tsExtraPropertyName) }.joined(separator: "\n")
        let cases = objectTypes.map { objectType -> String in
            let payloadType = typeDeclaration(for: objectType.objectType)
            let extra = extraFields.isEmpty ? "" : "\n\(extraFields)"
            return "{ objectType: \("\(objectType.objectTypeRawName)".tsStringLiteral); payload: \(payloadType);\(extra) }"
        } + (supportGarbage ? ["{ objectType: \"__garbage__\"; rawValue: unknown }"] : [])
        let typeUnion = cases.joined(separator: "\n    | ")

        let decoderCases = objectTypes.map { objectType in
            let nullChecks = decodedNullChecks(for: extraProperties)
            let extraDecodes = extraProperties.map { propertyDecode(for: $0, name: $0.propertyName.tsExtraPropertyName) }.joined(separator: "\n")
            let payloadSource = objectDataPropertyName == "__self__"
                ? "value"
                : "(object[\(objectDataPropertyName.tsStringLiteral)] ?? object[\(alternateObjectDataPropertyName.tsStringLiteral)])"
            let payloadDecode = decodeExpression(for: objectType.objectType, value: payloadSource, optional: false)
            return """
            case \(objectType.objectTypeRawName.tsStringLiteral):
            \(nullChecks.prepad())
                return {
                    objectType: \(objectType.objectTypeRawName.tsStringLiteral),
                    payload: \(payloadDecode),
            \(extraDecodes.prepad(2))
                };
            """
        }
        .joined(separator: "\n")
        // A declared case whose payload or extra properties do not fit is an error, not garbage.
        let check = options.mapping(for: typeName) == nil ? "check\(name)(value, \(name.tsStringLiteral));" : ""
        let unknownCase = supportGarbage
            ? """
            if (typeof objectType !== "string") {
                throw new Error("\(name) has no text discriminator");
            }
            return { objectType: "__garbage__", rawValue: value };
            """
            : "throw new Error(`Unknown \(name) discriminator: ${String(objectType)}`);"

        let encoderCases = objectTypes.map { objectType in
            let extraEncodes = extraProperties.map { propertyEncode(for: $0, name: $0.propertyName.tsExtraPropertyName) }.joined(separator: "\n")
            let payloadEncode = encodeExpression(for: objectType.objectType, value: "value.payload")
            let payloadLine = objectDataPropertyName == "__self__"
                ? "Object.assign(output, \(payloadEncode));"
                : "output[\(objectDataPropertyName.tsStringLiteral)] = \(payloadEncode);"
            return """
            case \(objectType.objectTypeRawName.tsStringLiteral):
                output[\(objectTypePropertyName.tsStringLiteral)] = value.objectType;
            \(extraEncodes.prepad())
                \(payloadLine)
                return output;
            """
        }
        .joined(separator: "\n")

        let garbageEncode = supportGarbage
            ? """
            if (value.objectType === "__garbage__") {
                return value.rawValue;
            }
            """
            : ""

        return """
        export type \(name) =
            | \(typeUnion);

        export function decode\(name)(value: unknown): \(name) {
        \(check.prepad())
            const object = (value ?? {}) as \(recordType);
            const objectType = object[\(objectTypePropertyName.tsStringLiteral)];
            switch (objectType) {
        \(decoderCases.prepad())
                default:
        \(unknownCase.prepad(3))
            }
        }

        export function encode\(name)(value: \(name)): unknown {
        \(garbageEncode.prepad())
            const output: \(recordType) = {};
            switch (value.objectType) {
        \(encoderCases.prepad())
            }
        }
        """
    }

    /// A check function for an object type in `checkedTypeIDs`; enums are checked inline by JSON kind.
    private func checkDeclaration(for dataType: ApiTypeSchema) -> String? {
        guard let uuid = dataType.declaredTypeScriptTypeID, checkedTypeIDs.contains(uuid) else {
            return nil
        }
        let name: String
        let body: String
        switch dataType {
            case let .object(typeName, properties, _, _, _, _) where options.mapping(for: typeName) == nil:
                name = typeName.tsTypeName
                body = "\(destination.runtimePrefix)checkJsonObject(value, path, \(propertyChecks(properties)));"
            case let .dynamicObject(
                typeName,
                objectTypePropertyName,
                objectDataPropertyName,
                alternateObjectDataPropertyName,
                objectTypes,
                _,
                _,
                _,
                extraProperties,
            ) where options.mapping(for: typeName) == nil:
                name = typeName.tsTypeName
                let payloadPath = objectDataPropertyName == "__self__" ? "path" : "path + \(".\(objectDataPropertyName)".tsStringLiteral)"
                let payloadSource = objectDataPropertyName == "__self__"
                    ? "value"
                    : "object[\(objectDataPropertyName.tsStringLiteral)] ?? object[\(alternateObjectDataPropertyName.tsStringLiteral)]"
                let cases = objectTypes.map { objectType in
                    """
                    case \(objectType.objectTypeRawName.tsStringLiteral):
                        \(checkExpression(for: objectType.objectType))(\(payloadSource), \(payloadPath));
                        break;
                    """
                }.joined(separator: "\n")
                let published = extraProperties.filter(\.publishedAsField)
                let extraCheck = published.isEmpty ? "" : "\n\(destination.runtimePrefix)checkJsonObject(value, path, \(propertyChecks(published)));"
                body = """
                const object = \(destination.runtimePrefix)checkJsonObject(value, path, {});
                switch (object[\(objectTypePropertyName.tsStringLiteral)]) {
                \(cases.prepad())
                    default:
                        // Unknown discriminators are left to the decoder.
                        return;
                }\(extraCheck)
                """
            default:
                return nil
        }
        return """
        export function check\(name)(value: unknown, path: string): void {
        \(body.prepad())
        }
        """
    }

    private func propertyChecks(_ properties: [ApiModelProperty]) -> String {
        let entries = properties.filter(\.publishedAsField).map { property in
            let check = checkExpression(for: property.dataType)
            let presenceCheck = switch property.presence {
                case .required:
                    check
                case .optionalNonNullable:
                    "\(destination.runtimePrefix)checkJsonOptional(\(check))"
                case .optionalNullable:
                    "\(destination.runtimePrefix)checkJsonNullable(\(check))"
            }
            return "\(property.rawName.tsStringLiteral): \(presenceCheck),"
        }
        guard !entries.isEmpty else {
            return "{}"
        }
        return """
        {
        \(entries.joined(separator: "\n").prepad())
        }
        """
    }

    /// A `JsonCheck` expression accepting exactly the JSON kinds the schema's decoder expects.
    func checkExpression(for dataType: ApiTypeSchema) -> String {
        switch dataType {
            case .uuid,
                 .string,
                 .timelessDate,
                 .time,
                 .date,
                 .url,
                 .binary,
                 .stringEnum:
                return "\(destination.runtimePrefix)checkJsonString"
            case .int,
                 .int64,
                 .int32,
                 .int16,
                 .int8,
                 .uint,
                 .uint64,
                 .uint32,
                 .uint16,
                 .uint8,
                 .double,
                 .intEnum:
                return "\(destination.runtimePrefix)checkJsonNumber"
            case .bool:
                return "\(destination.runtimePrefix)checkJsonBoolean"
            case let .keyedByString(type, isOptional):
                let item = checkExpression(for: type)
                return "\(destination.runtimePrefix)checkJsonMap(\(isOptional ? "\(destination.runtimePrefix)checkJsonNullable(\(item))" : item))"
            case let .array(type):
                return "\(destination.runtimePrefix)checkJsonArray(\(checkExpression(for: type)))"
            case let .object(typeName, _, _, _, _, _),
                 let .dynamicObject(typeName, _, _, _, _, _, _, _, _):
                return options.mapping(for: typeName) == nil ? "\(destination.codecPrefix)check\(typeName.tsTypeName)" : "\(destination.runtimePrefix)checkJsonAny"
            case let .reference(typeName, _, _, _, referencedDataType):
                if let referencedDataType {
                    return checkExpression(for: referencedDataType)
                }
                return options.mapping(for: typeName) == nil ? "\(destination.codecPrefix)check\(typeName.tsTypeName)" : "\(destination.runtimePrefix)checkJsonAny"
            case .genericReference:
                if let patchedType = patchedType(of: dataType) {
                    return "\(destination.runtimePrefix)checkJsonNullable(\(checkExpression(for: patchedType)))"
                }
                guard let generic = runtimeGeneric(dataType) else {
                    // Other generic types are not decoded either.
                    return "\(destination.runtimePrefix)checkJsonAny"
                }
                return "\(destination.runtimePrefix)checkJson\(generic.typeName)(\(checkExpression(for: generic.itemType)))"
        }
    }

    private func propertyDeclaration(for property: ApiModelProperty, name: String) -> String {
        let type = typeDeclaration(for: property.dataType)
        let optional = property.required ? "" : "?"
        let nullable = property.presence == .optionalNullable ? " | null" : ""
        return "\(name)\(optional): \(type)\(nullable);"
    }

    /// Refuses a wire `null` for the optional properties that do not take one. A patched field does: it deletes the value.
    private func decodedNullChecks(for properties: [ApiModelProperty]) -> String {
        properties
            .filter { $0.presence == .optionalNonNullable && patchedType(of: $0.dataType) == nil }
            .map { nullCheck(for: $0, value: "object[\($0.rawName.tsStringLiteral)]") }
            .joined(separator: "\n")
    }

    /// The field of the decoded object literal.
    private func propertyDecode(for property: ApiModelProperty, name: String) -> String {
        let value = "object[\(property.rawName.tsStringLiteral)]"
        let isPatched = patchedType(of: property.dataType) != nil
        let decoded = decodeExpression(for: property.dataType, value: value, optional: property.presence == .optionalNullable && !isPatched)
        let expression = property.presence == .optionalNonNullable && !isPatched
            ? "\(value) === undefined ? undefined : \(decoded)"
            : decoded
        return "\(name): \(expression),"
    }

    /// The statement that writes the property to the `output` object, unless it is absent or an unmodified patched field.
    private func propertyEncode(for property: ApiModelProperty, name: String) -> String {
        let prop = "value.\(name)"
        let isPatched = patchedType(of: property.dataType) != nil
        if property.required, !isPatched {
            return "output[\(property.rawName.tsStringLiteral)] = \(encodeExpression(for: property.dataType, value: prop));"
        }
        let nullCheck = property.presence == .optionalNonNullable
            ? "\(nullCheck(for: property, value: prop))\n    "
            : ""
        let encoded = property.presence == .optionalNullable
            ? "\(prop) === null ? null : \(encodeExpression(for: property.dataType, value: prop))"
            : encodeExpression(for: property.dataType, value: prop)
        return """
        if (\(prop) !== undefined\(isPatched ? " && \(prop)?.state !== \"unmodified\"" : "")) {
            \(nullCheck)output[\(property.rawName.tsStringLiteral)] = \(encoded);
        }
        """
    }

    /// The type a `PatchableValue` patches, or `nil` for any other type and when an option maps `PatchableValue` to another type.
    private func patchedType(of dataType: ApiTypeSchema) -> ApiTypeSchema? {
        switch dataType {
            case let .genericReference(typeName, types)
            where typeName == "PatchableValue" && options.mapping(for: typeName)?.typeScriptType == typeName:
                types.first
            case let .reference(_, _, _, _, referencedDataType):
                referencedDataType.flatMap(patchedType)
            default:
                nil
        }
    }

    /// A generic type of the runtime, whose values the codecs convert, or `nil` when an option maps it to another type.
    private func runtimeGeneric(_ dataType: ApiTypeSchema) -> (typeName: String, itemType: ApiTypeSchema)? {
        guard case let .genericReference(typeName, types) = dataType, let itemType = types.first,
              ["PagedResults", "LocalizedData"].contains(typeName), options.mapping(for: typeName)?.typeScriptType == typeName else {
            return nil
        }
        return (typeName, itemType)
    }

    private func nullCheck(for property: ApiModelProperty, value: String) -> String {
        let message = "\(property.rawName) cannot be null".tsStringLiteral
        return "if (\(value) === null) throw new TypeError(\(message));"
    }

    func decodeExpression(for dataType: ApiTypeSchema, value: String, optional: Bool = false) -> String {
        let expression: String
        switch dataType {
            case .uuid,
                 .string,
                 .timelessDate,
                 .time:
                expression = "String(\(value))"
            case .int,
                 .int64,
                 .int32,
                 .int16,
                 .int8,
                 .uint,
                 .uint64,
                 .uint32,
                 .uint16,
                 .uint8,
                 .double:
                expression = "Number(\(value))"
            case .date:
                expression = "\(destination.runtimePrefix)decodeDate(\(value))"
            case .url:
                expression = "\(destination.runtimePrefix)decodeUrl(\(value))"
            case .bool:
                expression = "Boolean(\(value))"
            case .binary:
                expression = "\(destination.runtimePrefix)decodeArrayBuffer(\(value))"
            case let .keyedByString(type, isOptional):
                let item = decodeExpression(for: type, value: "item", optional: isOptional)
                expression = "Object.fromEntries(Object.entries((\(value) ?? {}) as \(recordType)).map(([key, item]) => [key, \(item)]))"
            case let .array(type):
                let item = decodeExpression(for: type, value: "item")
                expression = "((\(value) ?? []) as unknown[]).map((item) => \(item))"
            case let .stringEnum(typeName, _, _, _, _),
                 let .intEnum(typeName, _, _, _),
                 let .object(typeName, _, _, _, _, _),
                 let .dynamicObject(typeName, _, _, _, _, _, _, _, _):
                if options.mapping(for: typeName) != nil {
                    expression = "\(value) as \(typeDeclaration(for: dataType))"
                } else {
                    expression = "\(destination.codecPrefix)decode\(typeName.tsTypeName)(\(value))"
                }
            case let .reference(typeName, _, _, _, referencedDataType):
                if let referencedDataType {
                    expression = decodeExpression(for: referencedDataType, value: value)
                } else if options.mapping(for: typeName) != nil {
                    expression = "\(value) as \(typeDeclaration(for: dataType))"
                } else {
                    expression = "\(destination.codecPrefix)decode\(typeName.tsTypeName)(\(value))"
                }
            case .genericReference:
                if let generic = runtimeGeneric(dataType) {
                    let item = decodeExpression(for: generic.itemType, value: "item")
                    expression = "\(destination.runtimePrefix)decode\(generic.typeName)(\(value), (item) => \(item))"
                } else if let patchedType = patchedType(of: dataType) {
                    let item = decodeExpression(for: patchedType, value: "item")
                    expression = "\(destination.runtimePrefix)decodePatchableValue(\(value), (item) => \(item))"
                } else {
                    expression = "\(value) as \(typeDeclaration(for: dataType))"
                }
        }

        guard optional else {
            return expression
        }
        return "\(value) == null ? null : \(expression)"
    }

    func encodeExpression(for dataType: ApiTypeSchema, value: String) -> String {
        switch dataType {
            case let .array(type):
                let item = encodeExpression(for: type, value: "item")
                return "\(value).map((item) => \(item))"
            case let .keyedByString(type, isOptional):
                let item = encodeExpression(for: type, value: "item")
                let output = isOptional ? "item == null ? null : \(item)" : item
                return "Object.fromEntries(Object.entries(\(value)).map(([key, item]) => [key, \(output)]))"
            case let .stringEnum(typeName, _, _, _, _),
                 let .intEnum(typeName, _, _, _),
                 let .object(typeName, _, _, _, _, _),
                 let .dynamicObject(typeName, _, _, _, _, _, _, _, _):
                if options.mapping(for: typeName) != nil {
                    return "\(destination.runtimePrefix)encodeJsonValue(\(value))"
                }
                return "\(destination.codecPrefix)encode\(typeName.tsTypeName)(\(value))"
            case let .reference(typeName, _, _, _, referencedDataType):
                if let referencedDataType {
                    return encodeExpression(for: referencedDataType, value: value)
                }
                if options.mapping(for: typeName) != nil {
                    return "\(destination.runtimePrefix)encodeJsonValue(\(value))"
                }
                return "\(destination.codecPrefix)encode\(typeName.tsTypeName)(\(value))"
            case .genericReference:
                if let generic = runtimeGeneric(dataType) {
                    let item = encodeExpression(for: generic.itemType, value: "item")
                    return "\(destination.runtimePrefix)encode\(generic.typeName)(\(value), (item) => \(item))"
                }
                guard let patchedType = patchedType(of: dataType) else {
                    return "\(destination.runtimePrefix)encodeJsonValue(\(value))"
                }
                let item = encodeExpression(for: patchedType, value: "item")
                return "\(destination.runtimePrefix)encodePatchableValue(\(value), (item) => \(item))"
            default:
                return "\(destination.runtimePrefix)encodeJsonValue(\(value))"
        }
    }
}
