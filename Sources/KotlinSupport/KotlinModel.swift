import Foundation
import GeneratorBuilder

package struct KotlinDataClass: Node {
    package var name: String
    package var properties: [KotlinProperty]
    package var annotations: [String]
    package var interfaces: [String]
    package var nestedDeclarations: [String]
    package var isDataClass: Bool
    package var includeGeneratedComment: Bool
    package var additionalImports: Set<String>

    package init(
        name: String,
        properties: [KotlinProperty],
        annotations: [String] = [],
        interfaces: [String] = [],
        nestedDeclarations: [String] = [],
        isDataClass: Bool = true,
        includeGeneratedComment: Bool = true,
        additionalImports: Set<String> = [],
    ) {
        self.name = name
        self.properties = properties
        self.annotations = annotations
        self.interfaces = interfaces
        self.nestedDeclarations = nestedDeclarations
        self.isDataClass = isDataClass
        self.includeGeneratedComment = includeGeneratedComment
        self.additionalImports = additionalImports
    }

    package var imports: Set<String> {
        properties.reduce(additionalImports) { imports, property in
            imports.union(property.imports)
        }
    }

    package func toString() -> String {
        var header: [any Node] = []
        if includeGeneratedComment {
            header.append("// Generated code. Modify at your own risk.")
        }
        header.append(contentsOf: annotations)

        let inheritance = interfaces.isEmpty ? "" : " : \(interfaces.joined(separator: ", "))"

        let declaration: String
        if properties.isEmpty {
            declaration = "class \(name)\(inheritance)"
        } else {
            let classKeyword = isDataClass ? "data class" : "class"
            let propertyNodes: [any Node] = properties.map { property in
                property.declaration.appendingCommaToLastLine()
            }
            declaration = Block {
                "\(classKeyword) \(name)("
                Indentation {
                    NodeList(propertyNodes)
                }
                ")\(inheritance)"
            }.toString()
        }

        let members = nestedDeclarations + (isDataClass ? kotlinContentEqualityMembers(className: name, properties: properties) : [])
        let body = if members.isEmpty {
            declaration
        } else {
            Block {
                "\(declaration) {"
                Indentation {
                    NodeList(members.map { $0 as any Node })
                }
                "}"
            }
            .toString()
        }

        return Block {
            NodeList(header)
            body
        }
        .toString()
    }
}

/// What `kotlinContentEqualityMembers` calls.
package func kotlinContentEqualityImports(runtimePackage: String) -> Set<String> {
    ["\(runtimePackage).apiContentEquals", "\(runtimePackage).apiContentHashCode"]
}

/// The `equals` and `hashCode` of a data class with binary data; none for a data class whose own compare every value.
package func kotlinContentEqualityMembers(className: String, properties: [KotlinProperty]) -> [String] {
    guard properties.contains(where: \.holdsBinary) else {
        return []
    }
    let comparisons = properties.map { property in
        // The parameter of `equals` hides a property of the same name.
        let name = property.name == "other" ? "this.other" : property.name
        return property.holdsBinary
            ? "if (!\(name).apiContentEquals(other.\(property.name))) return false"
            : "if (\(name) != other.\(property.name)) return false"
    }
    let hashCodes = properties.map { property in
        // So does the local variable of `hashCode`.
        let name = property.name == "result" ? "this.result" : property.name
        if property.holdsBinary {
            return "\(name).apiContentHashCode()"
        }
        return property.nullable ? "(\(name)?.hashCode() ?: 0)" : "\(name).hashCode()"
    }
    return [
        Block {
            "override fun equals(other: Any?): Boolean {"
            Indentation {
                "if (this === other) return true"
                "if (other !is \(className)) return false"
                NodeList(comparisons.map { $0 as any Node })
                "return true"
            }
            "}"
        }
        .toString(),
        Block {
            "override fun hashCode(): Int {"
            Indentation {
                "var result = \(hashCodes[0])"
                NodeList(hashCodes.dropFirst().map { "result = 31 * result + \($0)" as any Node })
                "return result"
            }
            "}"
        }
        .toString()
    ]
}

/// The runtime functions that `kotlinContentEqualityMembers` calls.
package let kotlinContentEqualityRuntime = """
/** Compares by content: binary data by its bytes, also inside lists, maps and the generic types of this file. */
fun Any?.apiContentEquals(other: Any?): Boolean =
    when {
        this is ByteArray && other is ByteArray -> contentEquals(other)
        this is List<*> && other is List<*> -> size == other.size && indices.all { this[it].apiContentEquals(other[it]) }
        this is Map<*, *> && other is Map<*, *> -> size == other.size && all { (key, value) -> key in other && value.apiContentEquals(other[key]) }
        this is PatchableValue.Modified<*> && other is PatchableValue.Modified<*> -> value.apiContentEquals(other.value)
        this is LocalizedData<*> && other is LocalizedData<*> -> values.apiContentEquals(other.values)
        this is PagedResults<*> && other is PagedResults<*> ->
            results.apiContentEquals(other.results) && next == other.next && count == other.count
        else -> this == other
    }

/** The hash code that goes with [apiContentEquals]. */
fun Any?.apiContentHashCode(): Int =
    when (this) {
        is ByteArray -> contentHashCode()
        is List<*> -> fold(1) { result, value -> 31 * result + value.apiContentHashCode() }
        is Map<*, *> -> entries.sumOf { (key, value) -> key.hashCode() xor value.apiContentHashCode() }
        is PatchableValue.Modified<*> -> value.apiContentHashCode()
        is LocalizedData<*> -> values.apiContentHashCode()
        is PagedResults<*> -> results.apiContentHashCode()
        else -> hashCode()
    }
"""

package struct KotlinEnumCase: Hashable {
    package var name: String
    package var arguments: [String]
    package var annotations: [String]

    package init(
        name: String,
        arguments: [String] = [],
        annotations: [String] = [],
    ) {
        self.name = name
        self.arguments = arguments
        self.annotations = annotations
    }

    package var declaration: String {
        let argumentDeclaration = arguments.isEmpty ? "" : "(\(arguments.joined(separator: ", ")))"
        let caseDeclaration = "\(name)\(argumentDeclaration)"

        if annotations.isEmpty {
            return caseDeclaration
        }

        return (annotations + [caseDeclaration]).joined(separator: "\n")
    }
}

package struct KotlinEnumClass: Node {
    package var name: String
    package var cases: [KotlinEnumCase]
    package var rawValuePropertyName: String?
    package var rawValueType: KotlinTypeName?
    package var annotations: [String]
    package var interfaces: [String]
    package var functions: [String]
    package var includeGeneratedComment: Bool
    package var additionalImports: Set<String>

    package init(
        name: String,
        cases: [KotlinEnumCase],
        rawValuePropertyName: String? = nil,
        rawValueType: KotlinTypeName? = nil,
        annotations: [String] = [],
        interfaces: [String] = [],
        functions: [String] = [],
        includeGeneratedComment: Bool = true,
        additionalImports: Set<String> = [],
    ) {
        self.name = name
        self.cases = cases
        self.rawValuePropertyName = rawValuePropertyName
        self.rawValueType = rawValueType
        self.annotations = annotations
        self.interfaces = interfaces
        self.functions = functions
        self.includeGeneratedComment = includeGeneratedComment
        self.additionalImports = additionalImports
    }

    package var imports: Set<String> {
        additionalImports.union(rawValueType?.imports ?? [])
    }

    package func toString() -> String {
        var header: [any Node] = []
        if includeGeneratedComment {
            header.append("// Generated code. Modify at your own risk.")
        }
        header.append(contentsOf: annotations)

        let constructorDeclaration = if let rawValuePropertyName, let rawValueType {
            "(\n    val \(rawValuePropertyName): \(rawValueType.declaration),\n)"
        } else {
            ""
        }

        var bodyLines: [any Node] = []
        for (index, item) in cases.enumerated() {
            bodyLines.append(item.declaration.prepad(1).appendingCommaToLastLine())
            if index < cases.count - 1 {
                bodyLines.append(NewLine())
            }
        }
        if !functions.isEmpty {
            bodyLines.append("    ;")
            bodyLines.append(NewLine())
            bodyLines.append(contentsOf: functions.map { $0.prepad(1) as any Node })
        }

        return Block {
            NodeList(header)
            let inheritance = interfaces.isEmpty ? "" : " : \(interfaces.joined(separator: ", "))"
            "enum class \(name)\(constructorDeclaration)\(inheritance) {"
            NodeList(bodyLines)
            "}"
        }
        .toString()
    }
}

private extension String {
    func appendingCommaToLastLine() -> String {
        var lines = components(separatedBy: "\n")
        guard let last = lines.indices.last else {
            return self
        }
        lines[last] += ","
        return lines.joined(separator: "\n")
    }
}
