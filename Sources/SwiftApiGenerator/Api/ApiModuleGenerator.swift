import Foundation
import GeneratorBuilder
import GeneratorModels
import SwiftSyntax
import SwiftSyntaxBuilder

struct ApiModuleGenerator {
    let module: ApiModule
    var declaredTypeIDs: Set<UUID> = []

    func write(to directory: SwiftOutputDirectory, imports: [ApiImport]) throws {
        try ApiTypeNameResolver.shared.withExclusiveAccess {
            try writeLocked(to: directory, imports: imports)
        }
    }

    private func writeLocked(to directory: SwiftOutputDirectory, imports: [ApiImport]) throws {
        let safeModuleName = try module.name.safeFilePathComponent(allowEmpty: true)
        var pushedModuleReferences = false
        defer {
            if pushedModuleReferences {
                ApiTypeNameResolver.shared.pop()
            }
        }

        // Write the top level referenced types
        if !module.references.isEmpty {
            let sharedDirectory = (module.name.isEmpty ? directory : directory.directory(safeModuleName)).directory("Shared")

            if !module.name.isEmpty {
                try directory.add(generateRootModelApi(imports: imports), named: "\(safeModuleName)Api.generated.swift".safeFilePathComponent())

                try ApiTypeSchemasGenerator(dataTypes: module.references)
                    .write(
                        to: sharedDirectory,
                        extensionName: module.swiftApiTypeName,
                        fileNamePrefix: "\(module.name)Api+",
                        imports: imports,
                    )

                ApiTypeNameResolver.shared.push(module: module.swiftApiTypeName, types: module.references)
                pushedModuleReferences = true
            } else {
                try ApiTypeSchemasGenerator(dataTypes: module.references)
                    .write(
                        to: sharedDirectory,
                        extensionName: "",
                        fileNamePrefix: "",
                        imports: imports,
                    )
            }
        }

        for definition in module.definitions {
            try ApiServiceGenerator(definition: definition, declaredTypeIDs: declaredTypeIDs)
                .write(moduleName: safeModuleName, to: directory, imports: imports)
        }

        if !module.definitions.isEmpty {
            let moduleServiceFile = try "\(safeModuleName)ApiModule.generated.swift".safeFilePathComponent()
            directory.add(generateModuleService(imports: imports), named: moduleServiceFile)
        }
    }

    private func generateRootModelApi(imports: [ApiImport]) -> any Node {
        let source = SourceFileSyntax {
            for value in imports.swiftUniqueImports {
                Self.importDeclaration(value)
            }

            DeclSyntax(
                """
                public final class \(raw: module.swiftApiTypeName): Sendable { }
                """,
            )
        }

        return SwiftSyntaxNode(source)
    }

    private func generateModuleService(imports: [ApiImport]) -> any Node {
        let source = SourceFileSyntax {
            for value in imports.swiftUniqueImports {
                Self.importDeclaration(value)
            }

            SwiftGeneratedSyntax.parse("aggregate API module") {
                try StructDeclSyntax(
                    """
                    public struct \(raw: module.swiftApiModuleTypeName): Sendable
                    """,
                ) {
                    for definition in module.definitions {
                        let propertyName = definition.swiftAsyncApiPropertyName
                        let apiTypeName = definition.swiftApiTypeName(moduleName: module.name)
                        try VariableDeclSyntax(
                            """
                            /// \(raw: apiTypeName)AsyncAwaitProtocol
                            public let \(raw: propertyName): any \(raw: apiTypeName)AsyncAwaitProtocol
                            """,
                        )
                    }

                    try InitializerDeclSyntax(
                        """
                        /// Initializer
                        public init(client: any RestClientProtocol) {
                        \(raw: module.definitions.map { definition in
                            let propertyName = definition.swiftAsyncApiPropertyName
                            let implName = definition.swiftImplementationPropertyName
                            let apiTypeName = definition.swiftApiTypeName(moduleName: module.name)
                            return """
                                let \(implName) = \(apiTypeName)(client: client)
                                \(propertyName) = \(implName)
                            """
                        }.joined(separator: "\n"))
                        }
                        """,
                    )

                    try InitializerDeclSyntax(
                        """
                        /// Initializer
                        public init(
                        \(raw: module.definitions.map { definition in
                            let propertyName = definition.swiftAsyncApiPropertyName
                            let apiTypeName = definition.swiftApiTypeName(moduleName: module.name)
                            return "    \(propertyName): any \(apiTypeName)AsyncAwaitProtocol"
                        }.joined(separator: ",\n"))
                        ) {
                        \(raw: module.definitions.map { definition in
                            let propertyName = definition.swiftAsyncApiPropertyName
                            return "    self.\(propertyName) = \(propertyName)"
                        }.joined(separator: "\n"))
                        }
                        """,
                    )
                }
            }
        }

        return SwiftSyntaxNode(source)
    }

    private static func importDeclaration(_ value: ApiImport) -> DeclSyntax {
        SwiftImport(name: value.name, annotation: value.annotation).declaration
    }
}
