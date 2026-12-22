import Foundation

package struct KotlinProperty: Hashable {
    package var mutable: Bool
    package var name: String
    package var typeName: KotlinTypeName
    package var nullable: Bool
    package var defaultValue: String?
    package var annotations: [String]
    package var modifiers: [String]
    package var additionalImports: Set<String>

    package init(
        mutable: Bool = false,
        name: String,
        typeName: KotlinTypeName,
        nullable: Bool = false,
        defaultValue: String? = nil,
        annotations: [String] = [],
        modifiers: [String] = [],
        additionalImports: Set<String> = [],
    ) {
        self.mutable = mutable
        self.name = name
        self.typeName = typeName
        self.nullable = nullable
        self.defaultValue = defaultValue
        self.annotations = annotations
        self.modifiers = modifiers
        self.additionalImports = additionalImports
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

    package var isDirectByteArray: Bool {
        typeName.declaration == "ByteArray"
    }

    package var hashCodeExpression: String {
        if isDirectByteArray {
            return nullable ? "(\(name)?.contentHashCode() ?: 0)" : "\(name).contentHashCode()"
        }
        return nullable ? "(\(name)?.hashCode() ?: 0)" : "\(name).hashCode()"
    }

    package func byteArrayEqualityExpression(otherPrefix: String, otherValueName: String) -> String {
        if !nullable {
            return "if (!\(name).contentEquals(\(otherPrefix).\(name))) return false"
        }
        return """
        val \(otherValueName) = \(otherPrefix).\(name)
        if (\(name) == null) {
            if (\(otherValueName) != null) return false
        } else if (\(otherValueName) == null || !\(name).contentEquals(\(otherValueName))) return false
        """
    }
}
