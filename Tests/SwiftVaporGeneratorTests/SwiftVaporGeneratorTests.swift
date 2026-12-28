import Foundation
import GeneratorModels
@testable import SwiftVaporGenerator
import Testing

@Suite(.serialized) struct SwiftVaporGeneratorTests {
    @Test func `options expose defaults`() {
        let options = SwiftVaporGeneratorOptions()

        #expect(options.appName == "GeneratedApi")
        #expect(options.moduleName == "App")
        #expect(options.swiftToolsVersion == "6.4")
        #expect(options.vaporVersion == "4.122.4")
        #expect(options.additionalPackageDependencies.isEmpty)
        #expect(options.additionalTargetDependencies.isEmpty)
        #expect(options.generatePackage)
        #expect(options.generateRunTarget)
        #expect(options.generateDockerfile)
        #expect(options.overwritePolicy == .replaceManagedFiles)
    }

    @Test func `generated project includes manifest runtime routes and services`() throws {
        let files = try SwiftVaporApiPackageGenerator(package: testPackage()).generatedFiles()
        let paths = Set(files.map(\.relativePath))
        let output = files.map(\.contents).joined(separator: "\n")

        #expect(paths.contains("Package.swift"))
        #expect(paths.contains("Dockerfile"))
        #expect(paths.contains("Sources/Run/main.swift"))
        #expect(paths.contains("Sources/App/configure.swift"))
        #expect(paths.contains("Sources/App/routes.generated.swift"))
        #expect(paths.contains("Sources/App/Generated/Runtime/VaporApiRuntime.generated.swift"))
        #expect(paths.contains("Sources/App/Generated/Services/AdminUsersService.generated.swift"))
        #expect(paths.contains("Sources/App/Generated/Controllers/AdminUsersController.generated.swift"))
        #expect(paths.contains("Sources/App/Generated/Requests/AdminUsersCreateOperationRequest.generated.swift"))
        #expect(paths.contains("Sources/App/Generated/Models/AdminUsersUser.generated.swift"))

        #expect(output.contains(".package(url: \"https://github.com/vapor/vapor.git\", from: \"4.122.4\")"))
        #expect(output.contains("FROM swift:6.4 AS build"))
        #expect(output.contains("RUN swift build -c release"))
        #expect(output.contains("COPY --from=build /build/.build/release/Run ./Run"))
        #expect(output.contains("CMD [\"serve\", \"--hostname\", \"0.0.0.0\"]"))
        #expect(output.contains(".macOS(.v12)"))
        #expect(!output.contains(".macOS(.v15)"))
        #expect(output.contains("import Foundation"))
        #expect(output.contains("<Data>"))
        #expect(output.contains("DateFormatter"))
        #expect(output.contains("ISO8601DateFormatter"))
        #expect(!output.contains("CocoaError"))
        #expect(!output.contains("UniformTypeIdentifiers"))
        #expect(!output.contains("SLFoundation"))
        #expect(!output.contains("Yams"))
        #expect(output.contains("public struct GeneratedApiServices: Sendable"))
        #expect(output.contains("public protocol AdminUsersService: Sendable"))
        #expect(output.contains("public struct NotImplementedAdminUsersService: AdminUsersService"))
        #expect(output.contains("try await self.security.requireAuthorization(securityRequest)"))
        #expect(output.contains("try await self.security.authorizeOptional(securityRequest)"))
        #expect(output.contains("try routes(app.routes, services: services, security: security)"))
        #expect(output.contains("_ routes: RoutesBuilder"))
        #expect(output.contains(").register(routes: routes)"))
    }

    @Test func `generated manifest includes additional dependencies`() throws {
        let manifest = try #require(
            SwiftVaporApiPackageGenerator(
                package: testPackage(),
                options: SwiftVaporGeneratorOptions(
                    additionalPackageDependencies: [
                        ".package(name: \"ExternalKit\", path: \"../ExternalKit\")"
                    ],
                    additionalTargetDependencies: [
                        ".product(name: \"ExternalKit\", package: \"ExternalKit\")"
                    ],
                ),
            ).generatedFiles().first {
                $0.relativePath == "Package.swift"
            },
        )

        #expect(manifest.contents.contains(".package(name: \"ExternalKit\", path: \"../ExternalKit\")"))
        #expect(manifest.contents.contains(".product(name: \"ExternalKit\", package: \"ExternalKit\")"))
    }

    @Test func `vapor generator rejects apple only imports`() {
        let operation = ApiOperation.get(
            name: "get",
            path: .relative("/widgets"),
            security: .unsecured,
            response: nil,
            extraImports: ["UniformTypeIdentifiers"],
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Widgets", operations: [operation])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )

        #expect(throws: SwiftVaporGeneratorError.unsupportedAppleFrameworkImport("UniformTypeIdentifiers")) {
            try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `vapor generator allows foundation imports`() throws {
        let externalType = ApiTypeSchema.reference(
            typeName: "DateInterval",
            strict: false,
            imports: ["Foundation"],
        )
        let operation = ApiOperation.get(
            name: "get",
            path: .relative("/widgets"),
            security: .unsecured,
            response: externalType,
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Widgets", operations: [operation])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )

        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        let service = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Services/AdminWidgetsService.generated.swift"
        })
        #expect(service.contents.contains("import Foundation"))
        #expect(service.contents.contains("GeneratedResponse<DateInterval>"))
    }

    @Test func `custom module name controls manifest and source paths`() throws {
        let files = try SwiftVaporApiPackageGenerator(
            package: testPackage(),
            options: SwiftVaporGeneratorOptions(moduleName: "Server"),
        ).generatedFiles()
        let paths = Set(files.map(\.relativePath))
        let manifest = try #require(files.first { $0.relativePath == "Package.swift" })
        let runFile = try #require(files.first { $0.relativePath == "Sources/Run/main.swift" })

        #expect(paths.contains("Sources/Server/configure.swift"))
        #expect(paths.contains("Sources/Server/routes.generated.swift"))
        #expect(paths.contains("Sources/Server/Generated/Runtime/VaporApiRuntime.generated.swift"))
        #expect(paths.contains("Sources/Server/Generated/Services/AdminUsersService.generated.swift"))
        #expect(!paths.contains { $0.hasPrefix("Sources/App/") })
        #expect(manifest.contents.contains(".library(name: \"Server\", targets: [\"Server\"])"))
        #expect(manifest.contents.contains("name: \"Server\""))
        #expect(runFile.contents.contains("import Server"))
    }

    @Test func `generated manifest omits run target when disabled`() throws {
        let files = try SwiftVaporApiPackageGenerator(
            package: testPackage(),
            options: SwiftVaporGeneratorOptions(generateRunTarget: false),
        ).generatedFiles()
        let paths = Set(files.map(\.relativePath))
        let manifest = try #require(files.first { $0.relativePath == "Package.swift" })

        #expect(!paths.contains("Sources/Run/main.swift"))
        #expect(!paths.contains("Dockerfile"))
        #expect(!manifest.contents.contains(".executable(name: \"Run\""))
        #expect(!manifest.contents.contains(".executableTarget("))
        #expect(manifest.contents.contains(".library(name: \"App\", targets: [\"App\"])"))
        #expect(manifest.contents.contains("name: \"App\""))
    }

    @Test func `operation imports are emitted in route files`() throws {
        let externalType = ApiTypeSchema.reference(
            typeName: "ExternalKit.Widget",
            strict: false,
            imports: ["ExternalKit"],
        )
        let operation = ApiOperation.post(
            name: "create",
            path: .relative("/widgets"),
            security: .unsecured,
            request: externalType,
            response: externalType,
            extraImports: ["OperationKit"],
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Widgets", operations: [operation])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )
        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        let request = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Requests/AdminWidgetsCreateOperationRequest.generated.swift"
        })
        let service = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Services/AdminWidgetsService.generated.swift"
        })
        let controller = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Controllers/AdminWidgetsController.generated.swift"
        })

        for file in [request, service, controller] {
            #expect(file.contents.contains("import ExternalKit"))
            #expect(file.contents.contains("import OperationKit"))
            #expect(file.contents.contains("ExternalKit.Widget"))
            #expect(!file.contents.contains("ExternalKitWidget"))
        }
    }

    @Test func `package imports are emitted in vapor files`() throws {
        let widget = ApiTypeSchema.object(
            typeName: "Widget",
            properties: [.string("name")],
        )
        let operation = ApiOperation.post(
            name: "create",
            path: .relative("/widgets"),
            security: .unsecured,
            request: widget.asRef,
            response: widget.asRef,
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Widgets", operations: [operation], references: [widget])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: ["SharedKit"],
        )
        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        let model = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Models/AdminWidgetsWidget.generated.swift"
        })
        let request = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Requests/AdminWidgetsCreateOperationRequest.generated.swift"
        })
        let service = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Services/AdminWidgetsService.generated.swift"
        })
        let controller = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Controllers/AdminWidgetsController.generated.swift"
        })

        for file in [model, request, service, controller] {
            #expect(file.contents.contains("import SharedKit"))
        }
    }

    @Test func `common references resolve without generating vapor models`() throws {
        let sharedThing = ApiTypeSchema.object(
            typeName: "SharedThing",
            properties: [.string("name")],
        )
        let operations = [
            ApiOperation.get(
                name: "fetchResolved",
                path: .relative("/shared/resolved"),
                security: .unsecured,
                response: sharedThing.asRef,
            ),
            ApiOperation.get(
                name: "fetchByName",
                path: .relative("/shared/by-name"),
                security: .unsecured,
                response: .reference(typeName: "SharedThing"),
            )
        ]
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Shared", operations: operations)
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [sharedThing],
            imports: [],
        )

        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        let paths = Set(files.map(\.relativePath))
        let service = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Services/AdminSharedService.generated.swift"
        })

        #expect(!paths.contains("Sources/App/Generated/Models/SharedThing.generated.swift"))
        #expect(!paths.contains("Sources/App/Generated/Models/AdminSharedSharedThing.generated.swift"))
        #expect(service.contents.contains("GeneratedResponse<SharedThing>"))
    }

    @Test func `supplied dotted reference keeps qualified vapor type name`() throws {
        let externalWidget = ApiTypeSchema.reference(
            typeName: "ExternalKit.Widget",
            strict: false,
            imports: ["ExternalKit"],
        )
        let commonWrapper = ApiTypeSchema.object(
            typeName: "CommonWrapper",
            properties: [
                .object("widget", of: externalWidget)
            ],
        )
        let localWidget = ApiTypeSchema.object(
            typeName: "LocalWidget",
            properties: [
                .object("widget", of: externalWidget)
            ],
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [],
            referencedModules: [],
            references: [localWidget],
            commonReferences: [commonWrapper],
            imports: [],
        )

        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        let model = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Models/LocalWidget.generated.swift"
        })

        #expect(model.contents.contains("import ExternalKit"))
        #expect(model.contents.contains("widget: ExternalKit.Widget"))
        #expect(!model.contents.contains("ExternalKitWidget"))
    }

    @Test func `referenced modules are not generated as vapor routes`() throws {
        let referencedAccount = ApiTypeSchema.object(
            typeName: "Account",
            properties: [.string("name")],
        )
        let localOperation = ApiOperation.get(
            name: "local",
            path: .relative("/local"),
            security: .unsecured,
            response: referencedAccount.asRef,
        )
        let localByNameOperation = ApiOperation.get(
            name: "localByName",
            path: .relative("/local/by-name"),
            security: .unsecured,
            response: .reference(typeName: "Account"),
        )
        let referencedOperation = ApiOperation.get(
            name: "remote",
            path: .relative("/remote"),
            security: .unsecured,
            response: referencedAccount.asRef,
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Local", definitions: [
                    ApiService(name: "Users", operations: [localOperation, localByNameOperation])
                ])
            ],
            referencedModules: [
                ApiModule(name: "Parent", definitions: [
                    ApiService(name: "Accounts", operations: [referencedOperation], references: [referencedAccount])
                ])
            ],
            references: [],
            commonReferences: [],
            imports: [],
        )

        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        let paths = Set(files.map(\.relativePath))
        let routes = try #require(files.first { $0.relativePath == "Sources/App/routes.generated.swift" })
        let service = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Services/LocalUsersService.generated.swift"
        })

        #expect(paths.contains("Sources/App/Generated/Services/LocalUsersService.generated.swift"))
        #expect(paths.contains("Sources/App/Generated/Controllers/LocalUsersController.generated.swift"))
        #expect(!paths.contains("Sources/App/Generated/Services/ParentAccountsService.generated.swift"))
        #expect(!paths.contains("Sources/App/Generated/Controllers/ParentAccountsController.generated.swift"))
        #expect(!paths.contains("Sources/App/Generated/Requests/ParentAccountsRemoteOperationRequest.generated.swift"))
        #expect(!paths.contains("Sources/App/Generated/Models/LocalUsersAccount.generated.swift"))
        #expect(!paths.contains("Sources/App/Generated/Models/ParentAccountsAccount.generated.swift"))
        #expect(routes.contents.contains("public let localUsersService: any LocalUsersService"))
        #expect(!routes.contents.contains("parentAccountsService"))
        #expect(service.contents.contains("GeneratedResponse<ParentAccountsAccount>"))
    }

    @Test func `class models preserve reference semantics and drop implicit sendable`() throws {
        let session = ApiTypeSchema.object(
            typeName: "Session",
            properties: [.string("token")],
            isValueType: false,
        )
        let operation = ApiOperation.post(
            name: "create",
            path: .relative("/sessions"),
            security: .unsecured,
            request: session.asRef,
            response: session.asRef,
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Sessions", operations: [operation], references: [session])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )
        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        let model = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Models/AdminSessionsSession.generated.swift"
        })
        let request = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Requests/AdminSessionsCreateOperationRequest.generated.swift"
        })
        let service = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Services/AdminSessionsService.generated.swift"
        })
        let runtime = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Runtime/VaporApiRuntime.generated.swift"
        })

        #expect(model.contents.contains("public class AdminSessionsSession: Codable"))
        #expect(!model.contents.contains("public struct AdminSessionsSession"))
        #expect(!model.contents.contains("AdminSessionsSession: Codable, Sendable"))
        #expect(request.contents.contains("public struct AdminSessionsCreateOperationRequest {"))
        #expect(!request.contents.contains("public struct AdminSessionsCreateOperationRequest: Sendable"))
        #expect(service.contents.contains("GeneratedResponse<AdminSessionsSession>"))
        #expect(runtime.contents.contains("public struct GeneratedResponse<Value>"))
        #expect(runtime.contents.contains("public var headers: HTTPHeaders"))
        #expect(runtime.contents.contains("Response(status: response.status, headers: response.headers)"))
        #expect(runtime.contents.contains("public var count: Int?"))
        #expect(runtime.contents.contains("public var hasNext: Bool"))
        #expect(runtime.contents.contains("extension GeneratedResponse: Sendable where Value: Sendable"))
        #expect(runtime.contents.contains("private static let dateFormatters = DateFormatters()"))
        #expect(runtime.contents.contains("DateFormatter"))
        #expect(runtime.contents.contains("ISO8601DateFormatter"))
    }

    @Test func `generated routes cover supported request and response shapes`() throws {
        let files = try SwiftVaporApiPackageGenerator(package: testPackage()).generatedFiles()
        let output = files.map(\.contents).joined(separator: "\n")

        #expect(output.contains("routes.on(.GET, .constant(\"admin\"), .constant(\"users\"), .parameter(\"user_id\"), use: get)"))
        #expect(output.contains("routes.on(.POST, .constant(\"admin\"), .constant(\"users\"), body: .stream, use: create)"))
        #expect(output.contains("routes.on(.POST, .constant(\"admin\"), .constant(\"users\"), .constant(\"binary\"), body: .stream, use: uploadBinary)"))
        #expect(output.contains("routes.on(.POST, .constant(\"admin\"), .constant(\"users\"), .constant(\"file\"), body: .stream, use: uploadFile)"))
        #expect(output.contains("routes.on(.POST, .constant(\"admin\"), .constant(\"users\"), .constant(\"multipart\"), body: .stream, use: uploadMultipart)"))
        #expect(output.contains("Skipped followRuntimeUrl: runtime paths cannot be registered by a backend."))

        #expect(output.contains("let body = try GeneratedBodyReader.json(AdminUsersUser.self, from: req)"))
        #expect(output.contains("let body = try GeneratedBodyReader.data(from: req, expectedContentType: \"application/octet-stream\")"))
        #expect(output.contains("let body = try GeneratedBodyReader.data(from: req)\n"))
        #expect(output.contains("let multipartForm = try GeneratedMultipartForm(request: req)"))
        #expect(output.contains("let apiKey = try GeneratedRequestValueParser.requiredString(requestHeaders[\"Authorization\"], name: \"Authorization\")"))
        #expect(!output.contains("apiKey = (GeneratedRequestValueParser.optionalString(requestHeaders[\"Authorization\"])) ?? \"\""))
        #expect(!output.contains("GeneratedResponseEncoder.yaml"))
        #expect(output.contains("try GeneratedResponseEncoder.binary(serviceResponse, contentType: \"application/zip\", validStatusCodes: [200, 201, 204])"))
        #expect(output.contains("try GeneratedResponseEncoder.empty(serviceResponse, validStatusCodes: [200, 204, 205])"))
    }

    @Test func `repeated multipart parts are lists`() throws {
        let upload = ApiOperation.postMultipart(
            name: "upload",
            path: .relative("/upload"),
            security: .unsecured,
            multiParts: ["file", "receipts", "photos"],
            response: nil,
        )
        .withRepeatedMultipartParts(["receipts", "photos"])
        .withMaxMultipartParts(["receipts": 5])
        let output = try SwiftVaporApiPackageGenerator(package: ApiPackage(name: "Live", targetDirUrl: FileManager.default.temporaryDirectory, modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Files", operations: [upload])])
        ])).generatedFiles().map(\.contents).joined(separator: "\n")

        #expect(output.contains("init(file: GeneratedMultipartPart? = nil, receipts: [GeneratedMultipartPart] = [], photos: [GeneratedMultipartPart] = [])"))
        #expect(output.contains("file: multipartForm.part(\"file\")"))
        #expect(output.contains("receipts: try multipartForm.parts(\"receipts\", maximum: 5)"))
        #expect(output.contains("photos: try multipartForm.parts(\"photos\")"))
    }

    @Test func `route literals use explicit path components`() throws {
        let operation = ApiOperation.get(
            name: "lookup",
            path: .relative("/files/:literal/*/**/{file_id}"),
            security: .unsecured,
            parameters: [
                .path("file_id", .string(), propertyName: "fileId")
            ],
            response: nil,
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Files", operations: [operation])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )
        let controller = try #require(
            SwiftVaporApiPackageGenerator(package: package).generatedFiles().first {
                $0.relativePath == "Sources/App/Generated/Controllers/AdminFilesController.generated.swift"
            },
        )

        #expect(controller.contents.contains("routes.on(.GET, .constant(\"files\"), .constant(\":literal\"), .constant(\"*\"), .constant(\"**\"), .parameter(\"file_id\"), use: lookup)"))
        #expect(controller.contents.contains("let fileId = try GeneratedRequestValueParser.requiredString(req.parameters.get(\"file_id\"), name: \"file_id\")"))
    }

    @Test func `a placeholder in a part of a segment is refused`() {
        let operation = ApiOperation.get(
            name: "download",
            path: .relative("/files/{name}.json"),
            security: .unsecured,
            parameters: [.path("name", .string())],
        )
        let package = ApiPackage(name: "Test", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Admin", definitions: [ApiService(name: "Files", operations: [operation])])
        ])

        #expect(throws: ApiValidationError.failed(
            "Swift Vapor operation Admin.Files.Download has a placeholder that is only a part of a segment of its path /files/{name}.json; Vapor matches whole segments",
        )) {
            try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `enum parameter defaults use declared cases`() throws {
        let visibility = ApiTypeSchema.stringEnum(
            typeName: "Visibility",
            values: [
                (name: "Public", rawName: "public"),
                (name: "Private", rawName: "private")
            ],
        )
        let score = ApiTypeSchema.intEnum(
            typeName: "Score",
            values: [
                (name: "Low", rawValue: 10),
                (name: "High", rawValue: 100)
            ],
        )
        let operation = ApiOperation.get(
            name: "list",
            path: .relative("/items"),
            security: .unsecured,
            parameters: [
                .query("visibility", .stringEnumValue(type: visibility.asRef, defaultValue: "public")).optional,
                .query("visibilities", .stringEnumArray(type: visibility.asRef, defaultValues: ["private", "public"])).optional,
                .query("score", .intEnumValue(type: score.asRef, defaultValue: 100)).optional,
                .query("scores", .intEnumArray(type: score.asRef, defaultValues: [10, 100])).optional
            ],
            response: nil,
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(
                        name: "Items",
                        operations: [operation],
                        references: [visibility, score],
                    )
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )
        let controller = try #require(
            SwiftVaporApiPackageGenerator(package: package).generatedFiles().first {
                $0.relativePath == "Sources/App/Generated/Controllers/AdminItemsController.generated.swift"
            },
        )

        #expect(controller.contents.contains("?? .`public`"))
        #expect(controller.contents.contains("?? [.`private`, .`public`]"))
        #expect(controller.contents.contains("?? .high"))
        #expect(controller.contents.contains("?? [.low, .high]"))
        #expect(!controller.contents.contains("(rawValue:"))
        #expect(!controller.contents.contains(")!"))
    }

    @Test func `typed json responses keep declared bodyless statuses for encoding`() throws {
        let payload = ApiTypeSchema.object(typeName: "Payload", properties: [.string("value")])
        let operation = ApiOperation.get(
            name: "fetch",
            path: .relative("/payload"),
            security: .unsecured,
            response: payload.asRef,
            acceptableStatuses: [100, 200, 204],
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Payload", operations: [operation], references: [payload])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )
        let controller = try #require(
            SwiftVaporApiPackageGenerator(package: package).generatedFiles().first {
                $0.relativePath == "Sources/App/Generated/Controllers/AdminPayloadController.generated.swift"
            },
        )

        #expect(controller.contents.contains("try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [100, 200, 204])"))
    }

    @Test func `absolute operation paths are skipped for backend routes`() throws {
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Exports", operations: [
                        .get(
                            name: "export",
                            path: .absolute("https://api.example.com/admin/export"),
                            security: .unsecured,
                            response: nil,
                        )
                    ])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )
        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        let paths = Set(files.map(\.relativePath))
        let controller = try #require(
            files.first {
                $0.relativePath == "Sources/App/Generated/Controllers/AdminExportsController.generated.swift"
            },
        )
        let service = try #require(
            files.first {
                $0.relativePath == "Sources/App/Generated/Services/AdminExportsService.generated.swift"
            },
        )

        #expect(!controller.contents.contains("routes.on(.GET, \"admin\", \"export\""))
        #expect(controller.contents.contains("// Skipped export: absolute paths cannot be registered by a backend."))
        #expect(!controller.contents.contains("private func export"))
        #expect(!service.contents.contains("func export"))
        #expect(!paths.contains("Sources/App/Generated/Requests/AdminExportsExportOperationRequest.generated.swift"))
    }

    @Test func `required user api key parameter keeps default value`() throws {
        let operation = ApiOperation.get(
            name: "lookup",
            path: .relative("/lookup"),
            security: .unsecured,
            parameters: [
                .query("api_key", .string("demo"), propertyName: "apiKey")
            ],
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Keys", operations: [operation])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )
        let controller = try #require(
            SwiftVaporApiPackageGenerator(package: package).generatedFiles().first {
                $0.relativePath == "Sources/App/Generated/Controllers/AdminKeysController.generated.swift"
            },
        )

        #expect(controller.contents.contains("let apiKey = (try GeneratedRequestValueParser.optionalString(requestQuery.value(\"api_key\"))) ?? \"demo\""))
    }

    @Test func `generated runtime uses string dates and shared wrapper shapes`() throws {
        let runtime = try #require(
            SwiftVaporApiPackageGenerator(package: testPackage()).generatedFiles().first {
                $0.relativePath == "Sources/App/Generated/Runtime/VaporApiRuntime.generated.swift"
            },
        )

        #expect(runtime.contents.contains("description = try container.decode(String.self)"))
        #expect(runtime.contents.contains("try container.encode(description)"))
        #expect(runtime.contents.contains("public struct LocalizedData<Value: Codable>: Codable"))
        #expect(runtime.contents.contains("extension LocalizedData: Sendable where Value: Sendable"))
        #expect(runtime.contents.contains("public var values: [String: Value]"))
        #expect(runtime.contents.contains("public var results: [Value]"))
        #expect(!runtime.contents.contains("public typealias LocalizedData<T> = [String: T]"))
        #expect(!runtime.contents.contains("public var values: [Value]"))
        #expect(runtime.contents.contains("public var value: Value?"))
        #expect(runtime.contents.contains("public init(status: HTTPResponseStatus, headers: HTTPHeaders = HTTPHeaders())"))
        #expect(runtime.contents.contains("return Response(status: response.status, headers: response.headers)"))
        #expect(!runtime.contents.contains("import Yams"))
        #expect(!runtime.contents.contains("public static func yaml"))
        #expect(!runtime.contents.contains("application/x-yaml"))
        #expect(!runtime.contents.contains("YAMLEncoder"))
        #expect(runtime.contents.contains("!(100 ..< 200 ~= Int(status.code) || [204, 205, 304].contains(Int(status.code)))"))
        #expect(runtime.contents.contains("throw Abort(.badRequest, reason: \"Missing request body\")"))
        #expect(runtime.contents.contains("throw Abort(.unsupportedMediaType, reason: \"Expected Content-Type: \\(expectedContentType)\")"))
        #expect(runtime.contents.contains("validStatusCodes.contains(Int(status.code))"))
        #expect(runtime.contents.contains("throw Abort(.internalServerError, reason: \"Unexpected response status: \\(status.code)\")"))
    }

    @Test func `object models preserve imports defaults and identity conformance`() throws {
        let item = ApiTypeSchema.object(
            typeName: "Item",
            properties: [
                .int64("id", equatable: true, hashable: true),
                .string("title", initialValue: "Untitled"),
                .bool("enabled", initialValue: true),
                .url("callback_url", propertyName: "callbackUrl").optional,
                .object("external", of: .reference(typeName: "ExternalKit.Widget", strict: false, imports: ["ExternalKit"]))
            ],
            imports: ["ModelKit"],
        )
        let protocolHashableItem = ApiTypeSchema.object(
            typeName: "ProtocolHashableItem",
            properties: [
                .int64("id", equatable: true),
                .string("name")
            ],
            protocols: ["Hashable"],
        )
        let classHashableItem = ApiTypeSchema.object(
            typeName: "ClassHashableItem",
            properties: [
                .string("name")
            ],
            protocols: ["Hashable"],
            isValueType: false,
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [],
            referencedModules: [],
            references: [item, protocolHashableItem, classHashableItem],
            commonReferences: [],
            imports: [],
        )
        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        let model = try #require(
            files.first {
                $0.relativePath == "Sources/App/Generated/Models/Item.generated.swift"
            },
        )
        let protocolHashableModel = try #require(
            files.first {
                $0.relativePath == "Sources/App/Generated/Models/ProtocolHashableItem.generated.swift"
            },
        )
        let classHashableModel = try #require(
            files.first {
                $0.relativePath == "Sources/App/Generated/Models/ClassHashableItem.generated.swift"
            },
        )

        #expect(model.contents.contains("import ExternalKit"))
        #expect(model.contents.contains("import ModelKit"))
        #expect(model.contents.contains("public struct Item: Codable, Sendable, Equatable, Hashable"))
        #expect(model.contents.contains("public init(id: Int64, title: String = \"Untitled\", enabled: Bool = true, callbackUrl: URL? = nil, external: ExternalKit.Widget)"))
        #expect(!model.contents.contains("ExternalKitWidget"))
        #expect(model.contents.contains("public static func == (lhs: Item, rhs: Item) -> Bool {\n        lhs.id == rhs.id\n    }"))
        #expect(model.contents.contains("public func hash(into hasher: inout Hasher) {\n        hasher.combine(self.id)\n    }"))
        #expect(protocolHashableModel.contents.contains("public struct ProtocolHashableItem: Codable, Sendable, Equatable, Hashable"))
        #expect(protocolHashableModel.contents.contains("lhs.id == rhs.id"))
        #expect(protocolHashableModel.contents.contains("hasher.combine(self.id)"))
        #expect(classHashableModel.contents.contains("public class ClassHashableItem: Codable, Hashable"))
        #expect(classHashableModel.contents.contains("public static func == (lhs: ClassHashableItem, rhs: ClassHashableItem) -> Bool {\n        lhs === rhs\n    }"))
        #expect(classHashableModel.contents.contains("public func hash(into hasher: inout Hasher) {\n        hasher.combine(ObjectIdentifier(self))\n    }"))
    }

    @Test func `negative int enum cases use valid swift identifiers`() throws {
        let score = ApiTypeSchema.intEnum(
            typeName: "Score",
            values: [
                (name: nil, rawValue: -1),
                (name: nil, rawValue: 10)
            ],
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [],
            referencedModules: [],
            references: [score],
            commonReferences: [],
            imports: [],
        )
        let model = try #require(
            SwiftVaporApiPackageGenerator(package: package).generatedFiles().first {
                $0.relativePath == "Sources/App/Generated/Models/Score.generated.swift"
            },
        )

        #expect(model.contents.contains("case minusOne = -1"))
        #expect(model.contents.contains("case ten = 10"))
        #expect(!model.contents.contains("case _-1"))
    }

    @Test func `secured routes authorize before decoding request values`() throws {
        let controller = try #require(
            SwiftVaporApiPackageGenerator(package: testPackage()).generatedFiles().first {
                $0.relativePath == "Sources/App/Generated/Controllers/AdminUsersController.generated.swift"
            },
        )
        let securityRequestRange = try #require(controller.contents
            .range(of: "let securityRequest = GeneratedSecurityRequest(request: req, headers: requestHeaders, operationID: \"Admin.Users.Get\")"))
        let authorizationRange = try #require(controller.contents.range(of: "try await self.security.requireAuthorization(securityRequest)"))
        let pathDecodeRange = try #require(controller.contents.range(of: "let userId = try GeneratedRequestValueParser.required(req.parameters.get(\"user_id\"), name: \"user_id\", as: Int64.self)"))
        let createSecurityRequestRange = try #require(controller.contents
            .range(of: "let securityRequest = GeneratedSecurityRequest(request: req, headers: requestHeaders, operationID: \"Admin.Users.Create\")"))
        let optionalAuthorizationRange = try #require(controller.contents.range(of: "try await self.security.authorizeOptional(securityRequest)"))
        let bodyDecodeRange = try #require(controller.contents.range(of: "let body = try GeneratedBodyReader.json(AdminUsersUser.self, from: req)"))

        #expect(securityRequestRange.lowerBound < authorizationRange.lowerBound)
        #expect(authorizationRange.lowerBound < pathDecodeRange.lowerBound)
        #expect(createSecurityRequestRange.lowerBound < optionalAuthorizationRange.lowerBound)
        #expect(optionalAuthorizationRange.lowerBound < bodyDecodeRange.lowerBound)
    }

    @Test func `security middleware is only optional without secured operations`() throws {
        func output(security: ApiAuthorizationHeaderPolicy) throws -> String {
            try SwiftVaporApiPackageGenerator(package: ApiPackage(name: "Live", targetDirUrl: FileManager.default.temporaryDirectory, modules: [
                ApiModule(name: "Live", definitions: [
                    ApiService(name: "Status", operations: [.get(name: "ping", path: .relative("/ping"), security: security)])
                ])
            ])).generatedFiles().map(\.contents).joined(separator: "\n")
        }
        let allowAllDefault = "security: any GeneratedSecurityMiddleware = AllowAllGeneratedSecurityMiddleware()"

        #expect(try output(security: .unsecured).components(separatedBy: allowAllDefault).count - 1 == 3)
        for security in [ApiAuthorizationHeaderPolicy.secured, .optional] {
            let secured = try output(security: security)
            #expect(!secured.contains(allowAllDefault))
            #expect(secured.contains("throw MissingSecurityMiddlewareError()"))
        }
    }

    @Test func `unsecured routes do not build a security request`() throws {
        let controller = try #require(
            SwiftVaporApiPackageGenerator(package: testPackage()).generatedFiles().first {
                $0.relativePath == "Sources/App/Generated/Controllers/AdminUsersController.generated.swift"
            },
        )

        #expect(controller.contents.components(separatedBy: "GeneratedSecurityRequest(request: req").count - 1 == 2)
        #expect(!controller.contents.contains("operationID: \"Admin.Users.Delete\""))
        #expect(!controller.contents.contains("_ = securityRequest"))
    }

    @Test func `patchable request models decode missing null and value distinctly`() throws {
        let patch = ApiTypeSchema.object(
            typeName: "Patch",
            properties: [
                ApiModelProperty(rawName: "name", propertyName: "name", dataType: ApiTypeSchema.string().asPatchable),
                ApiModelProperty(rawName: "nickname", propertyName: "nickname", dataType: ApiTypeSchema.string().asPatchable, required: false)
            ],
            isValueType: false,
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(
                    name: "Admin",
                    definitions: [
                        ApiService(
                            name: "Users",
                            operations: [
                                .patch(
                                    name: "patch",
                                    path: .relative("/admin/users/{user_id}"),
                                    security: .unsecured,
                                    parameters: [
                                        .path("user_id", .int64(), propertyName: "userId")
                                    ],
                                    request: patch.asRef,
                                )
                            ],
                            references: [patch],
                        )
                    ],
                )
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )

        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        let runtime = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Runtime/VaporApiRuntime.generated.swift"
        })
        let model = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Models/AdminUsersPatch.generated.swift"
        })

        #expect(runtime.contents.contains("case unmodified"))
        #expect(runtime.contents.contains("func decodePatchable<Value: Codable>"))
        #expect(runtime.contents.contains("guard contains(key) else"))
        #expect(runtime.contents.contains("return .unmodified"))
        #expect(runtime.contents.contains("if acceptsNull, try decodeNil(forKey: key)"))
        #expect(runtime.contents.contains("return .null"))
        #expect(runtime.contents.contains("func encodePatchable<Value: Codable>"))

        #expect(model.contents.contains("public class AdminUsersPatch: Codable"))
        #expect(model.contents.contains("public var name: PatchableValue<String>"))
        #expect(model.contents.contains("public var nickname: PatchableValue<String>"))
        #expect(model.contents.contains("public init(name: PatchableValue<String> = .unmodified, nickname: PatchableValue<String> = .unmodified)"))
        #expect(model.contents.contains("public required init(from decoder: any Decoder) throws"))
        #expect(!model.contents.contains("PatchableValue<String>?"))
        #expect(model.contents.contains("self.name = try container.decodePatchable(PatchableValue<String>.self, forKey: .name)"))
        #expect(model.contents.contains("self.nickname = try container.decodePatchable(PatchableValue<String>.self, forKey: .nickname)"))
        #expect(model.contents.contains("try container.encodePatchable(self.name, forKey: .name)"))
        #expect(model.contents.contains("try container.encodePatchable(self.nickname, forKey: .nickname)"))
        #expect(!model.contents.contains("if let nickname"))
    }

    @Test func `dynamic object requests responses use typed enums`() throws {
        let payload = ApiTypeSchema.object(
            typeName: "Payload",
            properties: [
                .string("message")
            ],
        )
        let envelope = ApiTypeSchema.dynamicObject(
            typeName: "EventEnvelope",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "data",
            alternateObjectDataPropertyName: "payload",
            objectTypes: [
                (objectTypeName: "pushEvent", objectTypeRawName: "push.event", objectType: payload.asRef)
            ],
            supportGarbage: true,
            extraProperties: [
                .string("trace_id", propertyName: "traceId", required: false),
                .string("value", propertyName: "value", required: false)
            ],
        )
        let files = try SwiftVaporApiPackageGenerator(package: dynamicObjectPackage(envelope: envelope)).generatedFiles()
        let model = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Models/AdminEventsEventEnvelope.generated.swift"
        })
        let controller = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Controllers/AdminEventsController.generated.swift"
        })
        let service = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Services/AdminEventsService.generated.swift"
        })

        #expect(model.contents.contains("public enum AdminEventsEventEnvelope: Codable, Sendable"))
        #expect(model.contents.contains("case pushEvent(String?, String?, AdminEventsEventEnvelopePayload)"))
        #expect(model.contents.contains("case contentType = \"kind\""))
        #expect(model.contents.contains("case extras = \"data\""))
        #expect(model.contents.contains("case extra = \"payload\""))
        #expect(model.contents.contains("case traceId = \"trace_id\""))
        #expect(model.contents.contains("case value"))
        #expect(model.contents.contains("let container = try decoder.container(keyedBy: CodingKeys.self)"))
        #expect(model.contents.contains("let traceId = try container.decodeIfPresent(String.self, forKey: .traceId)"))
        #expect(model.contents.contains("self = .pushEvent(traceId, value, try Self.decodeCustomType(container))"))
        #expect(model.contents.contains("case garbage(GeneratedJSONValue)"))
        #expect(model.contents.contains("self = try .garbage(GeneratedJSONValue(from: decoder))"))
        #expect(!model.contents.contains("catch"))
        #expect(model.contents.contains("let container = try decoder.singleValueContainer()"))
        #expect(model.contents.contains("self = Self(rawValue: value) ?? .garbage"))
        #expect(model.contents.contains("case let .pushEvent(traceId, value, value1):"))
        #expect(model.contents.contains("try container.encodeIfPresent(traceId, forKey: .traceId)"))
        #expect(model.contents.contains("try container.encodeIfPresent(value, forKey: .value)"))
        #expect(model.contents.contains("try container.encode(value1, forKey: .extras)"))
        #expect(controller.contents.contains("let body = try GeneratedBodyReader.json(AdminEventsEventEnvelope.self, from: req)"))
        #expect(service.contents.contains("func echo(_ request: AdminEventsEchoOperationRequest) async throws -> GeneratedResponse<AdminEventsEventEnvelope>"))
    }

    @Test func `dynamic object equality uses associated values when supported`() throws {
        let payload = ApiTypeSchema.object(
            typeName: "Payload",
            properties: [
                .uuid("id", equatable: true, hashable: true),
                .string("message", equatable: true, hashable: true)
            ],
            protocols: ["Identifiable"],
        )
        let envelope = ApiTypeSchema.dynamicObject(
            typeName: "EventEnvelope",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "data",
            alternateObjectDataPropertyName: "payload",
            objectTypes: [
                (objectTypeName: "pushEvent", objectTypeRawName: "push.event", objectType: payload.asRef)
            ],
            supportGarbage: true,
            extraProperties: [
                .string("trace_id", propertyName: "traceId", required: false)
            ],
        )
        let model = try #require(
            SwiftVaporApiPackageGenerator(package: dynamicObjectPackage(envelope: envelope)).generatedFiles().first {
                $0.relativePath == "Sources/App/Generated/Models/AdminEventsEventEnvelope.generated.swift"
            },
        )

        #expect(model.contents.contains("public enum AdminEventsEventEnvelope: Codable, Sendable, Identifiable, Equatable, Hashable"))
        #expect(model.contents.contains("case let (.pushEvent(lhsExtra0, lhsPayload), .pushEvent(rhsExtra0, rhsPayload)):"))
        #expect(model.contents.contains("return lhsExtra0 == rhsExtra0 && lhsPayload == rhsPayload"))
        #expect(model.contents.contains("hasher.combine(valueExtra0)"))
        #expect(model.contents.contains("hasher.combine(valuePayload)"))
        #expect(!model.contents.contains("lhs.id == rhs.id"))
    }

    @Test func `route handlers avoid reserved local name collisions`() throws {
        let operation = ApiOperation.get(
            name: "lookup",
            path: .relative("/lookup"),
            security: .unsecured,
            parameters: [
                .query("service_response", .string(), propertyName: "serviceResponse"),
                .header("security_request", .string(), propertyName: "securityRequest"),
                .cookie("request_headers", .string(), propertyName: "requestHeaders")
            ],
            response: nil,
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Lookup", operations: [operation])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )
        let controller = try #require(
            SwiftVaporApiPackageGenerator(package: package).generatedFiles().first {
                $0.relativePath == "Sources/App/Generated/Controllers/AdminLookupController.generated.swift"
            },
        )

        #expect(controller.contents.contains("let serviceResponseValue = try GeneratedRequestValueParser.requiredString(requestQuery.value(\"service_response\"), name: \"service_response\")"))
        #expect(controller.contents.contains("let securityRequestValue = try GeneratedRequestValueParser.requiredString(requestHeaders[\"security_request\"], name: \"security_request\")"))
        #expect(controller.contents.contains("let requestHeadersValue = try GeneratedRequestValueParser.requiredString(requestHeaders.cookies[\"request_headers\"], name: \"request_headers\")"))
        #expect(controller.contents.contains("serviceResponse: serviceResponseValue"))
        #expect(controller.contents.contains("securityRequest: securityRequestValue"))
    }

    @Test func `date parameters use foundation dates`() throws {
        let operation = ApiOperation.get(
            name: "search",
            path: .relative("/events"),
            security: .unsecured,
            parameters: [
                .query("from", .date, propertyName: "from"),
                .query("to", .date, propertyName: "to").optional,
                .query("created_after", .dateTime, propertyName: "createdAfter"),
                .query("starts_at", .time, propertyName: "startsAt"),
                .query("ends_at", .time, propertyName: "endsAt").optional
            ],
            response: nil,
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Events", operations: [operation])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )
        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        let request = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Requests/AdminEventsSearchOperationRequest.generated.swift"
        })
        let controller = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Controllers/AdminEventsController.generated.swift"
        })

        #expect(request.contents.contains("public var from: Date"))
        #expect(request.contents.contains("public var to: Date?"))
        #expect(controller.contents.contains("try GeneratedRequestValueParser.requiredDateOnly(requestQuery.value(\"from\"), name: \"from\")"))
        #expect(controller.contents.contains("try GeneratedRequestValueParser.optionalDateOnly(requestQuery.value(\"to\"), name: \"to\")"))
        #expect(controller.contents.contains("try GeneratedRequestValueParser.requiredDate(requestQuery.value(\"created_after\"), name: \"created_after\")"))
        #expect(controller.contents.contains("try GeneratedRequestValueParser.requiredTime(requestQuery.value(\"starts_at\"), name: \"starts_at\")"))
        #expect(controller.contents.contains("try GeneratedRequestValueParser.optionalTime(requestQuery.value(\"ends_at\"), name: \"ends_at\")"))
        let runtime = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Runtime/VaporApiRuntime.generated.swift"
        })
        #expect(runtime.contents.contains("public static func requiredDateOnly(_ value: String?, name: String) throws -> Date"))
        #expect(runtime.contents.contains("static func parseDateTime(_ value: String) -> Date?"))
        #expect(runtime.contents.contains("private final class DateFormatters: @unchecked Sendable"))
        #expect(runtime.contents.filter { !$0.isWhitespace }.components(separatedBy: "defer{lock.unlock()}").count == 3)
        #expect(!runtime.contents.contains("makeDateOnlyFormatter()"))
        #expect(runtime.contents.contains("return dateTimeFormatter.date(from: value) ?? fractionalDateTimeFormatter.date(from: value)"))
        #expect(runtime.contents.contains("DateFormatter"))
        #expect(runtime.contents.contains("ISO8601DateFormatter"))
        #expect(runtime.contents.contains("public static func requiredTime(_ value: String?, name: String) throws -> Time"))
        #expect(runtime.contents.contains("private static let dateFormatters = DateFormatters()"))
        #expect(!request.contents.contains("TimelessDate"))
        #expect(!controller.contents.contains("TimelessDate"))
    }

    @Test func `object encoding qualifies property names that collide with locals`() throws {
        let patch = ApiTypeSchema.object(typeName: "Patch", properties: [
            ApiModelProperty(rawName: "container", propertyName: "container", dataType: ApiTypeSchema.string().asPatchable)
        ])
        let hashable = ApiTypeSchema.object(typeName: "HashableThing", properties: [
            .string("hasher", hashable: true)
        ])
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [],
            referencedModules: [],
            references: [patch, hashable],
            commonReferences: [],
            imports: [],
        )
        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        let patchModel = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Models/Patch.generated.swift"
        })
        let hashableModel = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Models/HashableThing.generated.swift"
        })

        #expect(patchModel.contents.contains("try container.encodePatchable(self.container, forKey: .container)"))
        #expect(hashableModel.contents.contains("hasher.combine(self.hasher)"))
    }

    @Test func `only declared variants of a dynamic object require its extra properties`() throws {
        let payload = ApiTypeSchema.object(
            typeName: "Payload",
            properties: [
                .uuid("id", equatable: true, hashable: true)
            ],
            protocols: ["Identifiable"],
        )
        let envelope = ApiTypeSchema.dynamicObject(
            typeName: "EventEnvelope",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "data",
            alternateObjectDataPropertyName: "payload",
            objectTypes: [
                (objectTypeName: "pushEvent", objectTypeRawName: "push.event", objectType: payload.asRef)
            ],
            supportGarbage: true,
            extraProperties: [
                .string("visibility")
            ],
        )
        let model = try #require(
            SwiftVaporApiPackageGenerator(package: dynamicObjectPackage(envelope: envelope)).generatedFiles().first {
                $0.relativePath == "Sources/App/Generated/Models/AdminEventsEventEnvelope.generated.swift"
            },
        )
        let garbageRange = try #require(model.contents.range(of: "case .garbage:"))
        let extraDecodeRange = try #require(model.contents.range(of: "let visibility = try container.decode(String.self, forKey: .visibility)"))

        #expect(garbageRange.lowerBound < extraDecodeRange.lowerBound)
        // A missing extra property is an error, not garbage.
        #expect(!model.contents.contains("catch"))
    }

    @Test func `invalid package names are rejected before manifest emission`() {
        #expect(throws: SwiftVaporGeneratorError.invalidAppName("Bad\"Name")) {
            try SwiftVaporApiPackageGenerator(
                package: testPackage(),
                options: SwiftVaporGeneratorOptions(appName: "Bad\"Name"),
            ).generatedFiles()
        }
    }

    @Test func `invalid module names are rejected before manifest emission`() {
        #expect(throws: SwiftVaporGeneratorError.invalidModuleName("class")) {
            try SwiftVaporApiPackageGenerator(
                package: testPackage(),
                options: SwiftVaporGeneratorOptions(moduleName: "class"),
            ).generatedFiles()
        }
        #expect(throws: SwiftVaporGeneratorError.invalidModuleName("1App")) {
            try SwiftVaporApiPackageGenerator(
                package: testPackage(),
                options: SwiftVaporGeneratorOptions(moduleName: "1App"),
            ).generatedFiles()
        }
        #expect(throws: SwiftVaporGeneratorError.invalidModuleName("_")) {
            try SwiftVaporApiPackageGenerator(
                package: testPackage(),
                options: SwiftVaporGeneratorOptions(moduleName: "_"),
            ).generatedFiles()
        }
        #expect(throws: SwiftVaporGeneratorError.invalidModuleName("Run")) {
            try SwiftVaporApiPackageGenerator(
                package: testPackage(),
                options: SwiftVaporGeneratorOptions(moduleName: "Run"),
            ).generatedFiles()
        }
    }

    @Test func `typed bodyless json responses are rejected`() {
        let operation = ApiOperation(
            name: "emptyJson",
            method: .get,
            path: .relative("/empty"),
            security: .unsecured,
            parameters: [],
            request: .none,
            response: .json(nil),
            acceptableStatuses: [200],
            extraImports: [],
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Empty", operations: [operation])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )

        #expect(throws: (any Error).self) {
            try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `binary bodyless responses are rejected`() {
        let operation = ApiOperation(
            name: "emptyBinary",
            method: .get,
            path: .relative("/empty"),
            security: .unsecured,
            parameters: [],
            request: .none,
            response: .binary(mimeType: "application/octet-stream"),
            acceptableStatuses: [204],
            extraImports: [],
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Empty", operations: [operation])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )

        #expect(throws: (any Error).self) {
            try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `models that lead back to themselves are named after where they are registered`() throws {
        let threadID = UUID()
        let message = ApiTypeSchema.object(typeName: "Message", properties: [.array("replies", of: .reference(typeName: "Discussion", uuid: threadID))])
        let discussion = ApiTypeSchema.object(typeName: "Discussion", properties: [.array("messages", of: message.asRef)], uuid: threadID)
        for references in [[message, discussion], [discussion, message]] {
            let package = ApiPackage(name: "Test", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
                ApiModule(name: "Forum", definitions: [ApiService(name: "Posts", operations: [], references: references)])
            ])
            let paths = try SwiftVaporApiPackageGenerator(package: package).generatedFiles().map(\.relativePath).filter { $0.contains("/Models/") }

            #expect(Set(paths) == [
                "Sources/App/Generated/Models/ForumPostsMessage.generated.swift",
                "Sources/App/Generated/Models/ForumPostsDiscussion.generated.swift"
            ])
        }
    }

    @Test func `skipped operation types are not validated or generated`() throws {
        let externalType = ApiTypeSchema.reference(typeName: "ExternalThing", strict: false)
        let operation = ApiOperation.get(
            name: "external",
            path: .absolute("https://api.example.com/external"),
            security: .unsecured,
            response: externalType,
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "External", operations: [operation])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )
        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        let paths = Set(files.map(\.relativePath))
        let controller = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Controllers/AdminExternalController.generated.swift"
        })
        let service = try #require(files.first {
            $0.relativePath == "Sources/App/Generated/Services/AdminExternalService.generated.swift"
        })

        #expect(controller.contents.contains("// Skipped external: absolute paths cannot be registered by a backend."))
        #expect(!controller.contents.contains("private func external"))
        #expect(!service.contents.contains("func external"))
        #expect(!paths.contains("Sources/App/Generated/Requests/AdminExternalExternalOperationRequest.generated.swift"))
        #expect(!paths.contains("Sources/App/Generated/Models/ExternalThing.generated.swift"))
    }

    @Test func `duplicate flat vapor generated paths are rejected`() {
        let one = ApiTypeSchema.object(typeName: "D", properties: [.string("name")])
        let two = ApiTypeSchema.object(typeName: "D", properties: [.string("name")])
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "A", definitions: [
                    ApiService(name: "BC", operations: [], references: [one])
                ]),
                ApiModule(name: "AB", definitions: [
                    ApiService(name: "C", operations: [], references: [two])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )

        #expect(throws: (any Error).self) {
            try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `duplicate vapor routes are rejected`() {
        let first = ApiOperation.get(
            name: "getById",
            path: .relative("/users/{id}?active=true"),
            security: .unsecured,
        )
        let second = ApiOperation.get(
            name: "getByUserId",
            path: .relative("/users/{user_id}#top"),
            security: .unsecured,
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Users", operations: [first, second])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )

        #expect(throws: (any Error).self) {
            try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `duplicate vapor multipart generated properties are rejected`() {
        let operation = ApiOperation.postMultipart(
            name: "upload",
            path: .relative("/upload"),
            security: .unsecured,
            multiParts: ["file-id", "file_id"],
        )
        let package = ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Uploads", operations: [operation])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )

        #expect(throws: (any Error).self) {
            try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `stale cleanup only removes vapor managed sources`() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let foreignFile = directory.appendingPathComponent("Sources/Other/Foreign.generated.swift")
        try FileManager.default.createDirectory(at: foreignFile.deletingLastPathComponent(), withIntermediateDirectories: true)
        try "\(SwiftVaporGeneratedTextFile.managedHeader)\nstruct Foreign {}\n".write(to: foreignFile, atomically: true, encoding: .utf8)
        let otherGeneratedFile = directory.appendingPathComponent("Sources/Other/Generated/Foo.generated.swift")
        try FileManager.default.createDirectory(at: otherGeneratedFile.deletingLastPathComponent(), withIntermediateDirectories: true)
        try "\(SwiftVaporGeneratedTextFile.managedHeader)\nstruct Foo {}\n".write(to: otherGeneratedFile, atomically: true, encoding: .utf8)

        try SwiftVaporApiPackageGenerator(package: testPackage(targetDirUrl: directory)).write()

        #expect(FileManager.default.fileExists(atPath: foreignFile.path))
        #expect(FileManager.default.fileExists(atPath: otherGeneratedFile.path))
    }

    @Test func `stale cleanup keeps another server's module`() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let model = directory.appendingPathComponent("Sources/App/Generated/Models/Old.generated.swift")
        let routes = directory.appendingPathComponent("Sources/App/routes.generated.swift")
        try FileManager.default.createDirectory(at: model.deletingLastPathComponent(), withIntermediateDirectories: true)
        try "\(SwiftVaporGeneratedTextFile.managedHeader)\nstruct Old {}\n".write(to: model, atomically: true, encoding: .utf8)
        try "\(SwiftVaporGeneratedTextFile.managedHeader)\nfunc routes() {}\n".write(to: routes, atomically: true, encoding: .utf8)

        try SwiftVaporApiPackageGenerator(
            package: testPackage(targetDirUrl: directory),
            options: SwiftVaporGeneratorOptions(moduleName: "Server"),
        ).write()

        #expect(FileManager.default.fileExists(atPath: model.path))
        #expect(FileManager.default.fileExists(atPath: routes.path))
        #expect(FileManager.default.fileExists(atPath: directory.appendingPathComponent("Sources/Server/routes.generated.swift").path))
    }

    @Test func `write refuses user owned files`() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let packageFile = directory.appendingPathComponent("Package.swift")
        try "user file\n".write(to: packageFile, atomically: true, encoding: .utf8)

        #expect(throws: SwiftVaporGeneratedTextFileError.refusingToOverwriteUserFile("Package.swift")) {
            try SwiftVaporApiPackageGenerator(package: testPackage(targetDirUrl: directory)).write()
        }
    }

    @Test func `write refuses user owned dockerfile`() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let dockerfile = directory.appendingPathComponent("Dockerfile")
        try "user file\n".write(to: dockerfile, atomically: true, encoding: .utf8)

        #expect(throws: SwiftVaporGeneratedTextFileError.refusingToOverwriteUserFile("Dockerfile")) {
            try SwiftVaporApiPackageGenerator(package: testPackage(targetDirUrl: directory)).write()
        }
    }

    @Test func `generated file write rejects symlink escape`() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let outside = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: outside, withIntermediateDirectories: true)
        defer {
            try? FileManager.default.removeItem(at: directory)
            try? FileManager.default.removeItem(at: outside)
        }

        try FileManager.default.createSymbolicLink(
            at: directory.appendingPathComponent("linked"),
            withDestinationURL: outside,
        )
        let file = SwiftVaporGeneratedTextFile(relativePath: "linked/Escaped.swift", contents: "struct Escaped {}")

        #expect(throws: SwiftVaporGeneratedTextFileError.invalidRelativePath("linked/Escaped.swift")) {
            try file.write(to: directory)
        }
        #expect(!FileManager.default.fileExists(atPath: outside.appendingPathComponent("Escaped.swift").path))
    }
}

private func testPackage(targetDirUrl: URL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)) -> ApiPackage {
    let user = ApiTypeSchema.object(
        typeName: "User",
        properties: [
            .int64("id", equatable: true, hashable: true),
            .string("display_name", propertyName: "displayName")
        ],
    )
    let uploadReceipt = ApiTypeSchema.object(
        typeName: "UploadReceipt",
        properties: [
            .string("token")
        ],
    )
    let visibility = ApiTypeSchema.stringEnum(
        typeName: "Visibility",
        values: [
            (name: "Public", rawName: "public"),
            (name: "Private", rawName: "private")
        ],
    )

    return ApiPackage(
        name: "Test",
        targetDirUrl: targetDirUrl,
        modules: [
            ApiModule(
                name: "Admin",
                definitions: [
                    ApiService(
                        name: "Users",
                        operations: [
                            .get(
                                name: "get",
                                path: .relative("/admin/users/{user_id}"),
                                security: .secured,
                                parameters: [
                                    .path("user_id", .int64(), propertyName: "userId").immutable,
                                    .query("visibility", .stringEnumValue(type: visibility.asRef)).optional,
                                    .header("X-Trace-Id", .string(), propertyName: "traceId").optional,
                                    .cookie("session_id", .string(), propertyName: "sessionId").optional
                                ],
                                response: user.asRef,
                            ),
                            .post(
                                name: "create",
                                path: .relative("/admin/users"),
                                security: .optional,
                                request: user.asRef,
                                response: user.asRef,
                            ),
                            .post(
                                name: "uploadBinary",
                                path: .relative("/admin/users/binary"),
                                security: .unsecured,
                                requestType: .binary(mimeType: "application/octet-stream"),
                                responseType: .binary(mimeType: "application/zip"),
                            ),
                            .post(
                                name: "uploadFile",
                                path: .relative("/admin/users/file"),
                                security: .unsecured,
                                requestType: .file,
                                responseType: .json(uploadReceipt.asRef),
                            ),
                            .postMultipart(
                                name: "uploadMultipart",
                                path: .relative("/admin/users/multipart"),
                                security: .unsecured,
                                multiParts: ["file", "metadata"],
                                response: uploadReceipt.asRef,
                            ),
                            .delete(
                                name: "delete",
                                path: .relative("/admin/users/{user_id}"),
                                security: .unsecured,
                                parameters: [
                                    .path("user_id", .int64(), propertyName: "userId")
                                ],
                                response: nil,
                            ),
                            .get(
                                name: "followRuntimeUrl",
                                path: .runtime,
                                security: .unsecured,
                                response: user.asRef,
                            )
                        ],
                        references: [user, uploadReceipt, visibility],
                    )
                ],
            )
        ],
        referencedModules: [],
        references: [],
        commonReferences: [],
        imports: [],
    )
}

private func dynamicObjectPackage(envelope: ApiTypeSchema) -> ApiPackage {
    let references = envelope.referenceDataTypes.map { reference in
        if case let .reference(_, _, _, _, dataType) = reference, let dataType {
            return dataType
        }
        return reference
    }
    return ApiPackage(
        name: "DynamicObjectTest",
        targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
        modules: [
            ApiModule(
                name: "Admin",
                definitions: [
                    ApiService(
                        name: "Events",
                        operations: [
                            .post(
                                name: "echo",
                                path: .relative("/admin/events/echo"),
                                security: .unsecured,
                                request: envelope.asRef,
                                response: envelope.asRef,
                            )
                        ],
                        references: [envelope] + references,
                    )
                ],
            )
        ],
        referencedModules: [],
        references: [],
        commonReferences: [],
        imports: [],
    )
}
