import Foundation

public extension ApiPackage {
    /// Removes backend-only operations and models reachable exclusively from them.
    /// Independently declared models and dependencies shared with client operations remain.
    var clientAudiencePackage: ApiPackage {
        removingOperations { $0.audience == .backendOnly }
    }
}

extension ApiPackage {
    /// Removes the matching operations and models reachable exclusively from them.
    /// Independently declared models and dependencies shared with kept operations remain.
    func removingOperations(where isRemoved: (ApiOperation) -> Bool) -> ApiPackage {
        let allModules = modules + referencedModules
        let operations = allModules.flatMap(\.definitions).flatMap(\.operations)
        guard operations.contains(where: isRemoved) else {
            return self
        }
        let declarations = references + commonReferences + allModules.flatMap { module in
            module.references + module.definitions.flatMap(\.referencedTypes)
        }
        let catalog = Dictionary(declarations.compactMap { type in type.uuid.map { ($0, type) } }, uniquingKeysWith: { first, _ in first })
        let removedDefinitions = allModules.flatMap(\.definitions).filter { !$0.operations.isEmpty && $0.operations.allSatisfy(isRemoved) }
        let removedTypes = audienceTypeIDs(operations.filter(isRemoved).flatMap(\.audienceDataTypes) + removedDefinitions.flatMap(\.referencedTypes), catalog: catalog)
        let standalone = declarations.filter { type in type.uuid.map { !removedTypes.contains($0) } ?? true }
        let keptTypes = audienceTypeIDs(operations.filter { !isRemoved($0) }.flatMap(\.audienceDataTypes) + standalone, catalog: catalog)
        let excluded = removedTypes.subtracting(keptTypes)
        func keep(_ type: ApiTypeSchema) -> Bool {
            type.uuid.map { !excluded.contains($0) } ?? true
        }
        func project(_ module: ApiModule) -> ApiModule? {
            let definitions = module.definitions.compactMap { definition -> ApiService? in
                if !definition.operations.isEmpty && definition.operations.allSatisfy(isRemoved) {
                    return nil
                }
                let visible = definition.operations.filter { !isRemoved($0) }
                let types = definition.referencedTypes.filter(keep)
                guard !visible.isEmpty || !types.isEmpty else {
                    return nil
                }
                return ApiService(name: definition.name, operations: visible, references: types)
            }
            var existingIDs = Set((references + commonReferences + module.references + definitions.flatMap(\.referencedTypes)).compactMap(\.uuid))
            let promoted = module.definitions.filter { !$0.operations.isEmpty && $0.operations.allSatisfy(isRemoved) }
                .flatMap(\.referencedTypes).filter { type in
                    guard keep(type) else {
                        return false
                    }
                    return type.uuid.map { existingIDs.insert($0).inserted } ?? true
                }
            let types = module.references.filter(keep) + promoted
            guard !definitions.isEmpty || !types.isEmpty else {
                return nil
            }
            return ApiModule(name: module.name, definitions: definitions, references: types)
        }
        return ApiPackage(
            name: name,
            targetDirUrl: targetDirUrl,
            modules: modules.compactMap(project),
            referencedModules: referencedModules.compactMap(project),
            references: references.filter(keep),
            commonReferences: commonReferences.filter(keep),
            imports: imports,
            generateApiModules: generateApiModules,
        )
    }
}

private extension ApiOperation {
    var audienceDataTypes: [ApiTypeSchema] {
        [request.dataType].compactMap(\.self)
            + response.dataTypes
            + successResponses.flatMap(\.response.dataTypes)
            + publicErrors.flatMap(\.response.dataTypes)
            + parameters.compactMap { parameter in
                switch parameter.dataType {
                    case let .stringEnumValue(type, _),
                         let .stringEnumArray(type, _),
                         let .intEnumValue(type, _),
                         let .intEnumArray(type, _): type
                    default: nil
                }
            }
    }
}

private func audienceTypeIDs(_ roots: [ApiTypeSchema], catalog: [UUID: ApiTypeSchema]) -> Set<UUID> {
    var visited: Set<UUID> = []
    func visit(_ type: ApiTypeSchema) {
        if let id = type.uuid, !visited.insert(id).inserted {
            return
        }
        switch type {
            case let .reference(_, _, _, id, embedded):
                if let definition = embedded ?? catalog[id] {
                    visit(definition)
                } else {
                    visited.insert(id)
                }
            case let .object(_, properties, _, _, _, _):
                properties.forEach { visit($0.dataType) }
            case let .dynamicObject(_, _, _, _, types, _, _, _, properties):
                types.forEach { visit($0.objectType) }
                properties.forEach { visit($0.dataType) }
            case let .array(element),
                 let .keyedByString(element, _):
                visit(element)
            case let .genericReference(_, arguments):
                arguments.forEach(visit)
            default: break
        }
    }
    roots.forEach(visit)
    return visited
}
