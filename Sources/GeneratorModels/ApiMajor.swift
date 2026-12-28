import Foundation

/// A major version of an API, served under its own path prefix such as `/api/v1`.
///
/// A breaking change starts the next major while the previous major keeps being served next to it.
/// Operations declare their majors with ``ApiOperation/versioned(_:)``; operations without majors are unversioned.
public struct ApiMajor: Hashable, Comparable, Sendable {
    /// The major number. Ex: `1` for `v1`
    public let number: Int

    /// - parameter number: The major number, starting at `1`.
    public init(_ number: Int) {
        precondition(number > 0, "API major numbers start at 1")
        self.number = number
    }

    /// The first major, `v1`.
    public static let v1 = ApiMajor(1)
    /// The second major, `v2`.
    public static let v2 = ApiMajor(2)
    /// The third major, `v3`.
    public static let v3 = ApiMajor(3)

    /// Orders majors by number.
    public static func < (lhs: ApiMajor, rhs: ApiMajor) -> Bool {
        lhs.number < rhs.number
    }
}

public extension ApiOperation {
    /// Returns a copy served by the given API majors only.
    ///
    /// An operation shared by several majors keeps one declaration and one set of types.
    /// An operation changed incompatibly declares one operation per major instead.
    /// Marking an operation again replaces its majors.
    func versioned(_ majors: ApiMajor...) -> ApiOperation {
        with(\.majors, Set(majors))
    }
}

public extension ApiPackage {
    /// The API majors declared by this package's operations, in ascending order.
    var majors: [ApiMajor] {
        Set(modules.flatMap(\.definitions).flatMap(\.operations).flatMap(\.majors)).sorted()
    }

    /// Returns the contract of one API major, for a client or an OpenAPI description of that major.
    ///
    /// The major's operations move under `"\(pathPrefix)/v\(number)"`, unversioned operations keep their path,
    /// and operations and types only other majors use are removed. Absolute and runtime paths are not prefixed.
    ///
    /// - parameter major: The API major to keep.
    /// - parameter pathPrefix: The path before the major segment. Ex: `/api` serves `v1` under `/api/v1`. Slashes around it
    ///   make no difference.
    func major(_ major: ApiMajor, pathPrefix: String = "/api") -> ApiPackage {
        removingOperations { !$0.majors.isEmpty && !$0.majors.contains(major) }
            .resolvingMajor(major, pathPrefix: pathPrefix)
    }

    /// Returns one contract serving every API major side by side, for a server.
    ///
    /// Unversioned operations stay in their module. Each major's operations move into a copy of their module named
    /// after the major, such as `V1Catalog` and `V2Catalog`, under `"\(pathPrefix)/v\(number)"`.
    /// Each copy keeps the types only its major uses. A type several majors use moves to the package references,
    /// visible to every module, so its generated name outlives any major. When the package would then have several types
    /// with that name, the type stays in its module or service instead, in a module with the original name.
    /// Types of the package with one name move into a module named after the major, such as `V1`, when only that major
    /// uses them. That is also the name of the copy of a module without a name, which then has them. Absolute and runtime paths are not prefixed.
    ///
    /// - parameter pathPrefix: The path before the major segment. Ex: `/api` serves `v1` under `/api/v1`. Slashes around it
    ///   make no difference.
    func allMajors(pathPrefix: String = "/api") -> ApiPackage {
        let majors = majors
        guard !majors.isEmpty else {
            return self
        }
        let unversioned = removingOperations { !$0.majors.isEmpty }
        let versioned = majors.map { major in
            (major: major, package: removingOperations { !$0.majors.contains(major) }.resolvingMajor(major, pathPrefix: pathPrefix))
        }
        let copies = versioned.flatMap { major, package in
            package.modules
                .filter { module in module.definitions.contains { !$0.operations.isEmpty } }
                .map { (major: major, module: $0) }
        }
        let declarers: [(scope: MajorScope, module: ApiModule)] = unversioned.modules.map { (.unversioned, $0) }
            + copies.map { (.major($0.major), $0.module) }
        var scopesByType: [UUID: Set<MajorScope>] = [:]
        for declarer in declarers {
            for id in declarer.module.declaredTypes.compactMap(\.uuid) {
                scopesByType[id, default: []].insert(declarer.scope)
            }
        }
        let shared = Set(scopesByType.filter { $0.value.count > 1 }.keys)

        let ownTypes = typesOfOneMajor(projections: [(.unversioned, unversioned)] + versioned.map { (.major($0.major), $0.package) })
        let ownTypeIDs = Set(ownTypes.values.joined().compactMap(\.uuid))
        let packageTypes = references.filter { $0.uuid.map { !ownTypeIDs.contains($0) } ?? true }

        var declared = Set(packageTypes.compactMap(\.uuid))
        let candidates = declarers.flatMap(\.module.declaredTypes).filter { type in
            type.uuid.map { shared.contains($0) && declared.insert($0).inserted } ?? false
        }
        let repeatedNames = (packageTypes + commonReferences + candidates).repeatedTypeNames
        let moved = candidates.filter { !$0.hasName(in: repeatedNames) }
        let scoped = candidates.filter { $0.hasName(in: repeatedNames) }

        return ApiPackage(
            name: name,
            targetDirUrl: targetDirUrl,
            modules: modules(of: unversioned, without: shared, keeping: Set(scoped.compactMap(\.uuid)))
                + majors.filter { major in !copies.contains { $0.major == major && $0.module.name.isEmpty } }
                .compactMap { major in ownTypes[major].map { ApiModule(name: major.moduleName, definitions: [], references: $0) } }
                + copies.map { major, module in
                    let types = module.name.isEmpty ? ownTypes[major] ?? [] : []
                    return module.with(name: "\(major.moduleName)\(module.name)", removing: shared, adding: types)
                },
            referencedModules: referencedModules,
            references: packageTypes + moved,
            commonReferences: commonReferences,
            imports: imports,
            generateApiModules: generateApiModules,
        )
    }

    /// Throws when operations still belong to API majors, because generated code would not know their paths.
    func requireResolvedMajors() throws {
        let pending = modules.flatMap { module in
            module.definitions.flatMap { definition in
                definition.operations.filter { !$0.majors.isEmpty }.map { "\(module.name).\(definition.name).\($0.name)" }
            }
        }
        guard !pending.isEmpty else {
            return
        }
        var seen: Set<String> = []
        let names = pending.filter { seen.insert($0).inserted }.joined(separator: ", ")
        throw ApiValidationError.failed(
            "Operations \(names) belong to API majors; generate each major from package.major(_:), or every major from package.allMajors()",
        )
    }
}

/// Which operations a module copy holds: the unversioned ones or one major's.
private enum MajorScope: Hashable {
    case unversioned
    case major(ApiMajor)
}

private extension ApiMajor {
    /// Starts the names of the modules that `allMajors` makes for this major.
    var moduleName: String {
        "V\(number)"
    }
}

private extension [ApiTypeSchema] {
    /// The names that different types have, as `namingKey`.
    var repeatedTypeNames: Set<String> {
        let ids = Dictionary(grouping: self) { $0.typeName?.namingKey }.mapValues { Set($0.compactMap(\.uuid)) }
        return Set(ids.filter { $0.value.count > 1 }.keys.compactMap(\.self))
    }
}

private extension ApiTypeSchema {
    func hasName(in names: Set<String>) -> Bool {
        typeName.map { names.contains($0.namingKey) } ?? false
    }

    func isIn(_ ids: Set<UUID>) -> Bool {
        uuid.map(ids.contains) ?? false
    }
}

private extension ApiModule {
    func with(name: String, removing types: Set<UUID>, adding added: [ApiTypeSchema] = []) -> ApiModule {
        ApiModule(
            name: name,
            definitions: definitions.map { definition in
                ApiService(name: definition.name, operations: definition.operations, references: definition.referencedTypes.filter { !$0.isIn(types) })
            },
            references: references.filter { !$0.isIn(types) } + added,
            isInternal: isInternal,
        )
    }
}

private extension ApiPackage {
    /// The types of the package that only one major uses and that share their name with another one, by major.
    ///
    /// - parameter projections: The package with only the operations of each scope. It keeps the types they use.
    func typesOfOneMajor(projections: [(scope: MajorScope, package: ApiPackage)]) -> [ApiMajor: [ApiTypeSchema]] {
        let repeatedNames = references.repeatedTypeNames
        var types: [ApiMajor: [ApiTypeSchema]] = [:]
        for type in references where type.hasName(in: repeatedNames) {
            let scopes = projections.filter { $0.package.references.contains { $0.uuid == type.uuid } }.map(\.scope)
            if scopes.count == 1, case let .major(major) = scopes[0] {
                types[major, default: []].append(type)
            }
        }
        return types
    }

    /// The modules with their unversioned operations, without the `shared` types except those in `kept`, which stay where
    /// this package declares them first. That can take a module or service that has no unversioned operations.
    func modules(of unversioned: ApiPackage, without shared: Set<UUID>, keeping kept: Set<UUID>) -> [ApiModule] {
        var declared: Set<UUID> = []
        func keep(_ types: [ApiTypeSchema]) -> [ApiTypeSchema] {
            types.filter { type in type.uuid.map { kept.contains($0) && declared.insert($0).inserted } ?? false }
        }
        return modules.compactMap { module in
            let rest = unversioned.modules.first { $0.name == module.name }?.with(name: module.name, removing: shared)
            let types = keep(module.references)
            let definitions = module.definitions.compactMap { definition -> ApiService? in
                let rest = rest?.definitions.first { $0.name == definition.name }
                let types = keep(definition.referencedTypes)
                guard rest != nil || !types.isEmpty else {
                    return nil
                }
                return ApiService(name: definition.name, operations: rest?.operations ?? [], references: (rest?.referencedTypes ?? []) + types)
            }
            guard rest != nil || !types.isEmpty || !definitions.isEmpty else {
                return nil
            }
            return ApiModule(name: module.name, definitions: definitions, references: (rest?.references ?? []) + types, isInternal: module.isInternal)
        }
    }

    func resolvingMajor(_ major: ApiMajor, pathPrefix: String) -> ApiPackage {
        let modules = modules.map { module in
            ApiModule(
                name: module.name,
                definitions: module.definitions.map { definition in
                    ApiService(
                        name: definition.name,
                        operations: definition.operations.map { $0.resolvingMajor(major, pathPrefix: pathPrefix) },
                        references: definition.referencedTypes,
                    )
                },
                references: module.references,
                isInternal: module.isInternal,
            )
        }
        return ApiPackage(
            name: name,
            targetDirUrl: targetDirUrl,
            modules: modules,
            referencedModules: referencedModules,
            references: references,
            commonReferences: commonReferences,
            imports: imports,
            generateApiModules: generateApiModules,
        )
    }
}

private extension ApiOperation {
    func resolvingMajor(_ major: ApiMajor, pathPrefix: String) -> ApiOperation {
        guard majors.contains(major) else {
            return self
        }
        let prefix = pathPrefix.split(separator: "/").map { "/\($0)" }.joined() + "/v\(major.number)"
        let resolvedPath: ApiOperationPath = switch path {
            case let .relative(value):
                .relative(value.hasPrefix("/") || value.isEmpty ? prefix + value : "\(prefix)/\(value)")
            case .absolute,
                 .runtime:
                path
        }
        return with(\.path, resolvedPath).with(\.majors, []).with(\.resolvedMajor, major)
    }
}
