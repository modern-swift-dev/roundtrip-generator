import Foundation
import GeneratorBuilder
import GeneratorModels
import SwiftApiGenerator
import SwiftSyntax
import SwiftSyntaxBuilder

/// An error for options or imports that the Vapor generator cannot accept.
public enum SwiftVaporGeneratorError: Error, LocalizedError, Equatable {
    /// A standalone project's app name is empty, contains `..`, or has a character other than a letter,
    /// number, `-`, `_` or `.`.
    case invalidAppName(String)
    /// The module name is not a valid Swift identifier or is a keyword, or it is `Run` while a standalone
    /// project also generates a `Run` target.
    case invalidModuleName(String)
    /// The package imports a framework that exists only on Apple platforms, such as `UIKit`, so the
    /// server could not build on Linux.
    case unsupportedAppleFrameworkImport(String)

    /// A message naming the rejected value.
    public var errorDescription: String? {
        switch self {
            case let .invalidAppName(value):
                "Invalid Swift Vapor app name: \(value)"
            case let .invalidModuleName(value):
                "Invalid Swift Vapor module name: \(value)"
            case let .unsupportedAppleFrameworkImport(value):
                "Swift Vapor generated code does not support Apple-only framework import: \(value)"
        }
    }
}

/// Renders the routes, controllers, service protocols and models of a Vapor server.
///
/// Only operations with a relative path get a route. Backend-only operations are included.
public struct SwiftVaporApiPackageGenerator {
    /// The package to generate, with every API major already under its own path prefix.
    public let package: ApiPackage
    /// The layout and naming of the generated server.
    public let options: SwiftVaporGeneratorOptions

    /// Serves every API major side by side, each under its own path prefix; see `ApiPackage.allMajors(pathPrefix:)`.
    public init(package: ApiPackage, options: SwiftVaporGeneratorOptions = .init()) {
        self.package = package.allMajors()
        self.options = options
    }

    /// Generates the files and writes them to the package's `targetDirUrl`.
    ///
    /// With ``SwiftVaporGeneratedFileOverwritePolicy/replaceManagedFiles``, generated files are replaced
    /// and Swift files generated earlier but no longer produced are removed from the module's sources.
    /// A generated `Package.swift` or `Dockerfile` is never removed.
    ///
    /// Files are written one at a time, so a failure can leave some of them written.
    ///
    /// - Throws: ``SwiftVaporGeneratedTextFileError`` for a file that cannot be written, or any error of
    ///   ``generatedFiles()``.
    public func write() throws {
        let files = try generatedFiles()
        for file in files {
            try file.write(to: package.targetDirUrl, overwritePolicy: options.overwritePolicy)
        }
        if options.overwritePolicy == .replaceManagedFiles {
            try GeneratedFiles.removeStale(in: "Sources", of: package.targetDirUrl, generator: .vapor, keeping: files.map(\.relativePath), where: { path, _ in isVaporManagedSwiftSource(path) })
        }
    }

    /// Validates the package and renders every file without writing anything.
    ///
    /// - Throws: ``SwiftVaporGeneratorError``, or an `ApiValidationError`, `ApiEventStreamError` or
    ///   `ApiMessageChannelError` for a description the server cannot be generated from.
    public func generatedFiles() throws -> [SwiftVaporGeneratedTextFile] {
        try validate()

        var registry = SwiftVaporTypeRegistry()
        registry.registerPackage(package)

        var files: [SwiftVaporGeneratedTextFile] = []
        if options.layout == .standaloneProject, options.generatePackage {
            files.append(packageFile())
        }
        if options.layout == .standaloneProject, options.generateRunTarget {
            files.append(runFile())
        }
        if options.layout == .standaloneProject, options.generatePackage, options.generateRunTarget, options.generateDockerfile {
            files.append(dockerfile())
        }
        if options.layout == .standaloneProject {
            files.append(configureFile())
        }
        files.append(SwiftVaporRuntimeEmitter(sourceRoot: sourceRoot).file())
        files.append(contentsOf: registry.types.map {
            SwiftVaporModelEmitter(
                registry: registry,
                sourceRoot: sourceRoot,
                packageImports: package.imports,
            )
            .file(for: $0)
        })
        files.append(contentsOf: routeEmitterFiles(registry: registry))
        files.append(routesFile(registry: registry))
        try validateUniqueGeneratedPaths(files)
        return try resolvingTypeNames(files)
    }

    /// Qualifies the type names that a model hides. The `Run` target imports the module, so its names can be hidden too.
    private func resolvingTypeNames(_ files: [SwiftVaporGeneratedTextFile]) throws -> [SwiftVaporGeneratedTextFile] {
        let swiftFiles = files
            .filter { $0.relativePath.hasPrefix("Sources/") }
            .map { SwiftSourceFile(relativePath: $0.relativePath, contents: $0.contents) }
        let resolved = try SwiftNameResolution.resolve(
            swiftFiles.filter { $0.relativePath != Self.runFilePath },
            clients: swiftFiles.filter { $0.relativePath == Self.runFilePath },
            externalNames: .swiftVapor,
        )
        let contents = Dictionary(uniqueKeysWithValues: resolved.map { ($0.relativePath, $0.contents) })
        return files.map { .init(relativePath: $0.relativePath, contents: contents[$0.relativePath] ?? $0.contents) }
    }

    private static let runFilePath = "Sources/Run/main.swift"

    private func validate() throws {
        try package.validateContract()
        try ApiPackageValidator(package: vaporValidationPackage).validate()
        guard options.layout == .existingProject || options.appName.isValidSwiftVaporPackageName else {
            throw SwiftVaporGeneratorError.invalidAppName(options.appName)
        }
        guard options.moduleName.isValidSwiftVaporIdentifier, options.layout == .existingProject || !options.generateRunTarget || options.moduleName != "Run" else {
            throw SwiftVaporGeneratorError.invalidModuleName(options.moduleName)
        }
        try validateResponseTypes()
        try validateMultipartParts()
        try validateRouteRegistrations()
        try validateLinuxPortableImports()
    }

    private func validateResponseTypes() throws {
        for module in package.modules {
            for definition in module.definitions {
                for operation in definition.operations where operation.isSwiftVaporRoutable {
                    switch operation.response {
                        case .json(nil):
                            throw ApiValidationError.failed(
                                "Swift Vapor operation \(operation.name) in \(module.name).\(definition.name) has a typed response without a data type",
                            )
                        case .json,
                             .binary:
                            let bodyStatuses = operation.acceptableStatuses.filter(Self.statusCodeCanCarryResponseBody)
                            guard !bodyStatuses.isEmpty else {
                                throw ApiValidationError.failed(
                                    "Swift Vapor operation \(operation.name) in \(module.name).\(definition.name) has a typed response but no acceptable status can carry a response body",
                                )
                            }
                        case let .eventStream(stream):
                            if let event = stream.events.first(where: { !($0.dataType?.isSwiftSendable ?? true) }) {
                                throw ApiValidationError.failed(
                                    "Swift Vapor operation \(operation.name) in \(module.name).\(definition.name) has event \(event.rawName) whose data type is not Sendable",
                                )
                            }
                            if stream.resumable, operation.expandedParameters.contains(where: { $0.propertyName == SwiftVaporOperationEmitter.lastEventIdPropertyName }) {
                                throw ApiValidationError.failed(
                                    "Swift Vapor operation \(operation.name) in \(module.name).\(definition.name) has a parameter named lastEventId, which resumable event streams reserve",
                                )
                            }
                        case let .messageChannel(channel):
                            let messages = channel.clientMessages + channel.serverMessages
                            if let message = messages.first(where: { !($0.dataType?.isSwiftSendable ?? true) }) {
                                throw ApiValidationError.failed(
                                    "Swift Vapor operation \(operation.name) in \(module.name).\(definition.name) has channel message \(message.rawName) whose data type is not Sendable",
                                )
                            }
                        default:
                            break
                    }
                }
            }
        }
    }

    private func validateMultipartParts() throws {
        for module in package.modules {
            for definition in module.definitions {
                for operation in definition.operations where operation.isSwiftVaporRoutable {
                    guard case let .multiPart(parts) = operation.request else {
                        continue
                    }
                    let propertyNames = parts.map(\.swiftPropertyName)
                    guard Set(propertyNames).count == propertyNames.count else {
                        throw ApiValidationError.failed(
                            "Swift Vapor operation \(operation.name) in \(module.name).\(definition.name) has multipart part names that generate duplicate properties",
                        )
                    }
                }
            }
        }
    }

    private func validateRouteRegistrations() throws {
        var routes: [String] = []
        for module in package.modules {
            for definition in module.definitions {
                for operation in definition.operations where operation.isSwiftVaporRoutable {
                    guard case let .relative(path) = operation.path else {
                        continue
                    }
                    routes.append("\(operation.method.httpMethod) \(path.swiftVaporRouteSignature)")
                }
            }
        }

        guard Set(routes).count == routes.count else {
            let duplicates = Dictionary(grouping: routes, by: { $0 })
                .filter { $0.value.count > 1 }
                .keys
                .sorted()
            throw ApiValidationError.failed("Duplicate generated Swift Vapor routes: \(duplicates)")
        }
    }

    private func validateLinuxPortableImports() throws {
        for importName in vaporValidationPackage.swiftVaporPortableImports.map(\.name) where importName.isSwiftVaporAppleOnlyFrameworkImport {
            throw SwiftVaporGeneratorError.unsupportedAppleFrameworkImport(importName)
        }
    }

    private var vaporValidationPackage: ApiPackage {
        ApiPackage(
            name: package.name,
            targetDirUrl: package.targetDirUrl,
            modules: package.modules.map(\.swiftVaporRoutableModule),
            referencedModules: package.referencedModules.map(\.swiftVaporRoutableModule),
            references: package.references,
            commonReferences: package.commonReferences + referencedModuleDataTypes,
            imports: package.imports,
            generateApiModules: package.generateApiModules,
        )
    }

    private var referencedModuleDataTypes: [ApiTypeSchema] {
        var seen: Set<UUID> = []
        return package.referencedModules.flatMap(\.swiftVaporDataTypes).filter { dataType in
            guard let uuid = dataType.swiftVaporTypeID else {
                return true
            }
            return seen.insert(uuid).inserted
        }
    }

    private static func statusCodeCanCarryResponseBody(_ statusCode: Int) -> Bool {
        !(100 ..< 200 ~= statusCode || statusCode == 204 || statusCode == 205 || statusCode == 304)
    }

    private func validateUniqueGeneratedPaths(_ files: [SwiftVaporGeneratedTextFile]) throws {
        let paths = GeneratedFiles.collidingPaths(files.map(\.relativePath))
        guard paths.isEmpty else {
            throw ApiValidationError.failed("Duplicate generated Swift Vapor file paths, ignoring case: \(paths)")
        }
    }

    private func routeEmitterFiles(registry: SwiftVaporTypeRegistry) -> [SwiftVaporGeneratedTextFile] {
        var files: [SwiftVaporGeneratedTextFile] = []
        let routeParameters = SwiftVaporRouteParameters(package.modules.flatMap(\.definitions).flatMap(\.operations))
        for module in package.modules {
            for definition in module.definitions {
                let emitter = SwiftVaporOperationEmitter(
                    module: module,
                    definition: definition,
                    registry: registry,
                    sourceRoot: sourceRoot,
                    packageImports: package.imports,
                    routeParameters: routeParameters,
                )
                files.append(contentsOf: emitter.requestFiles())
                files.append(contentsOf: emitter.eventFiles())
                files.append(contentsOf: emitter.messageFiles())
                files.append(emitter.serviceFile())
                files.append(emitter.controllerFile())
            }
        }
        return files
    }

    private func packageFile() -> SwiftVaporGeneratedTextFile {
        let executableProduct = options.generateRunTarget
            ? ",\n        .executable(name: \"Run\", targets: [\"Run\"])"
            : ""
        let executableTarget = options.generateRunTarget
            ? """
            ,
                    .executableTarget(
                        name: "Run",
                        dependencies: [
                            .target(name: "\(options.moduleName)")
                        ]
                    )
            """
            : ""
        let packageDependencies = ([
            ".package(url: \"https://github.com/vapor/vapor.git\", from: \"\(options.vaporVersion)\")"
        ] + options.additionalPackageDependencies)
            .swiftVaporManifestLines(indentedBy: 8)
        let targetDependencies = ([
            ".product(name: \"Vapor\", package: \"vapor\")"
        ] + options.additionalTargetDependencies)
            .swiftVaporManifestLines(indentedBy: 16)
        let declaration = SwiftGeneratedSyntax.parse("package manifest") {
            try VariableDeclSyntax(
                """
                let package = Package(
                    name: \(literal: options.appName),
                    platforms: [
                        .macOS(.v12)
                    ],
                    products: [
                        .library(name: \(literal: options.moduleName), targets: [\(literal: options.moduleName)])\(raw: executableProduct)
                    ],
                    dependencies: [
                \(raw: packageDependencies)
                    ],
                    targets: [
                        .target(
                            name: \(literal: options.moduleName),
                            dependencies: [
                \(raw: targetDependencies)
                            ]
                        )\(raw: executableTarget)
                    ]
                )
                """,
            )
        }
        let syntax = SwiftVaporSyntax.sourceFile(
            imports: ["import PackageDescription"],
            declarations: [DeclSyntax(declaration)],
        ).with(
            \.leadingTrivia,
            .lineComment("// swift-tools-version:\(options.swiftToolsVersion)") + .newline
                + .lineComment(SwiftVaporGeneratedTextFile.managedHeader) + .newline
        )
        return SwiftVaporGeneratedTextFile(relativePath: "Package.swift", syntax: syntax)
    }

    private func runFile() -> SwiftVaporGeneratedTextFile {
        let entrypoint = SwiftGeneratedSyntax.parse("entrypoint") {
            try EnumDeclSyntax("@main enum Entrypoint") {
                try FunctionDeclSyntax(
                    """
                    static func main() async throws {
                        var env = try Environment.detect()
                        try LoggingSystem.bootstrap(from: &env)
                        let app = try await Application.make(env)
                        do {
                            try await configure(app)
                            try await app.execute()
                        } catch {
                            try await app.asyncShutdown()
                            throw error
                        }
                        try await app.asyncShutdown()
                    }
                    """,
                )
            }
        }
        return SwiftVaporGeneratedTextFile(
            relativePath: Self.runFilePath,
            syntax: SwiftVaporSyntax.sourceFile(
                imports: ["import \(options.moduleName)", "import Vapor"],
                declarations: [DeclSyntax(entrypoint)],
            ),
        )
    }

    private func dockerfile() -> SwiftVaporGeneratedTextFile {
        SwiftVaporGeneratedTextFile(relativePath: "Dockerfile", contents: """
        # Generated code. Do not edit.
        FROM swift:\(options.swiftToolsVersion) AS build

        WORKDIR /build
        COPY Package.swift ./
        RUN swift package resolve
        COPY Sources ./Sources
        RUN swift build -c release

        FROM swift:\(options.swiftToolsVersion)

        WORKDIR /app
        COPY --from=build /build/.build/release/Run ./Run

        EXPOSE 8080
        ENTRYPOINT ["./Run"]
        CMD ["serve", "--hostname", "0.0.0.0"]
        """)
    }

    private var requiresSecurity: Bool {
        package.modules.contains { module in
            module.definitions.contains { definition in
                definition.operations.contains { $0.isSwiftVaporRoutable && $0.security != .unsecured }
            }
        }
    }

    /// The `security` parameter of the generated `routes` functions, required as soon as an operation is secured.
    private var securityParameter: String {
        "security: any GeneratedSecurityMiddleware" + (requiresSecurity ? "" : " = AllowAllGeneratedSecurityMiddleware()")
    }

    /// `configure` compiles without a security middleware, so the generated `Run` target builds, but throws at startup
    /// when an operation needs one.
    private func securedConfigureFile() -> SwiftVaporGeneratedTextFile {
        let declarations = SwiftGeneratedSyntax.parse("configure") {
            let configure = try FunctionDeclSyntax(
                """
                public func configure(
                    _ app: Application,
                    services: GeneratedApiServices = .notImplemented,
                    security: (any GeneratedSecurityMiddleware)? = nil
                ) async throws {
                    guard let security else {
                        throw MissingSecurityMiddlewareError()
                    }
                    try routes(app, services: services, security: security)
                }
                """,
            )
            let error = try StructDeclSyntax(
                """
                public struct MissingSecurityMiddlewareError: Error, CustomStringConvertible {
                    public var description: String {
                        "The API has secured operations: pass a GeneratedSecurityMiddleware to configure(_:services:security:)."
                    }
                }
                """,
            )
            return [DeclSyntax(configure), DeclSyntax(error)]
        }
        return SwiftVaporGeneratedTextFile(
            relativePath: "\(sourceRoot)/configure.swift",
            syntax: SwiftVaporSyntax.sourceFile(imports: ["import Vapor"], declarations: declarations),
        )
    }

    private func configureFile() -> SwiftVaporGeneratedTextFile {
        guard !requiresSecurity else {
            return securedConfigureFile()
        }
        let configure = SwiftGeneratedSyntax.parse("configure") {
            try FunctionDeclSyntax(
                """
                public func configure(
                    _ app: Application,
                    services: GeneratedApiServices = .notImplemented,
                    security: any GeneratedSecurityMiddleware = AllowAllGeneratedSecurityMiddleware()
                ) async throws {
                    try routes(app, services: services, security: security)
                }
                """,
            )
        }
        return SwiftVaporGeneratedTextFile(
            relativePath: "\(sourceRoot)/configure.swift",
            syntax: SwiftVaporSyntax.sourceFile(imports: ["import Vapor"], declarations: [DeclSyntax(configure)]),
        )
    }

    private func routesFile(registry _: SwiftVaporTypeRegistry) -> SwiftVaporGeneratedTextFile {
        let initParameters = serviceDefinitions.map { item in
            "\(item.propertyName): any \(item.serviceTypeName)"
        }.joined(separator: ", ")
        let initAssignments = serviceDefinitions.map { item in
            "self.\(item.propertyName) = \(item.propertyName)"
        }.joined(separator: "\n")
        let defaultArguments = serviceDefinitions.map { item in
            "\(item.propertyName): NotImplemented\(item.serviceTypeName)()"
        }.joined(separator: ",\n")
        let controllerRegistrations = serviceDefinitions.map { item in
            """
            try \(item.controllerTypeName)(
                service: services.\(item.propertyName),
                security: security
            ).register(routes: routes)
            """
        }.joined(separator: "\n")

        let declarations = SwiftGeneratedSyntax.parse("routes") {
            let services = try StructDeclSyntax("public struct GeneratedApiServices: Sendable") {
                for item in serviceDefinitions {
                    try VariableDeclSyntax("public let \(raw: item.propertyName): any \(raw: item.serviceTypeName)")
                }
                try InitializerDeclSyntax(
                    """
                    public init(\(raw: initParameters)) {
                        \(raw: initAssignments)
                    }
                    """,
                )
                try VariableDeclSyntax(
                    """
                    public static var notImplemented: GeneratedApiServices {
                        GeneratedApiServices(
                            \(raw: defaultArguments)
                        )
                    }
                    """,
                )
            }
            let appRoutes = try FunctionDeclSyntax(
                """
                public func routes(
                    _ app: Application,
                    services: GeneratedApiServices = .notImplemented,
                    \(raw: securityParameter)
                ) throws {
                    try routes(app.routes, services: services, security: security)
                }
                """,
            )
            let builderRoutes = try FunctionDeclSyntax(
                """
                public func routes(
                    _ routes: RoutesBuilder,
                    services: GeneratedApiServices = .notImplemented,
                    \(raw: securityParameter)
                ) throws
                """,
            ) {
                CodeBlockItemListSyntax(stringLiteral: controllerRegistrations)
            }
            return [DeclSyntax(services), DeclSyntax(appRoutes), DeclSyntax(builderRoutes)]
        }
        return SwiftVaporGeneratedTextFile(
            relativePath: "\(sourceRoot)/routes.generated.swift",
            syntax: SwiftVaporSyntax.sourceFile(imports: ["import Vapor"], declarations: declarations),
        )
    }

    private var serviceDefinitions: [(propertyName: String, serviceTypeName: String, controllerTypeName: String)] {
        package.modules.flatMap { module in
            module.definitions.map { definition in
                (
                    propertyName: "\(module.name)\(definition.name)Service".swiftPropertyName,
                    serviceTypeName: definition.swiftVaporServiceTypeName(moduleName: module.name),
                    controllerTypeName: definition.swiftVaporControllerTypeName(moduleName: module.name),
                )
            }
        }
    }

    /// Whether this server writes the file: another module of the package may hold another generated server.
    private func isVaporManagedSwiftSource(_ relativePath: String) -> Bool {
        relativePath.hasPrefix("\(sourceRoot)/Generated/") && relativePath.hasSuffix(".swift")
            || relativePath == "\(sourceRoot)/routes.generated.swift"
            || options.layout == .standaloneProject
            && (relativePath == "\(sourceRoot)/configure.swift" || relativePath == Self.runFilePath)
    }

    private var sourceRoot: String {
        "Sources/\(options.moduleName)"
    }
}

private extension ApiModule {
    var swiftVaporDataTypes: [ApiTypeSchema] {
        references + definitions.flatMap(\.swiftVaporDataTypes)
    }
}

private extension ApiService {
    var swiftVaporDataTypes: [ApiTypeSchema] {
        referencedTypes + operations.filter(\.isSwiftVaporRoutable).flatMap { operation in
            operation.swiftVaporDeclaredDataTypes + operation.parameters.compactMap(\.swiftVaporDeclaredDataType)
        }
    }
}

private extension ApiTypeSchema {
    var swiftVaporTypeID: UUID? {
        switch self {
            case let .object(_, _, _, _, _, uuid),
                 let .stringEnum(_, _, _, uuid, _),
                 let .intEnum(_, _, _, uuid),
                 let .dynamicObject(_, _, _, _, _, _, _, uuid, _),
                 let .reference(_, _, _, uuid, _):
                uuid
            default:
                nil
        }
    }
}

private extension ApiPackage {
    var swiftVaporPortableImports: [ApiImport] {
        imports
            + modules.flatMap(\.swiftVaporPortableImports)
            + referencedModules.flatMap(\.swiftVaporPortableImports)
            + references.flatMap(\.swiftVaporImports)
            + commonReferences.flatMap(\.swiftVaporImports)
    }
}

private extension ApiModule {
    var swiftVaporPortableImports: [ApiImport] {
        references.flatMap(\.swiftVaporImports)
            + definitions.flatMap(\.swiftVaporPortableImports)
    }
}

private extension ApiService {
    var swiftVaporPortableImports: [ApiImport] {
        referencedTypes.flatMap(\.swiftVaporImports)
            + operations.flatMap(\.swiftVaporPortableImports)
    }
}

private extension ApiOperation {
    var swiftVaporPortableImports: [ApiImport] {
        extraImports
            + ([request.dataType].compactMap(\.self) + response.dataTypes)
            .flatMap(\.swiftVaporImports)
            + parameters.compactMap(\.swiftVaporPortableDeclaredDataType)
            .flatMap(\.swiftVaporImports)
    }
}

private extension ApiParameter {
    var swiftVaporPortableDeclaredDataType: ApiTypeSchema? {
        switch dataType {
            case let .stringEnumValue(type, _),
                 let .stringEnumArray(type, _),
                 let .intEnumValue(type, _),
                 let .intEnumArray(type, _):
                type
            default:
                nil
        }
    }
}

private extension String {
    var isSwiftVaporAppleOnlyFrameworkImport: Bool {
        Set([
            "AppKit",
            "Cocoa",
            "Combine",
            "CoreData",
            "CoreGraphics",
            "CoreLocation",
            "CoreML",
            "Darwin",
            "MapKit",
            "Metal",
            "ObjectiveC",
            "OSLog",
            "QuartzCore",
            "SwiftUI",
            "UIKit",
            "UniformTypeIdentifiers",
            "UserNotifications",
            "WebKit"
        ]).contains(self)
    }
}

private extension String {
    var swiftVaporRouteSignature: String {
        let routePath = split(whereSeparator: { $0 == "?" || $0 == "#" })
            .first
            .map(String.init) ?? ""
        return routePath
            .split(separator: "/")
            .map(String.init)
            .filter { !$0.isEmpty }
            .map { component in
                if component.hasPrefix("{"), component.hasSuffix("}") {
                    return "{}"
                }
                return component
            }
            .joined(separator: "/")
    }

    var isValidSwiftVaporIdentifier: Bool {
        guard self != "_", let first, first == "_" || first.isLetter else {
            return false
        }
        return allSatisfy { $0 == "_" || $0.isLetter || $0.isNumber }
            && swiftIdentifier == self
    }

    var isValidSwiftVaporPackageName: Bool {
        guard !isEmpty, !contains("..") else {
            return false
        }
        return allSatisfy { character in
            character == "-" || character == "_" || character == "." || character.isLetter || character.isNumber
        }
    }
}

private extension [String] {
    func swiftVaporManifestLines(indentedBy spaceCount: Int) -> String {
        let indentation = String(repeating: " ", count: spaceCount)
        return map { snippet in
            snippet
                .split(separator: "\n", omittingEmptySubsequences: false)
                .map { "\(indentation)\($0)" }
                .joined(separator: "\n")
        }
        .joined(separator: ",\n")
    }
}
