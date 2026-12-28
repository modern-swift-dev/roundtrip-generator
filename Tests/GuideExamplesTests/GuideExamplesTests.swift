// The examples keep the guide's formatting, word for word.
// swiftformat:disable all
// swiftlint:disable all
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

/// Compiles and generates the contract examples of `docs/api-generation.md`.
///
/// Every Swift example of the guide appears here word for word, without its imports. When you add or change one, copy it into a
/// test below and generate it, or list it in `applicationExamples` when it only uses generated code.
final class GuideExamplesTests {
    /// The first lines of the guide's Swift examples that contain no contract.
    private static let applicationExamples = [
        "// api-generator/Package.swift",
        "// GeneratedApi/Package.swift",
        "let events = try await api.generateReport(request: .init(body: reportRequest))",
        "var isComplete = false",
        "let channel = try await api.chat(request: .init(roomId: \"lobby\", nickname: \"ada\"))",
        "let api = ShowcaseWebSocketsApi(client: client, incomingMessageBufferSize: 256)",
        "let client = KtorRestClient(",
        "app.generatedBodyLimits = GeneratedBodyLimits(json: \"2mb\", upload: \"50mb\")",
        "struct TokenSecurity: GeneratedSecurityMiddleware {",
        "func generateReport(_ request: ShowcaseEventStreamsGenerateReportOperationRequest) async throws",
        "app.generatedEventStreams = GeneratedEventStreamConfiguration(keepAliveInterval: 5)",
        "func chat(",
        "app.generatedMessageChannels = GeneratedMessageChannelConfiguration(pingInterval: 30, maxMessageSize: 64 * 1024, incomingBufferSize: 16)"
    ]

    private let scratch = FileManager.default.temporaryDirectory.resolvingSymlinksInPath().appendingPathComponent(UUID().uuidString)

    deinit {
        try? FileManager.default.removeItem(at: scratch)
    }

    @Test func `every contract example of the guide is in this file`() throws {
        let repository = Foundation.URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let guide = try String(contentsOf: repository.appendingPathComponent("docs/api-generation.md"), encoding: .utf8)
        let tests = try Self.normalized(String(contentsOfFile: #filePath, encoding: .utf8))
        let examples = guide.matches(of: /(?ms)^```swift\n(.*?)^```$/).map { String($0.1) }
        #expect(!examples.isEmpty)
        for example in examples where !Self.applicationExamples.contains(where: example.hasPrefix) {
            // Paragraph by paragraph, so a test can use a value the example only shows.
            for paragraph in example.components(separatedBy: "\n\n").map(Self.normalized) where !paragraph.isEmpty {
                #expect(tests.contains(paragraph), "Copy this example of the guide into a test here, and generate it:\n\(paragraph)")
            }
        }
    }

    @Test func `first api definition`() throws {
        let output = URL(fileURLWithPath: "../ios-app/GeneratedApi/Sources/Api")

        let user = ApiTypeSchema.object("User") {
            ApiModelProperty.string("name")
            ApiModelProperty.string("email").optional
        }

        let createUser = ApiTypeSchema.object(
            typeName: "CreateUserRequest",
            properties: [
                .string("name"),
                .string("email")
            ]
        )

        let usersDefinition = ApiService(
            name: "Users",
            operations: [
                .get(
                    name: "get",
                    path: .relative("/users/{user_id}"),
                    security: .secured,
                    parameters: [
                        .path("user_id", .int64(), propertyName: "userId")
                    ],
                    response: user.asRef
                ),
                .post(
                    name: "create",
                    path: .relative("/users"),
                    security: .secured,
                    request: createUser.asRef,
                    response: user.asRef,
                    acceptableStatuses: [200, 201]
                )
            ],
            references: [
                user,
                createUser
            ]
        )

        let package = ApiPackage(
            name: "Example",
            targetDirUrl: output,
            modules: [
                ApiModule(name: "Admin", definitions: [usersDefinition])
            ]
        )

        try ApiPackageGenerator(package: package).write()
        try generate(package)
    }

    @Test func `strict enums`() throws {
        let uploadState = ApiTypeSchema.stringEnum(typeName: "UploadState", values: [(name: "queued", rawName: "queued")], supportGarbage: false)
        let state = ApiModelProperty.stringEnum("state", values: ["queued", "stored"], supportGarbage: false)
        let upload = ApiTypeSchema.object("Job") { state }
        try generate([.get(name: "get", path: .relative("/upload"), response: upload.asRef), .get(name: "state", path: .relative("/state"), response: uploadState.asRef)], references: [upload, uploadState])
    }

    @Test func `typed collection builders`() throws {
        let output = scratch
        let auditProperties: [ApiModelProperty] = [.date("created_at")]
        let includeAudit = true

        let project = ApiTypeSchema.object("Project") {
            .string("name")
            if includeAudit {
                auditProperties
            }
        }

        let projects = ApiService(name: "Projects", references: [project]) {
            .get(name: "list", path: .relative("/projects"), response: .array(project.asRef))
        }

        let module = ApiModule(name: "Admin") {
            projects
        }

        let package = ApiPackage(name: "Example", targetDirUrl: output) {
            module
        }
        try generate(package)
    }

    @Test func `model ownership`() throws {
        let user = ApiTypeSchema.object("User") { .string("name") }
        let users = ApiService(name: "Users", references: [user]) {
            .get(name: "get", path: .relative("/users"), response: user.asRef)
        }
        try generate(ApiPackage(name: "Example", targetDirUrl: scratch) { ApiModule(name: "Admin") { users } })
    }

    @Test func `type mappings`() throws {
        let options = TypeScriptGeneratorOptions()
            .mapping(.init(
                apiTypeName: "ExternalUser",
                typeScriptType: "ExternalUser",
                imports: ["import type { ExternalUser } from \"domain-models\";"]
            ))
        let external = ApiTypeSchema.reference(typeName: "ExternalUser", strict: false)
        let package = self.package([.get(name: "get", path: .relative("/user"), response: external)])
        _ = try TypeScriptApiPackageGenerator(package: package, options: options).generatedFiles()
    }

    @Test func `preview`() throws {
        let package = self.package([.get(name: "get", path: .relative("/user"))])
        let generator = ApiPackageGenerator(package: package)
        for file in try generator.generatedFiles() {
            print(file.relativePath)
        }
        try generator.write(outputPolicy: .replaceManagedFiles)
    }

    @Test func `manual operations`() throws {
        let receipt = ApiTypeSchema.object(
            typeName: "UploadReceipt",
            properties: [
                .string("id"),
                .string("state")
            ]
        )

        let upload = ApiOperation.postMultipart(
            name: "uploadMultipart",
            path: .relative("/uploads/multipart"),
            security: .secured,
            parameters: [
                .query("compress", .bool(false)).optional,
                .header("X-Trace-Id", .string(), propertyName: "traceId").optional
            ],
            multiParts: [
                "file",
                "metadata"
            ],
            response: receipt.asRef,
            acceptableStatuses: [200, 201]
        )
        let configured =
        upload
            .withOptionalMultipartParts(["metadata"])
            .withTextMultipartParts(["metadata"])
            .withRepeatedMultipartParts(["file"])
            .withMaxMultipartParts(["file": 5])
        try generate([configured], references: [receipt])
        try generate([upload], references: [receipt])
    }

    @Test func `statuses with their own response`() throws {
        let report = ApiTypeSchema.object("Report") { ApiModelProperty.string("text") }
        let progress = ApiTypeSchema.object("Progress") { ApiModelProperty.int32("percent") }
        let conflict = ApiTypeSchema.object("Conflict") { ApiModelProperty.string("reason") }

        let read =
            ApiOperation.get(
                name: "read",
                path: .relative("/reports/{id}"),
                security: .unsecured,
                parameters: [.path("id", .string())],
                response: report.asRef,
                acceptableStatuses: [200, 202],
                publicErrors: [.init(status: 409, response: .json(conflict.asRef))]
            )
            .withSuccessResponse(status: 202, response: .json(progress.asRef), requiredHeaders: ["Retry-After"])
        try generate([read], references: [report, progress, conflict])
    }

    @Test func `idempotency keys`() throws {
        let message = ApiTypeSchema.object("Message") { .string("text") }
        let projectId = ApiParameter.path("project_id", .int64())
        let archive = ApiOperation.post(name: "archive", path: .relative("/projects/{project_id}/archive"), parameters: [projectId], request: nil)
            .idempotent()          // the key is required

        let notify = ApiOperation.post(name: "notify", path: .relative("/notifications"), request: message.asRef)
            .idempotent(.optional) // the key may be omitted
        try generate([archive, notify], references: [message])
    }

    @Test func `rest resource shorthand`() throws {
        let project = ApiTypeSchema.object(
            typeName: "Project",
            properties: [
                .string("name"),
                .string("description").optional
            ]
        )

        let adminModule = ApiRestResourceGroup(
            name: "Admin",
            resources: [
                ApiRestResource(
                    dataType: project,
                    metadataProperties: [
                        .date("createdAt"),
                        .date("updatedAt")
                    ]
                )
            ]
        )
        .module()
        try generate(ApiPackage(name: "Example", targetDirUrl: scratch, modules: [adminModule]))
    }

    @Test func `rest resource configuration`() throws {
        let user = ApiTypeSchema.object("User") { .string("name") }
        let users = ApiRestResource(
            dataType: user,
            identifier: .uuid("id", pathParameterName: "user_id"),
            operationTypes: .readOnly,
            path: "/users",
            security: .secured
        )
        try generate(ApiPackage(name: "Example", targetDirUrl: scratch, modules: [ApiRestResourceGroup(name: "Admin", resources: [users]).module()]))
    }

    @Test func `multiple targets from one model`() throws {
        let adminModule = ApiModule(name: "Admin", definitions: [])
        let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)

        let basePackage = ApiPackage(
            name: "Example",
            targetDirUrl: root.appendingPathComponent("generated/swift"),
            modules: [
                adminModule
            ]
        )

        try ApiPackageGenerator(package: basePackage).write()

        let typeScriptPackage = basePackage.output(
            to: root.appendingPathComponent("generated/typescript")
        )

        try TypeScriptApiPackageGenerator(
            package: typeScriptPackage,
            options: TypeScriptGeneratorOptions(
                packageName: "example-api",
                packageVersion: "1.0.0",
                flavor: .tanStackQuery
            )
        ).write()

        let openApiPackage = basePackage.output(
            to: root.appendingPathComponent("generated/openapi")
        )

        try OpenApiYamlPackageGenerator(
            package: openApiPackage,
            options: OpenApiYamlGeneratorOptions(
                title: "Example API",
                version: "1.0.0",
                servers: ["https://api.example.com"]
            )
        ).write()
    }

    @Test func `api majors`() throws {
        let category = ApiTypeSchema.object("Category") { .string("name") }
        let productV1 = ApiTypeSchema.object("Product") { .string("name") }
        let productV2 = ApiTypeSchema.object("Product") { .string("title") }
        let productId = ApiParameter.path("product_id", .int64())
        let catalog = ApiModule(name: "Catalog", definitions: [
            ApiService(name: "Products", operations: [
                // Unchanged between majors: one declaration, one set of types.
                .get(name: "listCategories", path: .relative("/categories"), response: .array(category.asRef))
                    .versioned(.v1, .v2),
                // Changed incompatibly in v2: one operation per major, each with its own types.
                .get(name: "get", path: .relative("/products/{product_id}"), parameters: [productId], response: productV1.asRef)
                    .versioned(.v1),
                .get(name: "get", path: .relative("/products/{product_id}"), parameters: [productId], response: productV2.asRef)
                    .versioned(.v2)
            ], references: [productV1, productV2])
        ], references: [category])

        let root = scratch
        let basePackage = ApiPackage(name: "Example", targetDirUrl: root, modules: [catalog])
        let v2 = basePackage.major(.v2), v1 = basePackage.major(.v1)
        let shared = root.appendingPathComponent("app/shared")
        try KotlinApiPackageGenerator(package: v2.output(to: shared), options: .existingProject(basePackage: "com.example.api")).write()
        try KotlinApiPackageGenerator(
            package: v1.output(to: shared),
            options: .existingProject(basePackage: "com.example.apiv1", runtimePackage: "com.example.api", objCNamePrefix: "V1")
        ).write()

        let web = root.appendingPathComponent("web")
        try TypeScriptApiPackageGenerator(package: v2.output(to: web), options: .existingProject(sourceDirectory: "src/api")).write()
        try TypeScriptApiPackageGenerator(
            package: v1.output(to: web),
            options: .existingProject(sourceDirectory: "src/api/v1", runtimeModule: "../runtime.js")
        ).write()

        #expect(try !SwiftVaporApiPackageGenerator(package: basePackage).generatedFiles().isEmpty)
        #expect(try !KotlinSpringBootApiPackageGenerator(package: basePackage).generatedFiles().isEmpty)
        #expect(try !TypeScriptBackendApiPackageGenerator(package: basePackage).generatedFiles().isEmpty)
    }

    @Test func `existing projects`() throws {
        let root = scratch
        let basePackage = package([.get(name: "get", path: .relative("/user"))])
        try TypeScriptApiPackageGenerator(
            package: basePackage.output(to: root.appendingPathComponent("web-app")),
            options: .existingProject(sourceDirectory: "src/api", flavor: .tanStackQuery)
        ).write()
    }

    @Test func `generator options`() throws {
        let package = self.package([.get(name: "get", path: .relative("/user"))])
        let kotlinPackage = package.output(to: scratch.appendingPathComponent("kotlinPackage"))
        try KotlinApiPackageGenerator(
            package: kotlinPackage,
            options: KotlinGeneratorOptions(
                basePackage: "com.example.api",
                gradle: KotlinGradleOptions(
                    projectName: "example-api",
                    moduleName: "generated-api",
                    namespace: "com.example.api",
                    group: "com.example",
                    version: "1.0.0"
                ),
                generateRuntime: true,
                generateKoinModule: true
            )
        ).write()

        let androidPackage = package.output(to: scratch.appendingPathComponent("androidPackage"))
        try KotlinAndroidApiPackageGenerator(
            package: androidPackage,
            options: KotlinAndroidGeneratorOptions(
                basePackage: "com.example.api",
                gradle: KotlinAndroidGradleOptions(
                    projectName: "example-android-api",
                    moduleName: "generated-api",
                    group: "com.example",
                    version: "1.0.0",
                    artifactId: "example-android-api"
                ),
                generateRuntime: true,
                generateKoinModule: false,
                generateMocks: false
            )
        ).write()

        let backendPackage = package.output(to: scratch.appendingPathComponent("backendPackage"))
        try TypeScriptBackendApiPackageGenerator(
            package: backendPackage,
            options: .standaloneProject(packageName: "example-backend")
        ).write()

        let typeScriptPackage = package.output(to: scratch.appendingPathComponent("typeScriptPackage"))
        try TypeScriptApiPackageGenerator(
            package: typeScriptPackage,
            options: TypeScriptGeneratorOptions(
                packageName: "@example/api",
                packageVersion: "1.0.0",
                sourceDirectory: "src/generated",
                flavor: .tanStackQuery
            )
        ).write()

        let vaporPackage = package.output(to: scratch.appendingPathComponent("vaporPackage"))
        try SwiftVaporApiPackageGenerator(
            package: vaporPackage,
            options: SwiftVaporGeneratorOptions(
                appName: "ExampleApi",
                moduleName: "App",
                generatePackage: true,
                generateRunTarget: true,
                generateDockerfile: true
            )
        ).write()

        let springPackage = package.output(to: scratch.appendingPathComponent("springPackage"))
        try KotlinSpringBootApiPackageGenerator(
            package: springPackage,
            options: KotlinSpringBootGeneratorOptions(
                basePackage: "com.example.api",
                applicationName: "ExampleApiApplication",
                gradle: KotlinSpringBootGradleOptions(
                    projectName: "example-api",
                    group: "com.example",
                    version: "1.0.0"
                ),
                generateApplication: true,
                generateRuntime: true
            )
        ).write()

        let openApiPackage = package.output(to: scratch.appendingPathComponent("openApiPackage"))
        try OpenApiYamlPackageGenerator(
            package: openApiPackage,
            options: OpenApiYamlGeneratorOptions(
                title: "Example API",
                version: "1.0.0",
                servers: [
                    "https://api.example.com"
                ],
                fileName: "openapi.yaml"
            )
        ).write()
    }

    @Test func `internal operations and modules`() throws {
        let syncState = ApiTypeSchema.object("SyncState") { .string("cursor") }
        let probes =
        ApiModule(name: "Probes", definitions: [
            ApiService(name: "Health", operations: [.get(name: "probe", path: .relative("/probe"))])
        ]).internal()
        let sync =
        ApiOperation.get(name: "syncState", path: .relative("/sync"), response: syncState.asRef).internal()
        let module = ApiModule(name: "Admin", definitions: [ApiService(name: "Sync", operations: [sync], references: [syncState])])
        try generate(ApiPackage(name: "Example", targetDirUrl: scratch, modules: [probes, module]))
    }

    /// Shadows `Foundation.URL.init(fileURLWithPath:)`, so the examples write into the scratch directory.
    private func URL(fileURLWithPath _: String) -> Foundation.URL {
        scratch
    }

    private func package(_ operations: [ApiOperation], references: [ApiTypeSchema] = []) -> ApiPackage {
        ApiPackage(name: "Example", targetDirUrl: scratch, modules: [
            ApiModule(name: "Admin", definitions: [ApiService(name: "Users", operations: operations, references: references)])
        ])
    }

    private func generate(_ operations: [ApiOperation], references: [ApiTypeSchema]) throws {
        try generate(package(operations, references: references))
    }

    /// Generates the package for all eight targets, without writing.
    private func generate(_ package: ApiPackage) throws {
        #expect(try !ApiPackageGenerator(package: package).generatedFiles().isEmpty)
        #expect(try !SwiftVaporApiPackageGenerator(package: package).generatedFiles().isEmpty)
        #expect(try !KotlinApiPackageGenerator(package: package).generatedFiles().isEmpty)
        #expect(try !KotlinAndroidApiPackageGenerator(package: package).generatedFiles().isEmpty)
        #expect(try !KotlinSpringBootApiPackageGenerator(package: package).generatedFiles().isEmpty)
        #expect(try !TypeScriptApiPackageGenerator(package: package).generatedFiles().isEmpty)
        #expect(try !TypeScriptBackendApiPackageGenerator(package: package).generatedFiles().isEmpty)
        #expect(try !OpenApiYamlPackageGenerator(package: package).generatedFiles().isEmpty)
    }

    @Test func `recursive models`() throws {
        let categoryID = UUID()
        let category = ApiTypeSchema.object(typeName: "Category", properties: [
            .string("name"),
            .array("children", of: .reference(typeName: "Category", uuid: categoryID))
        ], uuid: categoryID)
        try generate([.get(name: "get", path: .relative("/category"), response: category.asRef)], references: [category])
    }

    /// The code lines without indentation, blank lines and imports, each between line breaks.
    private static func normalized(_ code: String) -> String {
        code.split(separator: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && !$0.hasPrefix("import ") }
            .map { "\n" + $0 + "\n" }
            .joined()
    }
}
