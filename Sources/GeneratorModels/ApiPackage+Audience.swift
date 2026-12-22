import Foundation

public extension ApiPackage {
    /// Removes backend-only operations and models reachable exclusively from them.
    /// Independently declared models and dependencies shared with client operations remain.
    var clientAudiencePackage: ApiPackage {
        removingOperations { $0.audience == .backendOnly }
    }

    /// Removes internal modules, internal operations and models reachable exclusively from them, for the OpenAPI target.
    /// Models shared with public operations remain.
    var documentedPackage: ApiPackage {
        removingOperations(where: \.isInternal, removingModules: \.isInternal)
    }

    /// Throws when the OpenAPI document would describe a data type declared only by an internal module:
    /// a public operation, or a public data type the document keeps, refers to it.
    func validateInternalReferences() throws {
        let allModules = modules + referencedModules
        let publicTypeIDs = Set((references + commonReferences + allModules.filter { !$0.isInternal }.flatMap(\.declaredTypes)).compactMap(\.uuid))
        let internalTypes = allModules.filter(\.isInternal).flatMap { module in
            module.declaredTypes.compactMap { type in
                type.uuid.flatMap { publicTypeIDs.contains($0) ? nil : (id: $0, name: type.typeName ?? "\($0)", module: module.name) }
            }
        }
        guard !internalTypes.isEmpty else {
            return
        }
        let catalog = typeCatalog(declaredTypes)
        func requirePublic(_ roots: [ApiTypeSchema], of user: @autoclosure () -> String) throws {
            let reached = reachableTypeIDs(roots, catalog: catalog)
            if let type = internalTypes.first(where: { reached.contains($0.id) }) {
                throw ApiValidationError.failed("\(user()) refers to \(type.name), defined in internal module \(type.module)")
            }
        }
        let documented = documentedPackage
        for module in documented.modules + documented.referencedModules {
            for definition in module.definitions {
                for operation in definition.operations {
                    try requirePublic(operation.rootDataTypes, of: "Public operation \(module.name).\(definition.name).\(operation.name)")
                }
            }
        }
        for type in documented.declaredTypes {
            try requirePublic([type], of: "Public type \(type.typeName ?? "\(type)")")
        }
    }
}

extension ApiPackage {
    /// Removes the matching operations and models reachable exclusively from them.
    /// Independently declared models and dependencies shared with kept operations remain.
    /// A removed module goes with all its operations, and the models it declares count as reachable from them.
    func removingOperations(where isRemoved: (ApiOperation) -> Bool, removingModules isModuleRemoved: (ApiModule) -> Bool = { _ in false }) -> ApiPackage {
        let allModules = modules + referencedModules
        let operations = allModules.flatMap(\.definitions).flatMap(\.operations)
        let removedModules = allModules.filter(isModuleRemoved)
        guard operations.contains(where: isRemoved) || !removedModules.isEmpty else {
            return self
        }
        let declarations = declaredTypes
        let catalog = typeCatalog(declarations)
        let removedDefinitions = allModules.flatMap(\.definitions).filter { !$0.operations.isEmpty && $0.operations.allSatisfy(isRemoved) }
        let removedModuleTypes = removedModules.flatMap(\.declaredTypes)
        let removedTypes = reachableTypeIDs(
            operations.filter(isRemoved).flatMap(\.rootDataTypes) + removedDefinitions.flatMap(\.referencedTypes) + removedModuleTypes,
            catalog: catalog,
        )
        let standalone = declarations.filter { type in type.uuid.map { !removedTypes.contains($0) } ?? true }
        let keptTypes = reachableTypeIDs(operations.filter { !isRemoved($0) }.flatMap(\.rootDataTypes) + standalone, catalog: catalog)
        let excluded = removedTypes.subtracting(keptTypes)
        func keep(_ type: ApiTypeSchema) -> Bool {
            type.uuid.map { !excluded.contains($0) } ?? true
        }
        func project(_ module: ApiModule) -> ApiModule? {
            if isModuleRemoved(module) {
                return nil
            }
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
            return ApiModule(name: module.name, definitions: definitions, references: types, isInternal: module.isInternal)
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

private extension ApiPackage {
    /// The data types the package, its modules and its referenced modules declare.
    var declaredTypes: [ApiTypeSchema] {
        references + commonReferences + (modules + referencedModules).flatMap(\.declaredTypes)
    }
}

private func typeCatalog(_ declarations: [ApiTypeSchema]) -> [UUID: ApiTypeSchema] {
    Dictionary(declarations.compactMap { type in type.uuid.map { ($0, type) } }, uniquingKeysWith: { first, _ in first })
}

extension ApiOperation {
    /// The data types its parameters, bodies and messages use.
    var rootDataTypes: [ApiTypeSchema] {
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

private func reachableTypeIDs(_ roots: [ApiTypeSchema], catalog: [UUID: ApiTypeSchema]) -> Set<UUID> {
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
