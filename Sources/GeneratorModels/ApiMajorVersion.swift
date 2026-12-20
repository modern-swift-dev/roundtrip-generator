import Foundation

/// A major version of an API, served under its own path prefix such as `/api/v1`.
///
/// A breaking change starts the next major while the previous major keeps being served next to it.
/// Operations declare their majors with ``ApiOperation/versioned(_:)``; operations without majors are unversioned.
public struct ApiMajorVersion: Hashable, Comparable, Sendable {
    /// The major number. Ex: `1` for `v1`
    public let number: Int

    /// - parameter number: The major number, starting at `1`.
    public init(_ number: Int) {
        precondition(number > 0, "API major numbers start at 1")
        self.number = number
    }

    public static let v1 = ApiMajorVersion(1)
    public static let v2 = ApiMajorVersion(2)
    public static let v3 = ApiMajorVersion(3)

    public static func < (lhs: ApiMajorVersion, rhs: ApiMajorVersion) -> Bool {
        lhs.number < rhs.number
    }
}

public extension ApiOperation {
    /// Returns a copy served by the given API majors only.
    ///
    /// An operation shared by several majors keeps one declaration and one set of types.
    /// An operation changed incompatibly declares one operation per major instead.
    /// Marking an operation again replaces its majors.
    func versioned(_ majors: ApiMajorVersion...) -> ApiOperation {
        copy(path: path, majors: Set(majors))
    }
}

public extension ApiPackage {
    /// The API majors declared by this package's operations, in ascending order.
    var majors: [ApiMajorVersion] {
        Set(modules.flatMap(\.definitions).flatMap(\.operations).flatMap(\.majors)).sorted()
    }

    /// Returns the contract of one API major, for a client or an OpenAPI description of that major.
    ///
    /// The major's operations move under `"\(pathPrefix)/v\(number)"`, unversioned operations keep their path,
    /// and operations and types only other majors use are removed. Absolute and runtime paths are not prefixed.
    ///
    /// - parameter major: The API major to keep.
    /// - parameter pathPrefix: The path before the major segment. Ex: `/api` serves `v1` under `/api/v1`.
    func major(_ major: ApiMajorVersion, pathPrefix: String = "/api") -> ApiPackage {
        removingOperations { !$0.majors.isEmpty && !$0.majors.contains(major) }
            .resolvingMajor(major, pathPrefix: pathPrefix)
    }

    /// Returns one contract serving every API major side by side, for a server.
    ///
    /// Unversioned operations stay in their module. Each major's operations move into a copy of their module named
    /// after the major, such as `V1Catalog` and `V2Catalog`, under `"\(pathPrefix)/v\(number)"`.
    /// Each copy keeps the types only its major uses. A type several majors use moves to the package references,
    /// visible to every module, so its generated name outlives any major. Absolute and runtime paths are not prefixed.
    ///
    /// - parameter pathPrefix: The path before the major segment. Ex: `/api` serves `v1` under `/api/v1`.
    func allMajors(pathPrefix: String = "/api") -> ApiPackage {
        let majors = majors
        guard !majors.isEmpty else {
            return self
        }
        let unversioned = removingOperations { !$0.majors.isEmpty }.modules
        let copies = majors.flatMap { major in
            removingOperations { !$0.majors.contains(major) }
                .resolvingMajor(major, pathPrefix: pathPrefix)
                .modules
                .filter { module in module.definitions.contains { !$0.operations.isEmpty } }
                .map { (major: major, module: $0) }
        }
        // nil stands for the unversioned operations.
        let declarers: [(major: ApiMajorVersion?, module: ApiModule)] = unversioned.map { (nil, $0) } + copies.map { ($0.major, $0.module) }
        var declaringMajors: [UUID: Set<ApiMajorVersion?>] = [:]
        for declarer in declarers {
            for id in declarer.module.declaredTypes.compactMap(\.uuid) {
                declaringMajors[id, default: []].insert(declarer.major)
            }
        }
        let shared = Set(declaringMajors.filter { $0.value.count > 1 }.keys)
        func isShared(_ type: ApiTypeSchema) -> Bool {
            type.uuid.map(shared.contains) ?? false
        }
        var declared = Set(references.compactMap(\.uuid))
        let moved = declarers.flatMap(\.module.declaredTypes).filter { type in
            isShared(type) && type.uuid.map { declared.insert($0).inserted } == true
        }
        func withoutShared(_ module: ApiModule, name: String) -> ApiModule {
            ApiModule(
                name: name,
                definitions: module.definitions.map { definition in
                    ApiService(name: definition.name, operations: definition.operations, references: definition.referencedTypes.filter { !isShared($0) })
                },
                references: module.references.filter { !isShared($0) },
            )
        }
        return ApiPackage(
            name: name,
            targetDirUrl: targetDirUrl,
            modules: unversioned.map { withoutShared($0, name: $0.name) } + copies.map { withoutShared($0.module, name: "V\($0.major.number)\($0.module.name)") },
            referencedModules: referencedModules,
            references: references + moved,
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

private extension ApiModule {
    var declaredTypes: [ApiTypeSchema] {
        references + definitions.flatMap(\.referencedTypes)
    }
}

private extension ApiPackage {
    func resolvingMajor(_ major: ApiMajorVersion, pathPrefix: String) -> ApiPackage {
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
    func resolvingMajor(_ major: ApiMajorVersion, pathPrefix: String) -> ApiOperation {
        guard majors.contains(major) else {
            return self
        }
        let prefix = "\(pathPrefix)/v\(major.number)"
        let resolvedPath: ApiOperationPath = switch path {
            case let .relative(value):
                .relative(value.hasPrefix("/") || value.isEmpty ? prefix + value : "\(prefix)/\(value)")
            case .absolute,
                 .runtime:
                path
        }
        return copy(path: resolvedPath, majors: [])
    }

    func copy(path: ApiOperationPath, majors: Set<ApiMajorVersion>) -> ApiOperation {
        .init(
            name: name,
            method: method,
            path: path,
            security: security,
            parameters: parameters,
            request: request,
            repeatedMultipartParts: repeatedMultipartParts,
            optionalMultipartParts: optionalMultipartParts,
            textMultipartParts: textMultipartParts,
            maxMultipartParts: maxMultipartParts,
            response: response,
            acceptableStatuses: acceptableStatuses,
            clientOnlyAcceptableStatuses: clientOnlyAcceptableStatuses,
            successResponses: successResponses,
            publicErrors: publicErrors,
            extraImports: extraImports,
            audience: audience,
            majors: majors,
        )
    }
}
