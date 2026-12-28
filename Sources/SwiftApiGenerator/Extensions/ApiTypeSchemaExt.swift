import Foundation
import GeneratorModels

extension [ApiTypeSchema] {
    var hasDuplicates: Bool {
        let uuids = compactMap(\.uuid)
        let uuidSet = Set(uuids)
        if uuidSet.count != uuids.count {
            return true
        }
        return false
    }

    var hasDuplicateDeclarations: Bool {
        let declarationName = compactMap(\.declaredSwiftTypeDeclaration)
        let declarationNameSet = Set(declarationName)
        if declarationNameSet.count != declarationName.count {
            return true
        }
        return false
    }
}

extension ApiTypeSchema {
    var allImports: [ApiImport] {
        var seen = Set<UUID>()
        return allImports(seen: &seen)
    }

    private func allImports(seen: inout Set<UUID>) -> [ApiImport] {
        if let uuid = uuid ?? referenceUUID,
           !seen.insert(uuid).inserted {
            return imports
        }

        return switch self {
            case let .object(_, properties, _, imports, _, _):
                imports + properties.flatMap { $0.dataType.allImports(seen: &seen) }
            case let .dynamicObject(_, _, _, _, objectTypes, _, imports, _, extraProperties):
                imports
                    + objectTypes.flatMap { $0.objectType.allImports(seen: &seen) }
                    + extraProperties.flatMap { $0.dataType.allImports(seen: &seen) }
            case let .reference(_, _, imports, _, dataType):
                imports + (dataType?.allImports(seen: &seen) ?? [])
            case let .keyedByString(type, _),
                 let .array(type):
                type.allImports(seen: &seen)
            case let .genericReference(_, types):
                types.flatMap { $0.allImports(seen: &seen) }
            default:
                []
        }
    }

    var declaredSwiftTypeDeclaration: String? {
        switch self {
            case .object,
                 .stringEnum,
                 .intEnum,
                 .dynamicObject:
                ApiTypeSchemaGenerator(dataType: self).swiftTypeDeclaration
            case let .array(type),
                 let .keyedByString(type, _):
                type.declaredSwiftTypeDeclaration
            case let .reference(_, _, _, _, dataType):
                dataType?.declaredSwiftTypeDeclaration ?? ApiTypeSchemaGenerator(dataType: self).swiftTypeDeclaration
            default:
                nil
        }
    }

    var isSwiftPatchableValue: Bool {
        if case .genericReference("PatchableValue", _) = self {
            true
        } else {
            false
        }
    }

    package var isSwiftSendable: Bool {
        swiftClassModelName == nil
    }

    /// The first class model in the type that is not `Sendable`, which the type then is not either.
    package var swiftClassModelName: String? {
        var seen = Set<UUID>()
        return swiftClassModelName(seen: &seen)
    }

    private func swiftClassModelName(seen: inout Set<UUID>) -> String? {
        if let uuid,
           !seen.insert(uuid).inserted {
            return nil
        }

        let children: [ApiTypeSchema]
        switch self {
            case let .keyedByString(type, _),
                 let .array(type):
                children = [type]
            case let .object(typeName, properties, protocols, _, isValueType, _):
                guard isValueType || protocols.contains("@unchecked Sendable") else {
                    return typeName
                }
                children = properties.map(\.dataType)
            case let .dynamicObject(_, _, _, _, objectTypes, _, _, _, extraProperties):
                children = objectTypes.map(\.objectType) + extraProperties.map(\.dataType)
            case let .reference(_, _, _, _, dataType):
                children = dataType.map { [$0] } ?? []
            case let .genericReference(_, types):
                children = types
            default:
                children = []
        }
        for child in children {
            if let name = child.swiftClassModelName(seen: &seen) {
                return name
            }
        }
        return nil
    }
}
