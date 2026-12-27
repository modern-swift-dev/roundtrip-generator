import Foundation
import GeneratorModels

package struct KotlinProperty: Hashable {
    package var mutable: Bool
    package var name: String
    package var typeName: KotlinTypeName
    package var nullable: Bool
    package var defaultValue: String?
    package var annotations: [String]
    package var modifiers: [String]
    package var additionalImports: Set<String>
    /// Whether the value is or holds binary data, which `==` compares by identity.
    package var holdsBinary: Bool

    package init(
        mutable: Bool = false,
        name: String,
        typeName: KotlinTypeName,
        nullable: Bool = false,
        defaultValue: String? = nil,
        annotations: [String] = [],
        modifiers: [String] = [],
        additionalImports: Set<String> = [],
        holdsBinary: Bool = false,
    ) {
        self.mutable = mutable
        self.name = name
        self.typeName = typeName
        self.nullable = nullable
        self.defaultValue = defaultValue
        self.annotations = annotations
        self.modifiers = modifiers
        self.additionalImports = additionalImports
        self.holdsBinary = holdsBinary
    }

    /// A property of a serializable class that has the JSON of `dataType`.
    package init(
        name: String,
        dataType: ApiTypeSchema,
        mappings: [KotlinTypeMapping],
        runtimePackage: String,
        nullable: Bool = false,
        defaultValue: String? = nil,
        annotations: [String] = [],
        additionalImports: Set<String> = [],
    ) {
        self.init(
            name: name,
            typeName: KotlinTypeEmitter(
                dataType: dataType,
                mappings: mappings,
                serializablePropertyRuntimePackage: runtimePackage,
            ).typeName,
            nullable: nullable,
            defaultValue: defaultValue,
            annotations: annotations,
            additionalImports: additionalImports
                .union(dataType.holdsKotlinBinary ? kotlinContentEqualityImports(runtimePackage: runtimePackage) : []),
            holdsBinary: dataType.holdsKotlinBinary,
        )
    }

    package var imports: Set<String> {
        typeName.imports.union(additionalImports)
    }

    package var declaration: String {
        let keyword = mutable ? "var" : "val"
        let typeDeclaration = nullable ? typeName.nullable.declaration : typeName.declaration
        let defaultDeclaration = defaultValue.map { " = \($0)" } ?? ""
        let modifierDeclaration = modifiers.isEmpty ? "" : "\(modifiers.joined(separator: " ")) "
        let propertyDeclaration = "\(modifierDeclaration)\(keyword) \(name): \(typeDeclaration)\(defaultDeclaration)"

        if annotations.isEmpty {
            return propertyDeclaration
        }

        return (annotations + [propertyDeclaration]).joined(separator: "\n")
    }
}
