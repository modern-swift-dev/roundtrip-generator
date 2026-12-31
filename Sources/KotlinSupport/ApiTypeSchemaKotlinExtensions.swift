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

    /// The name of a type that generated classes would confuse with their companion object: inside a class, `Companion`
    /// always means that one.
    var kotlinCompanionTypeName: String? {
        switch self {
            case let .object(typeName, _, _, _, _, _),
                 let .stringEnum(typeName, _, _, _, _),
                 let .intEnum(typeName, _, _, _),
                 let .dynamicObject(typeName, _, _, _, _, _, _, _, _):
                typeName.kotlinTypeName == "Companion" ? typeName : nil
            default:
                nil
        }
    }

    /// Whether the value is binary data or holds some in lists, maps and generic types. A model that holds binary data
    /// does not count: it compares its own properties.
    var holdsKotlinBinary: Bool {
        holdsKotlinValue {
            if case .binary = $0 {
                true
            } else {
                false
            }
        }
    }

    /// Whether the value itself, or a value it holds in lists, maps and generic types, matches.
    private func holdsKotlinValue(where matches: (ApiTypeSchema) -> Bool) -> Bool {
        switch self {
            case let .array(type),
                 let .keyedByString(type, _):
                type.holdsKotlinValue(where: matches)
            case let .genericReference(_, types):
                types.contains { $0.holdsKotlinValue(where: matches) }
            case let .reference(_, _, _, _, dataType):
                dataType?.holdsKotlinValue(where: matches) ?? false
            default:
                matches(self)
        }
    }

    /// The serializer of a whole value that is or holds binary data or times, and what it imports; nil for any other
    /// value, which `serializer()` describes. `serializer()` would write a list of numbers, and times without seconds.
    func kotlinExplicitSerializer(mappings: [KotlinTypeMapping], runtimePackage: String) -> (expression: String, imports: Set<String>)? {
        guard holdsKotlinValue(where: {
            switch $0 {
                case .binary,
                     .time:
                    true
                default:
                    false
            }
        }) else {
            return nil
        }
        func serializer(of type: ApiTypeSchema) -> (expression: String, imports: Set<String>) {
            type.kotlinExplicitSerializer(mappings: mappings, runtimePackage: runtimePackage) ?? (
                "serializer<\(type.kotlinTypeDeclaration(mappings: mappings))>()",
                type.kotlinTypeImports(mappings: mappings).union(["kotlinx.serialization.serializer"])
            )
        }
        switch self {
            case .binary:
                return ("ByteArrayBase64Serializer", ["\(runtimePackage).ByteArrayBase64Serializer"])
            case .time:
                return ("LocalTimeSerializer", ["\(runtimePackage).LocalTimeSerializer"])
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
                let mapping = mappings.mapping(forGeneric: typeName)
                let arguments = types.map(serializer(of:))
                return (
                    "\(mapping?.kotlinType ?? typeName.kotlinTypeReferenceName).serializer(\(arguments.map(\.expression).joined(separator: ", ")))",
                    arguments.reduce(Set(mapping?.imports ?? [])) { $0.union($1.imports) }
                )
            case let .reference(_, _, _, _, dataType):
                return dataType?.kotlinExplicitSerializer(mappings: mappings, runtimePackage: runtimePackage)
            default:
                return nil
        }
    }
}
