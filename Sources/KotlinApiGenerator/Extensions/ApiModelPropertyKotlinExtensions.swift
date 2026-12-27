import Foundation
import GeneratorModels
import KotlinSupport

extension ApiModelProperty {
    var kotlinProperty: KotlinProperty {
        kotlinProperty(options: .init())
    }

    func kotlinProperty(options: KotlinGeneratorOptions) -> KotlinProperty {
        let name = propertyName.kotlinPropertyName
        let needsSerialName = rawName != name.trimmingCharacters(in: ["`"])
        let annotations = needsSerialName
            ? ["@SerialName(\(rawName.kotlinStringLiteral))"]
            : []
        // An unset patch field or omittable property is absent on the wire, where `null` means something else or is refused.
        let isOmittedWhenUnset = dataType.isKotlinPatchableValue || presence == .optionalNonNullable
        let omittedDefaultAnnotations = isOmittedWhenUnset ? ["@EncodeDefault(EncodeDefault.Mode.NEVER)"] : []
        // kotlinx omits values equal to their default; a required property must always reach the server.
        let encodesDefault = required && !dataType.isKotlinPatchableValue
            && dataType.kotlinDefaultValue(required: true, mappings: options.typeMappings) != nil
        let requiredDefaultAnnotations = encodesDefault ? ["@EncodeDefault(EncodeDefault.Mode.ALWAYS)"] : []
        var imports: Set<String> = needsSerialName ? ["kotlinx.serialization.SerialName"] : []
        if isOmittedWhenUnset || encodesDefault {
            imports.insert("kotlinx.serialization.EncodeDefault")
        }

        return KotlinProperty(
            name: name,
            dataType: dataType,
            mappings: options.typeMappings,
            runtimePackage: options.runtimePackage,
            nullable: dataType.isKotlinPatchableValue ? false : !required,
            defaultValue: dataType.kotlinDefaultValue(required: required, mappings: options.typeMappings),
            annotations: annotations + omittedDefaultAnnotations + requiredDefaultAnnotations,
            additionalImports: imports,
        )
    }
}
