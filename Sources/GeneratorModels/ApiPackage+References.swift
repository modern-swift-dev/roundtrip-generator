import Foundation

/// The types a contract declares, to find the declaration of a reference that does not carry it.
///
/// `ApiPackage` puts the declaration into each of its references when it is created, so generators find it there. A type
/// that leads back to itself would never end: inside its own declaration, each type of such a cycle is written out once.
/// Its other references have no declaration, but are strict and have its identifier.
struct ApiDeclarationCatalog {
    private let typesByID: [UUID: ApiTypeSchema]
    /// Nil for a name that several types have.
    private let idsByName: [String: UUID?]
    /// The types each type leads back to itself through, with the type itself. Only for types that do.
    private var cyclesByID: [UUID: Set<UUID>] = [:]

    init(_ declarations: [UUID: ApiTypeSchema]) {
        typesByID = declarations
        idsByName = Dictionary(
            typesByID.compactMap { id, type -> (String, UUID?)? in type.typeName.map { ($0, id) } },
            uniquingKeysWith: { _, _ in nil },
        )
        cyclesByID = findCycles()
    }

    /// The declaration of a reference: the type with its identifier, or for a reference without a declaration of its own
    /// the only type with its name.
    func declaration(of reference: ApiTypeSchema) -> ApiTypeSchema? {
        guard case let .reference(typeName, strict, _, id, embedded) = reference else {
            return nil
        }
        if let type = typesByID[id] {
            return type
        }
        guard strict, embedded == nil, case let id?? = idsByName[typeName] else {
            return nil
        }
        return typesByID[id]
    }

    /// Whether some type has this name.
    func declares(name: String) -> Bool {
        idsByName[name] != nil
    }

    // MARK: Cycles

    var recursiveTypeIDs: Set<UUID> {
        Set(cyclesByID.keys)
    }

    private func findCycles() -> [UUID: Set<UUID>] {
        var search = CycleSearch(references: typesByID.mapValues { type in
            type.references.compactMap { declaration(of: $0)?.uuid }
        })
        return search.run()
    }

    // MARK: Writing declarations out

    /// The package's types with the declaration in each reference.
    func resolver() -> Resolver {
        Resolver(catalog: self)
    }

    struct Resolver {
        fileprivate let catalog: ApiDeclarationCatalog
        /// The declarations that were written out before, with those of their own references.
        private var resolvedTypes: [UUID: ApiTypeSchema] = [:]

        fileprivate init(catalog: ApiDeclarationCatalog) {
            self.catalog = catalog
        }

        /// Returns `type` with the declaration in each of its references.
        mutating func resolve(_ type: ApiTypeSchema) -> ApiTypeSchema {
            let cycle = type.uuid.flatMap { catalog.cyclesByID[$0] } ?? []
            var written = Set([type.uuid].compactMap(\.self))
            return type.mapReferences { reference in
                guard let declaration = catalog.declaration(of: reference), let id = declaration.uuid else {
                    return reference
                }
                let isWritten = cycle.contains(id) && written.contains(id)
                let resolved = isWritten
                    ? writeOut(declaration, cycle: cycle, written: &written, includesCycle: false)
                    : writeOut(id, declaration, cycle: cycle, written: &written)
                return reference.with(resolved, id: id)
            }
        }

        private mutating func writeOut(_ id: UUID, _ declaration: ApiTypeSchema, cycle: Set<UUID>, written: inout Set<UUID>) -> ApiTypeSchema {
            if cycle.contains(id) {
                written.insert(id)
                return writeOut(declaration, cycle: cycle, written: &written, includesCycle: true)
            }
            if let type = resolvedTypes[id] {
                return type
            }
            let type = resolve(declaration)
            resolvedTypes[id] = type
            return type
        }

        private mutating func writeOut(_ declaration: ApiTypeSchema, cycle: Set<UUID>, written: inout Set<UUID>, includesCycle: Bool) -> ApiTypeSchema {
            declaration.mapReferences { reference in
                guard let type = catalog.declaration(of: reference), let id = type.uuid else {
                    return reference
                }
                guard !cycle.contains(id) || includesCycle && !written.contains(id) else {
                    return reference.with(nil, id: id)
                }
                return reference.with(writeOut(id, type, cycle: cycle, written: &written), id: id)
            }
        }
    }
}

/// Tarjan's search for the types that lead back to themselves.
private struct CycleSearch {
    let references: [UUID: [UUID]]
    private var order: [UUID: Int] = [:]
    /// The earliest type, by `order`, that each type leads to.
    private var earliest: [UUID: Int] = [:]
    private var path: [UUID] = []
    private var cycles: [UUID: Set<UUID>] = [:]

    init(references: [UUID: [UUID]]) {
        self.references = references
    }

    mutating func run() -> [UUID: Set<UUID>] {
        for id in references.keys where order[id] == nil {
            visit(id)
        }
        return cycles
    }

    private mutating func visit(_ id: UUID) {
        let index = order.count
        order[id] = index
        var first = index
        let start = path.count
        path.append(id)
        earliest[id] = index
        for next in references[id] ?? [] {
            if order[next] == nil {
                visit(next)
            }
            // Types that left the path belong to a finished cycle.
            if let value = earliest[next] {
                first = min(first, value)
            }
        }
        earliest[id] = first
        guard first == index else {
            return
        }
        let cycle = Set(path[start...])
        path.removeSubrange(start...)
        for member in cycle {
            earliest[member] = nil
            if cycle.count > 1 || references[id]?.contains(id) == true {
                cycles[member] = cycle
            }
        }
    }
}

// MARK: References

extension ApiPackage {
    /// Puts the declaration into each reference.
    mutating func resolveReferences() {
        var resolver = ApiDeclarationCatalog(declarationsByID).resolver()
        func resolve(_ types: [ApiTypeSchema]) -> [ApiTypeSchema] {
            types.map { resolver.resolve($0) }
        }
        references = resolve(references)
        commonReferences = resolve(commonReferences)
        modules = modules.map { $0.mapTypes { resolver.resolve($0) } }
        referencedModules = referencedModules.map { $0.mapTypes { resolver.resolve($0) } }
    }
}

package extension ApiPackage {
    /// The declared types by identifier, each with the declaration in all of its references.
    var declarationsByID: [UUID: ApiTypeSchema] {
        let types = declaredTypes + (modules + referencedModules).flatMap(\.definitions).flatMap(\.operations).flatMap(\.rootDataTypes)
        return Dictionary(types.flatMap(\.withInlineTypes).compactMap { type in type.uuid.map { ($0, type) } }, uniquingKeysWith: { first, _ in first })
    }

    /// The names of the declared types.
    var modelNames: Set<String> {
        Set(declarationsByID.values.compactMap(\.typeName))
    }

    /// The declared types that lead back to themselves, directly or through others.
    var recursiveTypeIDs: Set<UUID> {
        ApiDeclarationCatalog(declarationsByID).recursiveTypeIDs
    }
}

package extension ApiTypeSchema {
    /// The declarations this type leads to by identifier. In one of them a reference can miss its declaration, which is then
    /// among the others.
    var reachableDeclarations: [UUID: ApiTypeSchema] {
        var declarations: [UUID: ApiTypeSchema] = [:]
        func visit(_ type: ApiTypeSchema) {
            for type in type.withInlineTypes {
                if let id = type.uuid {
                    declarations[id] = declarations[id] ?? type
                }
            }
            for case let .reference(_, _, _, id, declaration?) in type.references where declarations[id] == nil {
                visit(declaration)
            }
        }
        visit(self)
        return declarations
    }
}

extension ApiModule {
    func mapTypes(_ transform: (ApiTypeSchema) -> ApiTypeSchema) -> ApiModule {
        ApiModule(
            name: name,
            definitions: definitions.map { definition in
                ApiService(
                    name: definition.name,
                    operations: definition.operations.map { $0.mapTypes(transform) },
                    references: definition.referencedTypes.map(transform),
                )
            },
            references: references.map(transform),
            isInternal: isInternal,
        )
    }
}

private extension ApiOperation {
    func mapTypes(_ transform: (ApiTypeSchema) -> ApiTypeSchema) -> ApiOperation {
        var operation = self
        operation.parameters = parameters.map { parameter in
            var parameter = parameter
            parameter.dataType = switch parameter.dataType {
                case let .stringEnumValue(type, value): .stringEnumValue(type: transform(type), defaultValue: value)
                case let .stringEnumArray(type, values): .stringEnumArray(type: transform(type), defaultValues: values)
                case let .intEnumValue(type, value): .intEnumValue(type: transform(type), defaultValue: value)
                case let .intEnumArray(type, values): .intEnumArray(type: transform(type), defaultValues: values)
                default: parameter.dataType
            }
            return parameter
        }
        if case let .json(type?) = request {
            operation.request = .json(transform(type))
        }
        operation.response = response.mapTypes(transform)
        operation.successResponses = successResponses.map { success in
            ApiSuccessResponse(status: success.status, response: success.response.mapTypes(transform), requiredHeaders: success.requiredHeaders)
        }
        operation.publicErrors = publicErrors.map { ApiPublicError(status: $0.status, response: $0.response.mapTypes(transform)) }
        return operation
    }
}

private extension ApiResponseBody {
    func mapTypes(_ transform: (ApiTypeSchema) -> ApiTypeSchema) -> ApiResponseBody {
        func map(_ messages: [ApiChannelMessage]) -> [ApiChannelMessage] {
            messages.map { ApiChannelMessage($0.rawName, $0.dataType.map(transform), propertyName: $0.propertyName) }
        }
        return switch self {
            case let .json(type):
                .json(type.map(transform))
            case let .eventStream(stream):
                .eventStream(resumable: stream.resumable, events: stream.events.map {
                    ApiStreamEvent($0.rawName, $0.dataType.map(transform), propertyName: $0.propertyName)
                })
            case let .messageChannel(channel):
                .messageChannel(ApiMessageChannel(clientMessages: map(channel.clientMessages), serverMessages: map(channel.serverMessages)))
            case .none,
                 .binary:
                self
        }
    }
}

package extension ApiTypeSchema {
    /// The type and those declared inline in it, at any depth.
    var withInlineTypes: [ApiTypeSchema] {
        inlineDeclarations.flatMap { type in [type] + type.nestedDeclarations.flatMap(\.withInlineTypes) }
    }

    /// The references written in this type, without those of the declarations they carry.
    var references: [ApiTypeSchema] {
        var references: [ApiTypeSchema] = []
        _ = mapReferences {
            references.append($0)
            return $0
        }
        return references
    }

    internal func mapReferences(_ transform: (ApiTypeSchema) -> ApiTypeSchema) -> ApiTypeSchema {
        func map(_ properties: [ApiModelProperty]) -> [ApiModelProperty] {
            properties.map { property in
                var property = property
                property.dataType = property.dataType.mapReferences(transform)
                return property
            }
        }
        switch self {
            case .reference:
                return transform(self)
            case let .array(type):
                return .array(type.mapReferences(transform))
            case let .keyedByString(type, isOptional):
                return .keyedByString(type.mapReferences(transform), isOptional: isOptional)
            case let .genericReference(typeName, types):
                return .genericReference(typeName: typeName, genericTypes: types.map { $0.mapReferences(transform) })
            case let .object(typeName, properties, protocols, imports, isValueType, uuid):
                return .object(typeName: typeName, properties: map(properties), protocols: protocols, imports: imports, isValueType: isValueType, uuid: uuid)
            case let .dynamicObject(typeName, typeProperty, dataProperty, alternateDataProperty, objectTypes, supportGarbage, imports, uuid, extraProperties):
                return .dynamicObject(
                    typeName: typeName,
                    objectTypePropertyName: typeProperty,
                    objectDataPropertyName: dataProperty,
                    alternateObjectDataPropertyName: alternateDataProperty,
                    objectTypes: objectTypes.map { ($0.objectTypeName, $0.objectTypeRawName, $0.objectType.mapReferences(transform)) },
                    supportGarbage: supportGarbage,
                    imports: imports,
                    uuid: uuid,
                    extraProperties: map(extraProperties),
                )
            default:
                return self
        }
    }

    /// The reference to the declared type with this identifier.
    fileprivate func with(_ declaration: ApiTypeSchema?, id: UUID) -> ApiTypeSchema {
        guard case let .reference(typeName, _, imports, _, _) = self else {
            return self
        }
        return .reference(typeName: typeName, imports: imports, uuid: id, dataType: declaration)
    }
}
