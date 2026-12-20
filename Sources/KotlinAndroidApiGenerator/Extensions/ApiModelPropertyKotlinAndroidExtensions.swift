import Foundation
import GeneratorModels

extension ApiModelProperty {
    var kotlinProperty: KotlinAndroidProperty {
        kotlinProperty(options: .init())
    }

    func kotlinProperty(options: KotlinAndroidGeneratorOptions) -> KotlinAndroidProperty {
        let name = propertyName.kotlinPropertyName
        let needsSerialName = rawName != propertyName
        let annotations = needsSerialName
            ? ["@SerialName(\(rawName.kotlinStringLiteral))"]
            : []
        let patchableAnnotations = dataType.isKotlinAndroidPatchableValue
            ? ["@EncodeDefault(EncodeDefault.Mode.NEVER)"]
            : []
        // kotlinx omits values equal to their default; a required property must always reach the server.
        let encodesDefault = required && !dataType.isKotlinAndroidPatchableValue
            && dataType.kotlinDefaultValue(required: true, options: options) != nil
        let requiredDefaultAnnotations = encodesDefault ? ["@EncodeDefault(EncodeDefault.Mode.ALWAYS)"] : []
        let serializerAnnotations: [String] = if dataType.usesDirectKotlinAndroidByteArraySerializer {
            ["@Serializable(with = ByteArrayBase64Serializer::class)"]
        } else if let serializer = dataType.kotlinAndroidStrictIntegerSerializerName {
            ["@Serializable(with = \(serializer)::class)"]
        } else {
            []
        }
        var imports: Set<String> = needsSerialName ? ["kotlinx.serialization.SerialName"] : []
        if let serializer = dataType.kotlinAndroidStrictIntegerSerializerName {
            imports.insert("\(options.runtimePackage).\(serializer)")
        }
        if dataType.isKotlinAndroidPatchableValue || encodesDefault {
            imports.insert("kotlinx.serialization.EncodeDefault")
        }

        return KotlinAndroidProperty(
            name: name,
            typeName: KotlinAndroidTypeEmitter(dataType: dataType, options: options).typeName,
            nullable: dataType.isKotlinAndroidPatchableValue ? false : !required,
            defaultValue: dataType.kotlinDefaultValue(required: required, options: options),
            annotations: annotations + patchableAnnotations + requiredDefaultAnnotations + serializerAnnotations,
            additionalImports: imports,
        )
    }
}

private extension ApiTypeSchema {
    var kotlinAndroidStrictIntegerSerializerName: String? {
        switch self {
            case .int,
                 .int32:
                "StrictIntSerializer"
            case .int64:
                "StrictLongSerializer"
            case let .reference(_, _, _, _, dataType):
                dataType?.kotlinAndroidStrictIntegerSerializerName
            default:
                nil
        }
    }
}
