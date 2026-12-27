import Foundation
import GeneratorModels

package extension ApiTypeSchema {
    var declaredKotlinTypeID: UUID? {
        switch self {
            case let .object(_, _, _, _, _, uuid),
                 let .stringEnum(_, _, _, uuid, _),
                 let .intEnum(_, _, _, uuid),
                 let .dynamicObject(_, _, _, _, _, _, _, uuid, _):
                uuid
            case let .reference(_, _, _, uuid, _):
                uuid
            default:
                nil
        }
    }

    func kotlinTypeDeclaration(mappings: [KotlinTypeMapping]) -> String {
        KotlinTypeEmitter(dataType: self, mappings: mappings).typeName.declaration
    }

    func kotlinTypeImports(mappings: [KotlinTypeMapping]) -> Set<String> {
        KotlinTypeEmitter(dataType: self, mappings: mappings).typeName.imports
    }

    func kotlinDefaultValue(required: Bool, mappings: [KotlinTypeMapping]) -> String? {
        KotlinTypeEmitter(dataType: self, mappings: mappings).defaultValue(required: required)
    }

    var isKotlinPatchableValue: Bool {
        switch self {
            case let .genericReference(typeName, _):
                typeName == "PatchableValue"
            case let .reference(_, _, _, _, dataType):
                dataType?.isKotlinPatchableValue ?? false
            default:
                false
        }
    }

    /// Whether the value is binary data or holds some in lists, maps and generic types. A model that holds binary data
    /// does not count: it codes and compares its own properties.
    var holdsKotlinBinary: Bool {
        switch self {
            case .binary:
                true
            case let .array(type),
                 let .keyedByString(type, _):
                type.holdsKotlinBinary
            case let .genericReference(_, types):
                types.contains(where: \.holdsKotlinBinary)
            case let .reference(_, _, _, _, dataType):
                dataType?.holdsKotlinBinary ?? false
            default:
                false
        }
    }

    /// The serializer of a whole value that holds binary data, and what it imports; nil for any other value, which
    /// `serializer()` describes. For binary data, `serializer()` would write a list of numbers.
    func kotlinBinarySerializer(mappings: [KotlinTypeMapping], runtimePackage: String) -> (expression: String, imports: Set<String>)? {
        guard holdsKotlinBinary else {
            return nil
        }
        func serializer(of type: ApiTypeSchema) -> (expression: String, imports: Set<String>) {
            type.kotlinBinarySerializer(mappings: mappings, runtimePackage: runtimePackage) ?? (
                "serializer<\(type.kotlinTypeDeclaration(mappings: mappings))>()",
                type.kotlinTypeImports(mappings: mappings).union(["kotlinx.serialization.serializer"])
            )
        }
        switch self {
            case .binary:
                return ("ByteArrayBase64Serializer", ["\(runtimePackage).ByteArrayBase64Serializer"])
            case let .array(type):
                let item = serializer(of: type)
                return ("ListSerializer(\(item.expression))", item.imports.union(["kotlinx.serialization.builtins.ListSerializer"]))
            case let .keyedByString(type, isOptional):
                let value = serializer(of: type)
                var imports = value.imports.union(["kotlinx.serialization.builtins.MapSerializer", "kotlinx.serialization.serializer"])
                if isOptional {
                    imports.insert("kotlinx.serialization.builtins.nullable")
                }
                return ("MapSerializer(serializer<String>(), \(value.expression)\(isOptional ? ".nullable" : ""))", imports)
            case let .genericReference(typeName, types):
                let mapping = mappings.mapping(for: typeName)
                let arguments = types.map(serializer(of:))
                return (
                    "\(mapping?.kotlinType ?? typeName.kotlinTypeReferenceName).serializer(\(arguments.map(\.expression).joined(separator: ", ")))",
                    arguments.reduce(Set(mapping?.imports ?? [])) { $0.union($1.imports) }
                )
            case let .reference(_, _, _, _, dataType):
                return dataType?.kotlinBinarySerializer(mappings: mappings, runtimePackage: runtimePackage)
            default:
                return nil
        }
    }
}
