import Foundation
import GeneratorModels
import KotlinAndroidApiGenerator
import KotlinApiGenerator
import KotlinSpringBootGenerator
import OpenApiYamlGenerator
import SwiftApiGenerator
import SwiftVaporGenerator
import Testing
import TypeScriptApiGenerator
import TypeScriptBackendGenerator

/// A sub-operation of a REST resource generates the same code as the same operation declared directly on a service.
struct ApiSubOperationTests {
    enum Target: CaseIterable {
        case swift
        case kotlin
        case android
        case typeScript
        case vapor
        case spring
        case typeScriptBackend
        case openApi

        static let clients: [Target] = [.swift, .kotlin, .android, .typeScript]
        static let servers: [Target] = [.vapor, .spring, .typeScriptBackend, .openApi]

        /// The contents of the generated files by path.
        func files(_ package: ApiPackage) throws -> [String: String] {
            let files: [(String, String)] = switch self {
                case .swift: try ApiPackageGenerator(package: package).generatedFiles().map { ($0.relativePath, $0.contents) }
                case .kotlin: try KotlinApiPackageGenerator(package: package).generatedFiles().map { ($0.relativePath, $0.contents) }
                case .android: try KotlinAndroidApiPackageGenerator(package: package).generatedFiles().map { ($0.relativePath, $0.contents) }
                case .typeScript: try TypeScriptApiPackageGenerator(package: package).generatedFiles().map { ($0.relativePath, $0.contents) }
                case .vapor: try SwiftVaporApiPackageGenerator(package: package).generatedFiles().map { ($0.relativePath, $0.contents) }
                case .spring: try KotlinSpringBootApiPackageGenerator(package: package).generatedFiles().map { ($0.relativePath, $0.contents) }
                case .typeScriptBackend: try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles().map { ($0.relativePath, $0.contents) }
                case .openApi: try OpenApiYamlPackageGenerator(package: package).generatedFiles().map { ($0.relativePath, $0.contents) }
            }
            return Dictionary(uniqueKeysWithValues: files)
        }
    }

    private let project = ApiTypeSchema.object(typeName: "Project", properties: [.string("name")])
    private let item = ApiTypeSchema.object(typeName: "Item", properties: [.string("title")])
    private let conflict = ApiTypeSchema.object(typeName: "PurgeConflict", properties: [.string("reason")])

    private func purge(_ path: String, _ parameters: [ApiParameter] = []) -> ApiOperation {
        .post(
            name: "purge",
            path: .relative(path),
            security: .unsecured,
            parameters: parameters,
            request: nil,
            response: project.asRef,
            acceptableStatuses: [200, 202],
            publicErrors: [.init(status: 409, response: .json(conflict.asRef))],
        )
        .withSuccessResponse(status: 202, response: .none, requiredHeaders: ["Location"])
    }

    private func upload(_ path: String, _ parameters: [ApiParameter] = []) -> ApiOperation {
        .postMultipart(
            name: "upload",
            path: .relative(path),
            security: .unsecured,
            parameters: parameters,
            multiParts: ["file", "note"],
            response: project.asRef,
            acceptableStatuses: [200],
        )
        .withRepeatedMultipartParts(["file"])
        .withOptionalMultipartParts(["note"])
        .withTextMultipartParts(["note"])
        .withMaxMultipartParts(["file": 3])
    }

    private func package(_ services: [ApiService]) -> ApiPackage {
        ApiPackage(
            name: "Shop",
            targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [ApiModule(name: "Admin", definitions: services)],
        )
    }

    /// A service holding `operations` directly, with the types a resource of `project` registers.
    private func direct(_ resource: ApiRestResource, _ operations: [ApiOperation]) -> ApiPackage {
        package(resource.generateDefinitions().map { service in
            ApiService(name: service.name, operations: operations, references: service.referencedTypes)
        })
    }

    @Test(arguments: Target.allCases)
    func `a sub-operation generates what the same operation generates on a service`(_ target: Target) throws {
        let resource = ApiRestResource(
            dataType: project,
            operationTypes: [],
            references: [conflict],
            subOperations: [purge("/purge"), upload("/upload"), purge("/hidden").renaming(to: "Hidden").backendOnly()],
        )
        let id = ApiParameter.path("project_id", .int64())

        let expected = try target.files(direct(resource, [
            purge("/project/{project_id}/purge", [id]),
            upload("/project/{project_id}/upload", [id]),
            purge("/project/{project_id}/hidden", [id]).renaming(to: "Hidden").backendOnly()
        ]))
        let files = try target.files(package(resource.generateDefinitions()))

        #expect(files.keys.sorted() == expected.keys.sorted())
        for (path, contents) in expected {
            let isSame = files[path] == contents
            #expect(isSame, "\(path)")
        }
    }

    @Test(arguments: Target.allCases)
    func `a backend-only sub-operation is generated by the servers only`(_ target: Target) throws {
        let resource = ApiRestResource(dataType: project, operationTypes: [.retrieve], references: [conflict], subOperations: [purge("/purge").backendOnly()])

        let files = try target.files(package(resource.generateDefinitions()))

        let mentions = files.contains { $0.key.lowercased().contains("purge") || $0.value.lowercased().contains("purge") }
        #expect(mentions == Target.servers.contains(target))
    }

    @Test func `OpenAPI documents the errors, statuses, headers and parts of a sub-operation`() throws {
        let resource = ApiRestResource(dataType: project, operationTypes: [], references: [conflict], subOperations: [purge("/purge"), upload("/upload")])

        let yaml = try Target.openApi.files(package(resource.generateDefinitions())).values.joined()

        #expect(yaml.contains("\"409\":"))
        #expect(yaml.contains("\"Location\":"))
        #expect(yaml.contains("maxItems: 3"))
    }

    @Test(arguments: Target.allCases, [ApiOperationPath.absolute("https://docs.example.com/items"), .runtime])
    func `an absolute or runtime sub-operation of a nested resource inherits everything but path parameters`(_ target: Target, _ path: ApiOperationPath) throws {
        let docs = ApiOperation.get(name: "docs", path: path, security: .unsecured, response: item.asRef)
        let tenant = ApiParameter.header("X-Tenant", .string())
        let resource = ApiRestResource(
            dataType: project,
            operationTypes: [],
            subResources: [ApiRestResource(dataType: item, operationTypes: [], subOperations: [docs])],
        )
        let services = resource.generateDefinitions(parentPathParams: [tenant])

        let operation = try #require(services.last?.operations.first)
        #expect(operation.parameters.map(\.rawName) == ["X-Tenant"])
        // Servers cannot serve another host's URL, so they accept the contract and leave the operation out.
        let files = try target.files(package(services))
        #expect(files.contains { $0.value.contains("X-Tenant") } == Target.clients.contains(target))
    }
}
