import Foundation
import GeneratorModels

package struct KotlinTypeEmitter {
    package let dataType: ApiTypeSchema
    package let mappings: [KotlinTypeMapping]
    /// The runtime's package when this is the type of a property of a serializable class. Binary data and times in it
    /// are then a `Base64ByteArray` and an `ApiLocalTime`, the runtime's aliases that name their serializers.
    package let serializablePropertyRuntimePackage: String?
    /// Whether `dataType` is what a reference points to, rather than a type written out where it is used.
    private var isReferenced = false

    package init(dataType: ApiTypeSchema, mappings: [KotlinTypeMapping], serializablePropertyRuntimePackage: String? = nil) {
        self.dataType = dataType
        self.mappings = mappings
        self.serializablePropertyRuntimePackage = serializablePropertyRuntimePackage
    }

    private func innerTypeName(_ dataType: ApiTypeSchema) -> KotlinTypeName {
        Self(dataType: dataType, mappings: mappings, serializablePropertyRuntimePackage: serializablePropertyRuntimePackage).typeName
    }

    private func referenced(_ dataType: ApiTypeSchema) -> Self {
        var emitter = Self(dataType: dataType, mappings: mappings, serializablePropertyRuntimePackage: serializablePropertyRuntimePackage)
        emitter.isReferenced = true
        return emitter
    }

    private func contractName(_ typeName: String, id: UUID) -> String {
        let name = typeName.kotlinTypeReferenceName
        return isReferenced ? KotlinContractName.outerReference(name, id: id) : KotlinContractName.reference(name, id: id)
    }

    package var typeDeclaration: String {
        typeName.declaration
    }

    package var typeName: KotlinTypeName {
        switch dataType {
            case .uuid:
                return KotlinTypeName("String")
            case .string:
                return KotlinTypeName("String")
            case .int,
                 .int64:
                return KotlinTypeName("Long")
            case .int32:
                return KotlinTypeName("Int")
            case .int16:
                return KotlinTypeName("Short")
            case .int8:
                return KotlinTypeName("Byte")
            case .uint:
                return KotlinTypeName("UInt")
            case .uint64:
                return KotlinTypeName("ULong")
            case .uint32:
                return KotlinTypeName("UInt")
            case .uint16:
                return KotlinTypeName("UShort")
            case .uint8:
                return KotlinTypeName("UByte")
            case .double:
                return KotlinTypeName("Double")
            case .date:
                return KotlinTypeName("Instant", imports: ["kotlin.time.Instant"])
            case .timelessDate:
                return KotlinTypeName("LocalDate", imports: ["kotlinx.datetime.LocalDate"])
            case .time:
                return serializablePropertyRuntimePackage
                    .map { KotlinTypeName("ApiLocalTime", imports: ["\($0).ApiLocalTime"]) }
                    ?? KotlinTypeName("LocalTime", imports: ["kotlinx.datetime.LocalTime"])
            case .url:
                return KotlinTypeName("String")
            case .bool:
                return KotlinTypeName("Boolean")
            case .binary:
                return serializablePropertyRuntimePackage
                    .map { KotlinTypeName("Base64ByteArray", imports: ["\($0).Base64ByteArray"]) } ?? KotlinTypeName("ByteArray")
            case let .keyedByString(type, isOptional):
                let valueTypeName = innerTypeName(type)
                let valueDeclaration = isOptional ? valueTypeName.nullable.declaration : valueTypeName.declaration
                return KotlinTypeName("Map<String, \(valueDeclaration)>", imports: valueTypeName.imports)
            case let .stringEnum(typeName, _, _, id, _),
                 let .intEnum(typeName, _, _, id),
                 let .object(typeName, _, _, _, _, id),
                 let .dynamicObject(typeName, _, _, _, _, _, _, id, _):
                if let mapping = mappings.mapping(for: typeName) {
                    return KotlinTypeName(mapping.kotlinType, imports: Set(mapping.imports))
                }
                return KotlinTypeName(contractName(typeName, id: id))
            case let .reference(typeName, strict, imports, id, dataType):
                if let dataType {
                    return referenced(dataType).typeName
                }
                if let mapping = mappings.mapping(for: typeName) {
                    return KotlinTypeName(mapping.kotlinType, imports: Set(mapping.imports))
                }
                // A strict reference without a declaration is inside the declaration of a recursive model.
                return strict
                    ? KotlinTypeName(KotlinContractName.outerReference(typeName.kotlinTypeReferenceName, id: id))
                    : KotlinTypeName(typeName.kotlinTypeReferenceName, imports: Set(imports.map(\.name)))
            case let .array(type):
                let itemTypeName = innerTypeName(type)
                return KotlinTypeName("List<\(itemTypeName.declaration)>", imports: itemTypeName.imports)
            case let .genericReference(typeName, types):
                let typeNames = types.map(innerTypeName)
                let genericDeclaration = typeNames.map(\.declaration).joined(separator: ", ")
                let imports = typeNames.reduce(Set<String>()) { $0.union($1.imports) }
                if let mapping = mappings.mapping(forGeneric: typeName) {
                    return KotlinTypeName("\(mapping.kotlinType)<\(genericDeclaration)>", imports: imports.union(mapping.imports))
                }
                return KotlinTypeName("\(typeName.kotlinTypeReferenceName)<\(genericDeclaration)>", imports: imports)
        }
    }

    // swiftlint:disable:next cyclomatic_complexity
    package func defaultValue(required: Bool) -> String? {
        if dataType.isKotlinPatchableValue {
            let patchableTypeName =
                dataType.typeName.flatMap { mappings.mapping(for: $0)?.kotlinType }
                    ?? "PatchableValue"
            return "\(patchableTypeName).Unmodified"
        }

        if !required {
            return "null"
        }

        switch dataType {
            case let .string(initialValue):
                return initialValue?.kotlinStringLiteral
            case let .int(initialValue):
                return initialValue.map(\.kotlinLongLiteral)
            case let .int64(initialValue):
                return initialValue.map(\.kotlinLongLiteral)
            case let .int32(initialValue):
                return initialValue.map { "\($0)" }
            case let .int16(initialValue):
                return initialValue.map { "\($0)" }
            case let .int8(initialValue):
                return initialValue.map { "\($0)" }
            case let .uint(initialValue):
                return initialValue.map { "\($0)u" }
            case let .uint64(initialValue):
                return initialValue.map { "\($0)uL" }
            case let .uint32(initialValue):
                return initialValue.map { "\($0)u" }
            case let .uint16(initialValue):
                return initialValue.map { "\($0)u" }
            case let .uint8(initialValue):
                return initialValue.map { "\($0)u" }
            case let .double(initialValue):
                return initialValue.map { "\($0)" }
            case let .date(initialValue):
                return initialValue.map { value in
                    let milliseconds = Int64((value.timeIntervalSince1970 * 1000).rounded())
                    return "Instant.fromEpochMilliseconds(\(milliseconds)L)"
                }
            case let .url(initialValue):
                return initialValue.map(\.absoluteString.kotlinStringLiteral)
            case let .bool(initialValue):
                return String(describing: initialValue)
            case let .stringEnum(typeName, values, initialValue, id, _):
                guard mappings.mapping(for: typeName) == nil,
                      let initialValue,
                      let selectedCase = values.first(where: { $0.name == initialValue }) else {
                    return nil
                }
                return "\(contractName(typeName, id: id)).\(selectedCase.name.kotlinEnumCaseName)"
            case let .intEnum(typeName, values, initialValue, id):
                guard mappings.mapping(for: typeName) == nil,
                      let initialValue,
                      let selectedCase = values.first(where: { $0.rawValue == initialValue }) else {
                    return nil
                }
                let caseName = selectedCase.name?.isEmpty == false
                    ? selectedCase.name?.kotlinEnumCaseName
                    : selectedCase.rawValue.kotlinEnumCaseName
                return caseName.map { "\(contractName(typeName, id: id)).\($0)" }
            case let .reference(typeName, _, _, _, dataType):
                guard mappings.mapping(for: typeName) == nil else {
                    return nil
                }
                return dataType.flatMap { referenced($0).defaultValue(required: required) }
            default:
                return nil
        }
    }
}
