import Foundation
import GeneratorModels
import KotlinApiGenerator
import SwiftApiGenerator
import SwiftVaporGenerator
import TypeScriptApiGenerator

extension ApiPackage {
    static let global: ApiPackage = {
        let currentDir = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        let codeDir = currentDir.appendingPathComponent("/swift-client/src/generated")
        return ApiPackage(
            name: "Global",
            targetDirUrl: codeDir,
            modules: [
                ApiRestResourceGroup(name: "Admin", resources: [
                    .user,
                    .role,
                    .group,
                    .consent
                ])
                .module(),

                ApiRestResourceGroup(name: "Location", resources: [
                    .structure
                ])
                .module(),

                ApiModule.showcase,

                ApiModule.meta,

                ApiModule.catalog,

                ApiRestResourceGroup(
                    name: "Tenant",
                    references: [
                        .predefined.tenantStatus,
                        // No operation takes it. The tests of the TypeScript client convert its nested fields.
                        ApiRestResource.project.patchableDatatype
                    ],
                    parameters: [
                        .header("X-Tenant-Id", .string(), propertyName: "tenantId").immutable
                    ],
                    resources: [
                        .project
                    ],
                )
                .module()
            ],
            referencedModules: [],
            references: [
                .predefined.idObject,
                .predefined.namedObject,
                .predefined.localizedNamedObject,
                .predefined.structureType,
                .predefined.auditStamp
            ],
            commonReferences: [],
            imports: [],
        )
    }()

    /// What the sample clients are generated from: the v2 major and the unversioned operations.
    /// The Spring Boot and Vapor servers are generated from ``global`` and serve every major. The Express server of
    /// ``globalBackend`` does too.
    static let globalV2 = global.major(.v2)

    static let globalKotlin = globalV2.output(
        to: URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("kotlin"),
    )

    static let globalAndroid = globalV2.output(
        to: URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("android"),
    )

    static let globalSpring = global.output(
        to: URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("spring"),
    )

    static let globalTypeScript = globalV2.output(
        to: URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("typescript"),
    )

    static let globalBackend: ApiPackage = {
        let currentDir = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        let profile = ApiTypeSchema.object(
            typeName: "Profile",
            properties: [
                .uuid("id"),
                .string("first_name", propertyName: "firstName"),
                .string("biography", required: false),
                .date("created_at", propertyName: "createdAt"),
                .string("private_geometry").unpublished,
                .string("private_payment_token").unpublished
            ],
        )
        let profilePatch = ApiTypeSchema.object(
            typeName: "ProfilePatch",
            properties: [
                ApiModelProperty(rawName: "first_name", propertyName: "firstName", dataType: .string().asPatchable),
                ApiModelProperty(rawName: "biography", propertyName: "biography", dataType: .string().asPatchable)
            ],
        )
        let photoReceipt = ApiTypeSchema.object(
            typeName: "PhotoReceipt",
            properties: [
                .uuid("profile_id", propertyName: "profileId"),
                .int32("byte_count", propertyName: "byteCount")
            ],
        )
        let ledgerEntry = ApiTypeSchema.object(
            typeName: "LedgerEntry",
            properties: [
                .string("entry_name", propertyName: "entryName"),
                .int64("amount"),
                .date("captured_at", propertyName: "capturedAt"),
                .binary("evidence")
            ],
        )
        let ledgerBatch = ApiTypeSchema.object(
            typeName: "LedgerBatch",
            properties: [
                .arrayOfRef("entries", of: ledgerEntry),
                .keyedByString("totals", valueType: .uint64()),
                .int64("private_balance").unpublished
            ],
        )
        let getProfile = ApiOperation.get(
            name: "getProfile",
            path: .relative("/profiles/{profile_id}"),
            security: .secured,
            parameters: [
                .path("profile_id", .string(), propertyName: "profileId"),
                .query("fields", .stringArray()).optional
            ],
            response: profile.asRef,
            acceptableStatuses: [200],
        )
        let patchProfile = ApiOperation.patch(
            name: "patchProfile",
            path: .relative("/profiles/{profile_id}"),
            security: .secured,
            parameters: [.path("profile_id", .string(), propertyName: "profileId")],
            request: profilePatch.asRef,
            response: profilePatch.asRef,
            acceptableStatuses: [200],
        )
        .idempotent()
        let uploadPhoto = ApiOperation.postMultipart(
            name: "uploadProfilePhoto",
            path: .relative("/profiles/{profile_id}/photo"),
            security: .secured,
            parameters: [.path("profile_id", .string(), propertyName: "profileId")],
            multiParts: ["file", "metadata"],
            response: photoReceipt.asRef,
            acceptableStatuses: [201],
        )
        let processLedger = ApiOperation.post(
            name: "processLedger",
            path: .relative("/profiles/{profile_id}/ledger"),
            security: .secured,
            parameters: [.path("profile_id", .string(), propertyName: "profileId")],
            request: ledgerBatch.asRef,
            response: ledgerBatch.asRef,
            acceptableStatuses: [200],
        )
        let rawReceipts = ApiOperation.post(
            name: "rawReceipts",
            path: .relative("/receipts/raw"),
            security: .unsecured,
            requestType: .binary(mimeType: "multipart/form-data"),
            responseType: .binary(mimeType: "multipart/form-data"),
            acceptableStatuses: [200],
        )
        // The OpenAPI test compares what the document and the server say about these bodies.
        let circle = ApiTypeSchema.object(typeName: "Circle", properties: [.double("radius")])
        let polygon = ApiTypeSchema.object(typeName: "Polygon", properties: [.uint8("sides"), .string("name").optional])
        let drawing = ApiTypeSchema.dynamicObject(
            typeName: "Drawing",
            objectTypePropertyName: "shape",
            objectDataPropertyName: "__self__",
            objectTypes: [
                (objectTypeName: "Circle", objectTypeRawName: "circle", objectType: circle.asRef),
                (objectTypeName: "Polygon", objectTypeRawName: "polygon", objectType: polygon.asRef)
            ],
            extraProperties: [.string("color"), .int32("layer").omittable],
        )
        // YAML readers take these names for other values unless the document quotes them.
        let oddNames = ["1.0", "1e3", "0x1F", "Null", "yes", "2024-01-01", "~", "a: b #c", "é"]
        let oddlyNamed = ApiTypeSchema.object(typeName: "Null", properties: oddNames.enumerated().map { index, name in
            ApiModelProperty(rawName: name, propertyName: "value\(index)", dataType: .int32())
        })
        func echo(_ name: String, _ type: ApiTypeSchema) -> ApiOperation {
            .post(name: name, path: .relative("/bodies/\(name)"), security: .unsecured, request: type, response: type, acceptableStatuses: [200])
        }
        let bodies = ApiService(
            name: "Bodies",
            operations: [
                echo("drawing", drawing.asRef),
                echo("matrix", .predefined.primitiveMatrix.asRef),
                echo("notification", .predefined.notificationEnvelope.asRef),
                echo("names", .genericReference(typeName: "PagedResults", genericTypes: [.predefined.localizedNamedObject.asRef])),
                echo("oddNames", oddlyNamed.asRef)
            ],
            references: [circle, polygon, drawing, oddlyNamed, .predefined.primitiveMatrix, .predefined.sampleScore, .predefined.auditStamp, .predefined.namedObject, .predefined.localizedNamedObject],
        )
        return ApiPackage(
            name: "BackendExample",
            targetDirUrl: currentDir.appendingPathComponent("typescript-backend"),
            modules: [
                ApiModule(name: "Future", definitions: [
                    ApiService(
                        name: "Profiles",
                        operations: [getProfile, patchProfile, uploadPhoto, processLedger, rawReceipts],
                        references: [profile, profilePatch, photoReceipt, ledgerBatch, ledgerEntry],
                    ),
                    bodies
                ]),
                ApiModule(
                    name: "Showcase",
                    definitions: [.eventStreams, .webSockets, .parameters, .routes, .paths, .partialPaths, .transport, .notes, .agreements],
                    references: ApiModule.showcase.references,
                ),
                .catalog,
                // The client sample patches a user of this backend.
                ApiRestResourceGroup(name: "Admin", resources: [.user, .consent]).module()
            ],
        )
    }()

    static let globalOpenApiV1 = global.major(.v1).output(
        to: URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("openapi/v1"),
    )

    static let globalOpenApiV2 = globalV2.output(
        to: URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("openapi/v2"),
    )

    /// The document of the TypeScript backend, which `samples/openapi-tests` compares with its traffic.
    static let globalOpenApiBackend = globalBackend.major(.v2).output(
        to: URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("openapi/backend"),
    )

    static let globalVapor: ApiPackage = {
        let currentDir = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        let codeDir = currentDir.appendingPathComponent("/swift-vapor")
        return ApiPackage(
            name: global.name,
            targetDirUrl: codeDir,
            modules: global.modules.map(\.linuxPortableVaporSample),
            referencedModules: global.referencedModules.map(\.linuxPortableVaporSample),
            references: global.references.map(\.linuxPortableVaporSample),
            commonReferences: global.commonReferences.map(\.linuxPortableVaporSample),
            imports: [],
            generateApiModules: global.generateApiModules,
        )
    }()
}

extension ApiPackage {
    /// The catalog's v1 contract, carried by the clients next to v2 until the server stops serving v1.
    ///
    /// The sample keeps its v1 clients to the versioned catalog and the unversioned meta endpoint to stay small;
    /// an app generates its whole contract once per major.
    static let catalogV1 = ApiPackage(
        name: "CatalogV1",
        targetDirUrl: URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("swift-client/src-v1/generated"),
        modules: [.meta, .catalog],
    )
    .major(.v1)

    static let catalogV1Kotlin = catalogV1.output(
        to: URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("kotlin/generated-api"),
    )

    static let catalogV1Android = catalogV1.output(
        to: URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("android/generated-api"),
    )

    static let catalogV1TypeScript = catalogV1.output(
        to: URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("typescript"),
    )
}

extension ApiModule {
    /// Unversioned: clients of every major ask it which majors the server serves.
    static let meta = ApiModule(name: "Meta", definitions: [
        ApiService(name: "Info", operations: [
            .get(name: "get", path: .relative("/api/meta"), security: .unsecured, response: .predefined.apiMeta.asRef)
        ])
    ], references: [.predefined.apiMeta])

    /// Versioned: v2 changed a product's shape incompatibly while v1 keeps being served.
    static let catalog = ApiModule(name: "Catalog", definitions: [
        ApiService(name: "Products", operations: [
            .get(
                name: "listCategories",
                path: .relative("/categories"),
                security: .unsecured,
                response: .array(.predefined.productCategory.asRef),
            )
            .versioned(.v1, .v2),
            .get(
                name: "get",
                path: .relative("/products/{product_id}"),
                security: .unsecured,
                parameters: [.path("product_id", .string(), propertyName: "productId")],
                response: .predefined.productV1.asRef,
            )
            .versioned(.v1),
            .get(
                name: "get",
                path: .relative("/products/{product_id}"),
                security: .unsecured,
                parameters: [.path("product_id", .string(), propertyName: "productId")],
                response: .predefined.productV2.asRef,
            )
            .versioned(.v2)
        ], references: [
            .predefined.productV1,
            .predefined.productV2,
            .predefined.money
        ])
    ], references: [.predefined.productCategory])

    static let showcase = ApiModule(
        name: "Showcase",
        definitions: [
            .sampleModels,
            .transport,
            .eventStreams,
            .webSockets,
            .parameters,
            .routes,
            .paths,
            .partialPaths,
            .notes,
            .agreements
        ],
        references: [
            .predefined.sampleVisibility,
            .predefined.emailNotification,
            .predefined.pushNotification,
            .predefined.notificationEnvelope
        ],
    )
}

extension ApiService {
    static let sampleModels = ApiService(
        name: "SampleModels",
        operations: [
            .get(
                name: "getMatrix",
                path: .relative("/showcase/matrix/{matrix_id}"),
                security: .optional,
                parameters: [
                    .path("matrix_id", .string(), propertyName: "matrixId").immutable,
                    .query("visible", .bool(true)),
                    .query("visibility", .stringEnumValue(type: .predefined.sampleVisibility.asRef, defaultValue: "public")),
                    .query("scores", .intEnumArray(type: .predefined.sampleScore.asRef, defaultValues: [100])).optional,
                    .header("X-Trace-Id", .string(), propertyName: "traceId").optional,
                    .cookie("sample_session", .string(), propertyName: "sampleSession").optional
                ],
                response: .predefined.primitiveMatrix.asRef,
                acceptableStatuses: [200],
            ),
            .post(
                name: "createNotification",
                path: .relative("/showcase/notifications"),
                security: .secured,
                request: .predefined.notificationEnvelope.asRef,
                response: .predefined.notificationEnvelope.asRef,
                acceptableStatuses: [200, 201, 202],
            )
            .idempotent(.optional),
            .get(
                name: "followRuntimeUrl",
                path: .runtime,
                security: .optional,
                parameters: [
                    .header("X-Trace-Id", .string(), propertyName: "traceId").optional,
                    .cookie("sample_session", .string(), propertyName: "sampleSession").optional
                ],
                response: .genericReference(typeName: "PagedResults", genericTypes: [.predefined.primitiveMatrix.asRef]),
            )
            .withClientOnlyAcceptableStatuses([404])
        ],
        references: [
            .predefined.primitiveMatrix,
            .predefined.sampleScore
        ],
    )

    static let transport = ApiService(
        name: "Transport",
        operations: [
            .postMultipart(
                name: "uploadMultipart",
                path: .relative("/showcase/uploads/multipart"),
                security: .secured,
                parameters: [
                    .query("compress", .bool(false)).optional
                ],
                multiParts: [
                    "file",
                    "metadata",
                    "attachments"
                ],
                response: .predefined.uploadReceipt.asRef,
                acceptableStatuses: [200, 201],
            )
            .withRepeatedMultipartParts(["attachments"])
            .withOptionalMultipartParts(["attachments"])
            .withTextMultipartParts(["metadata"])
            .withMaxMultipartParts(["attachments": 2]),
            .post(
                name: "uploadFile",
                path: .relative("/showcase/uploads/file"),
                security: .secured,
                requestType: .file,
                responseType: .json(.predefined.uploadReceipt.asRef),
                acceptableStatuses: [200, 201],
            ),
            .post(
                name: "uploadBinary",
                path: .relative("/showcase/uploads/binary"),
                security: .secured,
                parameters: [
                    .header("Content-MD5", .string(), propertyName: "contentMd5").optional
                ],
                requestType: .binary(mimeType: "application/octet-stream"),
                responseType: .binary(mimeType: "application/zip"),
                acceptableStatuses: [200, 202],
            ),
            .post(
                name: "uploadImage",
                path: .relative("/showcase/uploads/image"),
                security: .secured,
                requestType: .binary(mimeType: "image/*"),
                responseType: .json(.predefined.uploadReceipt.asRef),
                acceptableStatuses: [200, 201],
            ),
            .delete(
                name: "deleteWithBody",
                path: .relative("/showcase/uploads"),
                security: .secured,
                request: .predefined.deleteReceiptRequest.asRef,
                response: .predefined.uploadReceipt.asRef,
                acceptableStatuses: [200, 202],
            )
        ],
        references: [
            .predefined.uploadReceipt,
            .predefined.deleteReceiptRequest
        ],
    )
}

extension ApiService {
    static let eventStreams = ApiService(
        name: "EventStreams",
        operations: [
            .get(
                name: "watchNotifications",
                path: .relative("/showcase/events/notifications"),
                security: .unsecured,
                parameters: [
                    .query("channel", .string()).optional
                ],
                events: .eventStream(resumable: true) {
                    ApiStreamEvent("notification", .predefined.notificationEnvelope.asRef)
                    ApiStreamEvent("heartbeat")
                },
            ),
            .post(
                name: "generateReport",
                path: .relative("/showcase/events/reports"),
                security: .secured,
                request: .predefined.reportRequest.asRef,
                events: .eventStream {
                    ApiStreamEvent("progress", .predefined.reportProgress.asRef)
                    ApiStreamEvent("row_ready", .predefined.reportRow.asRef, propertyName: "rowReady")
                    ApiStreamEvent("completed", .predefined.reportSummary.asRef)
                    ApiStreamEvent("failed", .predefined.reportFailure.asRef)
                },
            )
        ],
        references: [
            .predefined.reportRequest,
            .predefined.reportProgress,
            .predefined.reportRow,
            .predefined.reportSummary,
            .predefined.reportFailure
        ],
    )
}

extension ApiService {
    static let webSockets = ApiService(
        name: "WebSockets",
        operations: [
            .webSocket(
                name: "chat",
                path: .relative("/showcase/rooms/{room_id}/chat"),
                security: .secured,
                parameters: [
                    .path("room_id", .string(), propertyName: "roomId"),
                    .query("nickname", .string()).optional,
                    .header("X-Client-Version", .string(), propertyName: "clientVersion").optional
                ],
            ) {
                ApiChannelMessage("say", .predefined.chatDraft.asRef)
                ApiChannelMessage("typing")
            } serverMessages: {
                ApiChannelMessage("accepted", .predefined.chatReceipt.asRef)
                ApiChannelMessage("rejected", .predefined.chatRejection.asRef)
                ApiChannelMessage("message", .predefined.chatMessage.asRef)
                ApiChannelMessage("member_typing", .predefined.chatMember.asRef, propertyName: "memberTyping")
                ApiChannelMessage("room_closing", propertyName: "roomClosing")
            }
        ],
        references: [
            .predefined.chatDraft,
            .predefined.chatReceipt,
            .predefined.chatRejection,
            .predefined.chatMessage,
            .predefined.chatMember
        ],
    )
}

extension ApiService {
    /// Parameters of the types whose text form targets must agree on, in every location.
    static let parameters = ApiService(
        name: "Parameters",
        operations: [
            .get(
                name: "echoDates",
                path: .relative("/showcase/parameters/dates/{path_day}/{path_instant}"),
                security: .unsecured,
                parameters: [
                    .path("path_day", .date, propertyName: "pathDay"),
                    .path("path_instant", .dateTime, propertyName: "pathInstant"),
                    .query("query_day", .date, propertyName: "queryDay"),
                    .query("query_instant", .dateTime, propertyName: "queryInstant").optional,
                    .header("X-Day", .date, propertyName: "headerDay").optional,
                    .header("X-Instant", .dateTime, propertyName: "headerInstant"),
                    .cookie("cookie_day", .date, propertyName: "cookieDay"),
                    .cookie("cookie_instant", .dateTime, propertyName: "cookieInstant").optional
                ],
                response: .predefined.dateEcho.asRef,
                acceptableStatuses: [200],
            ),
            .get(
                name: "echoValues",
                path: .relative("/showcase/parameters/values/{path_numbers}"),
                security: .unsecured,
                parameters: [
                    .path("path_numbers", .int64Array(), propertyName: "pathNumbers"),
                    .query("count", .int32()),
                    .query("signed", .int32()).optional,
                    .query("unsigned", .uint32()).optional,
                    .query("wide", .uint64()).optional,
                    .query("whole", .int()).optional,
                    .query("flag", .bool()).optional,
                    .query("visibility", .stringEnumValue(type: .predefined.sampleVisibility.asRef)).optional,
                    .query("text", .string()).optional,
                    .query("filter[name]", .string(), propertyName: "filterName").optional,
                    .query("numbers", .int64Array()).optional,
                    .query("unsigned_numbers", .uint32Array(), propertyName: "unsignedNumbers").optional,
                    .query("texts", .stringArray()).optional,
                    .query("defaulted", .stringArray(["a", "b"])).optional,
                    .header("X-Number", .int32(), propertyName: "headerNumber").optional,
                    .header("X-Text", .string(), propertyName: "headerText").optional,
                    .header("X-Numbers", .int64Array(), propertyName: "headerNumbers").optional,
                    .header("X-Texts", .stringArray(), propertyName: "headerTexts").optional,
                    .cookie("cookie_number", .int32(), propertyName: "cookieNumber").optional,
                    .cookie("cookie_numbers", .int64Array(), propertyName: "cookieNumbers").optional
                ],
                response: .predefined.valueEcho.asRef,
                acceptableStatuses: [200],
            ),
            .post(
                name: "echoTimes",
                path: .relative("/showcase/parameters/times/{path_time}"),
                security: .unsecured,
                parameters: [
                    .path("path_time", .time, propertyName: "pathTime"),
                    .query("query_time", .time, propertyName: "queryTime"),
                    .header("X-Time", .time, propertyName: "headerTime"),
                    .cookie("cookie_time", .time, propertyName: "cookieTime").optional
                ],
                request: .predefined.timeEcho.asRef,
                response: .predefined.timeEcho.asRef,
                acceptableStatuses: [200],
            ),
            // Members and local variables of the generated code have the names below.
            .get(
                name: "echoNames",
                path: .relative("/showcase/parameters/names/{service}"),
                parameters: [
                    .path("service", .string()),
                    .query("values", .stringArray()),
                    .query("security", .string()),
                    .query("request", .string()).optional,
                    .header("X-Event-Streams", .string(), propertyName: "eventStreams"),
                    .header("X-Client", .string(), propertyName: "client").optional,
                    .cookie("cookies", .string()),
                    .cookie("headers", .string()).optional
                ],
                events: .eventStream(events: [ApiStreamEvent("names", .array(.string()))]),
            ),
            .postMultipart(
                name: "echoParts",
                path: .relative("/showcase/parameters/names"),
                multiParts: ["service", "security", "eventStreams"],
                response: .array(.string()),
                acceptableStatuses: [200],
            )
        ],
        references: [
            .predefined.dateEcho,
            .predefined.valueEcho,
            .predefined.timeEcho
        ],
    )
}

extension ApiService {
    /// Routes that have a placeholder in the same position, but not under the same name, or where another has a fixed segment.
    static let routes = ApiService(
        name: "Routes",
        operations: [
            .get(
                name: "getUser",
                path: .relative("/showcase/routes/users/{id}"),
                security: .unsecured,
                parameters: [.path("id", .string())],
                response: .predefined.routeEcho.asRef,
                acceptableStatuses: [200],
            ),
            .delete(
                name: "deleteUser",
                path: .relative("/showcase/routes/users/{user_id}"),
                security: .unsecured,
                parameters: [.path("user_id", .string(), propertyName: "userId")],
                response: .predefined.routeEcho.asRef,
                acceptableStatuses: [200],
            ),
            .get(
                name: "listPosts",
                path: .relative("/showcase/routes/users/{user_id}/posts"),
                security: .unsecured,
                parameters: [.path("user_id", .string(), propertyName: "userId")],
                response: .predefined.routeEcho.asRef,
                acceptableStatuses: [200],
            ),
            .get(
                name: "getPost",
                path: .relative("/showcase/routes/users/{owner}/posts/{id}"),
                security: .unsecured,
                parameters: [.path("owner", .string()), .path("id", .string())],
                response: .predefined.routeEcho.asRef,
                acceptableStatuses: [200],
            ),
            .get(
                name: "getMe",
                path: .relative("/showcase/routes/users/me"),
                security: .unsecured,
                response: .predefined.routeEcho.asRef,
                acceptableStatuses: [200],
            ),
            .get(
                name: "getMyTeamSection",
                path: .relative("/showcase/routes/teams/my team/{section}"),
                security: .unsecured,
                parameters: [.path("section", .string())],
                response: .predefined.routeEcho.asRef,
                acceptableStatuses: [200],
            ),
            .get(
                name: "getTeamEntry",
                path: .relative("/showcase/routes/teams/{team}/{kind}/{entry}"),
                security: .unsecured,
                parameters: [.path("team", .string()), .path("kind", .string()), .path("entry", .string())],
                response: .predefined.routeEcho.asRef,
                acceptableStatuses: [200],
            )
        ],
        references: [.predefined.routeEcho],
    )
}

extension ApiService {
    /// Dynamic objects with one name for their data: the default alternate name, and an explicit one.
    static let notes: ApiService = {
        let text = ApiTypeSchema.object(typeName: "NoteText", properties: [.string("text")])
        let extra = ApiTypeSchema.dynamicObject(
            typeName: "ExtraNote",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "extra",
            objectTypes: [("text", "text", text.asRef)],
        )
        let same = ApiTypeSchema.dynamicObject(
            typeName: "SameNote",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "data",
            alternateObjectDataPropertyName: "data",
            objectTypes: [("text", "text", text.asRef)],
            supportGarbage: false,
            extraProperties: [.string("author")],
        )
        let notes = ApiTypeSchema.object(
            typeName: "NotePair",
            properties: [
                .init(rawName: "extra", propertyName: "extra", dataType: extra.asRef),
                .init(rawName: "same", propertyName: "same", dataType: same.asRef)
            ],
        )
        return ApiService(
            name: "Notes",
            operations: [
                .post(name: "echoNotes", path: .relative("/showcase/notes"), security: .unsecured, request: notes.asRef, response: notes.asRef, acceptableStatuses: [200])
            ],
            references: [text, extra, same, notes],
        )
    }()

    /// Properties with a fixed boolean value, in every place of a body. `agreement-cases.json` lists bodies and what every
    /// server answers.
    static let agreements: ApiService = {
        let clause = ApiTypeSchema.object(typeName: "AgreementClause", properties: [.boolLiteral("accepted", value: true)])
        let signature = ApiTypeSchema.dynamicObject(
            typeName: "AgreementSignature",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "clause",
            objectTypes: [("digital", "digital", clause.asRef)],
            extraProperties: [.boolLiteral("legal", value: true), .boolLiteral("expired", value: false, required: false)],
        )
        let agreement = ApiTypeSchema.object(typeName: "Agreement", properties: [
            .boolLiteral("terms_accepted", propertyName: "termsAccepted", value: true),
            .boolLiteral("withdrawn", value: false, required: false),
            .ref("clause", of: clause).optional,
            .arrayOfRef("clauses", of: clause).optional,
            .ref("signature", of: signature).optional
        ])
        return ApiService(
            name: "Agreements",
            operations: [
                .post(
                    name: "createAgreement",
                    path: .relative("/showcase/agreements"),
                    security: .unsecured,
                    request: agreement.asRef,
                    response: agreement.asRef,
                    acceptableStatuses: [200],
                ),
                .put(
                    name: "replaceAgreements",
                    path: .relative("/showcase/agreements"),
                    security: .unsecured,
                    request: .array(agreement.asRef),
                    response: .array(agreement.asRef),
                    acceptableStatuses: [200],
                )
            ],
            references: [clause, signature, agreement],
        )
    }()

    /// Paths with every kind of text. `path-cases.json` lists the request that every client sends for each operation, and
    /// what every server answers.
    static let paths = ApiService(
        name: "Paths",
        operations: [
            path("plain", "/showcase/paths/café au lait"),
            path("encoded", "/showcase/paths/caf%c3%a9%20noir"),
            path("punctuation", "/showcase/paths/-._~!$&'()*+,;=:@"),
            path("punctuationEncoded", "/showcase/paths/fn%28x%29%2B%3b"),
            path("reserved", "/showcase/paths/%2F%3F%23%25%5C"),
            path("quoted", #"/showcase/paths/"<>[\]^`|%7Bx%7D"#),
            path("percent", "/showcase/paths/100%"),
            path("wildcards", "/showcase/paths/*/**"),
            path("batch", "/showcase/paths/items:batch"),
            path("upper", "/showcase/paths/CASE"),
            path("lower", "/showcase/paths/case"),
            path("hyphen", "/showcase/paths/users/{user-id}", ["user-id": "userId"]),
            path("symbols", "/showcase/paths/groups/{group.id}/a b", ["group.id": "groupId"])
        ],
        references: [.predefined.routeEcho],
    )

    /// Paths with a placeholder in a part of a segment, also listed in `path-cases.json`. Vapor only matches whole segments.
    static let partialPaths = ApiService(
        name: "PartialPaths",
        operations: [
            path("item", "/showcase/paths/items/{id}", ["id": "id"]),
            path("itemCancel", "/showcase/paths/items/{id}:cancel", ["id": "id"]),
            path("file", "/showcase/paths/files/{name}.json", ["name": "name"]),
            path("price", "/showcase/paths/prices/$${amount}*", ["amount": "amount"]),
            path("range", "/showcase/paths/ranges/{low}..{high}", ["low": "low", "high": "high"])
        ],
        references: [.predefined.routeEcho],
    )

    private static func path(_ name: String, _ path: String, _ parameters: KeyValuePairs<String, String> = [:]) -> ApiOperation {
        .get(
            name: name,
            path: .relative(path),
            security: .unsecured,
            parameters: parameters.map { .path($0.key, .string(), propertyName: $0.value) },
            response: .predefined.routeEcho.asRef,
            acceptableStatuses: [200],
        )
    }
}

extension ApiTypeSchema.predefined {
    /// The operation a server ran, and the path parameters it received.
    static let routeEcho: ApiTypeSchema = .object(typeName: "RouteEcho", properties: [
        .string("operation"),
        .array("values", of: .string())
    ])

    /// The date parameters a server received, in the contract's order. A day is midnight in UTC.
    static let dateEcho: ApiTypeSchema = .object(typeName: "DateEcho", properties: [
        .array("dates", of: .date())
    ])

    /// The parameters a server received. `parameter-cases.json` lists requests and what every server reads from them.
    static let valueEcho: ApiTypeSchema = .object(typeName: "ValueEcho", properties: [
        .array("path_numbers", propertyName: "pathNumbers", of: .int64()),
        .int32("count"),
        .int32("signed").optional,
        .uint32("unsigned").optional,
        .uint64("wide").optional,
        .int("whole").optional,
        .bool("flag").optional,
        .ref("visibility", of: .predefined.sampleVisibility).optional,
        .string("text").optional,
        .string("filter_name", propertyName: "filterName").optional,
        .array("numbers", of: .int64()).optional,
        .array("unsigned_numbers", propertyName: "unsignedNumbers", of: .uint32()).optional,
        .array("texts", of: .string()).optional,
        .array("defaulted", of: .string()).optional,
        .int32("header_number", propertyName: "headerNumber").optional,
        .string("header_text", propertyName: "headerText").optional,
        .array("header_numbers", propertyName: "headerNumbers", of: .int64()).optional,
        .array("header_texts", propertyName: "headerTexts", of: .string()).optional,
        .int32("cookie_number", propertyName: "cookieNumber").optional,
        .array("cookie_numbers", propertyName: "cookieNumbers", of: .int64()).optional
    ])

    /// Days and times as JSON. The server answers with the days it received, and with the times of the body followed by
    /// those of the parameters, in the contract's order.
    static let timeEcho: ApiTypeSchema = .object(typeName: "TimeEcho", properties: [
        .array("days", of: .timelessDate),
        .array("times", of: .time)
    ])

    static let idObject: ApiTypeSchema = .object(typeName: "IdObject", properties: [
        .int64("id", equatable: true, hashable: true)
    ])

    static let namedObject: ApiTypeSchema = .object(typeName: "NamedObject", properties: [
        .int64("id", equatable: true, hashable: true),
        .string("name")
    ])

    static let localizedNamedObject: ApiTypeSchema = .object(typeName: "LocalizedNamedObject", properties: [
        .int64("id", equatable: true, hashable: true),
        .ref("name", of: .predefined.localizedData)
    ])

    static let localizedData: ApiTypeSchema = .genericReference(typeName: "LocalizedData", genericTypes: [.string()])

    static let structureType: ApiTypeSchema = .stringEnum(typeName: "StructureType", values: [
        (name: "Plant", rawName: "plant"),
        (name: "ProductionLine", rawName: "production_line"),
        (name: "Workstation", rawName: "workstation"),
        (name: "Equipment", rawName: "equipment")
    ])

    static let auditStamp: ApiTypeSchema = .object(typeName: "AuditStamp", properties: [
        .uuid("created_by", propertyName: "createdBy"),
        .date("created_at"),
        .date("updated_at").optional,
        .string("internal_note").unpublished
    ])

    static let sampleVisibility: ApiTypeSchema = .stringEnum(
        typeName: "SampleVisibility",
        values: [
            (name: "Public", rawName: "public"),
            (name: "Internal", rawName: "internal"),
            (name: "Private", rawName: "private")
        ],
        initialValue: "Public",
        supportGarbage: true,
    )

    static let sampleScore: ApiTypeSchema = .intEnum(
        typeName: "SampleScore",
        values: [
            (name: "Low", rawValue: 10),
            (name: "Medium", rawValue: 50),
            (name: "High", rawValue: 100)
        ],
        initialValue: 50,
    )

    static let primitiveMatrix: ApiTypeSchema = .object(
        typeName: "PrimitiveMatrix",
        properties: [
            .uuid("uuid", equatable: true, hashable: true),
            .string("title", initialValue: "Untitled"),
            .int("count", initialValue: 1),
            .int64("large_count", initialValue: 1),
            .int32("medium_count", initialValue: 1),
            .int16("small_count", initialValue: 1),
            .int8("tiny_count", initialValue: 1),
            .uint("unsigned_count", initialValue: 1),
            .uint64("unsigned_large_count", initialValue: 1),
            .uint32("unsigned_medium_count", initialValue: 1),
            .uint16("unsigned_small_count", initialValue: 1),
            .uint8("unsigned_tiny_count", initialValue: 1),
            .double("ratio", initialValue: 0.5),
            .bool("enabled", initialValue: true),
            .date("created_at"),
            .timelessDate("business_date"),
            .time("business_time"),
            .url("callback_url").optional,
            .binary("payload"),
            .keyedByString("metadata", valueType: .string(), valueOptional: true),
            .arrayOfString("aliases"),
            .arrayOfInt("steps"),
            .ref("visibility", of: .predefined.sampleVisibility),
            .ref("score", of: .predefined.sampleScore),
            .object("audit", of: .predefined.auditStamp),
            .arrayOfRef("related", of: .predefined.namedObject),
            .object("external_window", propertyName: "externalWindow", of: .reference(typeName: "DateInterval", strict: false, imports: ["Foundation"])),
            .bool("archived", initialValue: false)
        ],
        protocols: [
            "Equatable",
            "Hashable"
        ],
    )

    static let emailNotification: ApiTypeSchema = .object(typeName: "EmailNotification", properties: [
        .uuid("id", equatable: true, hashable: true),
        .string("subject"),
        .string("body"),
        .arrayOfString("recipients")
    ], protocols: [
        "Identifiable"
    ])

    static let pushNotification: ApiTypeSchema = .object(typeName: "PushNotification", properties: [
        .uuid("id", equatable: true, hashable: true),
        .string("title"),
        .string("body"),
        .keyedByString("custom_data", valueType: .string(), valueOptional: true)
    ], protocols: [
        "Identifiable"
    ])

    static let notificationEnvelope: ApiTypeSchema = .dynamicObject(
        typeName: "NotificationEnvelope",
        objectTypePropertyName: "channel",
        objectDataPropertyName: "payload",
        alternateObjectDataPropertyName: "data",
        objectTypes: [
            (objectTypeName: "Email", objectTypeRawName: "email", objectType: .predefined.emailNotification.asRef),
            (objectTypeName: "Push", objectTypeRawName: "push", objectType: .predefined.pushNotification.asRef)
        ],
        extraProperties: [
            .ref("visibility", of: .predefined.sampleVisibility),
            .date("sent_at").optional
        ],
    )

    static let uploadReceipt: ApiTypeSchema = .object(typeName: "UploadReceipt", properties: [
        .uuid("upload_id", propertyName: "uploadId", equatable: true, hashable: true),
        .int64("bytes"),
        .stringEnum(
            "state",
            typeName: "UploadState",
            values: [
                (name: "Queued", rawName: "queued"),
                (name: "Stored", rawName: "stored"),
                (name: "Scanned", rawName: "scanned")
            ],
            initialValue: "Queued",
            supportGarbage: false,
        )
    ])

    static let deleteReceiptRequest: ApiTypeSchema = .object(typeName: "DeleteReceiptRequest", properties: [
        .array("upload_ids", propertyName: "uploadIds", of: .uuid),
        .string("reason").optional
    ])

    static let reportRequest: ApiTypeSchema = .object(typeName: "ReportRequest", properties: [
        .string("query"),
        .int("row_limit", propertyName: "rowLimit").optional
    ])

    static let reportProgress: ApiTypeSchema = .object(typeName: "ReportProgress", properties: [
        .double("percent")
    ])

    static let reportRow: ApiTypeSchema = .object(typeName: "ReportRow", properties: [
        .int64("index"),
        .string("value")
    ])

    static let reportSummary: ApiTypeSchema = .object(typeName: "ReportSummary", properties: [
        .int64("row_count", propertyName: "rowCount"),
        .date("completed_at", propertyName: "completedAt")
    ])

    static let reportFailure: ApiTypeSchema = .object(typeName: "ReportFailure", properties: [
        .string("code"),
        .string("message")
    ])

    /// A chat line the client asks to post. The server answers with `accepted` or `rejected` carrying the same request ID.
    static let chatDraft: ApiTypeSchema = .object(typeName: "ChatDraft", properties: [
        .string("request_id", propertyName: "requestId"),
        .string("text")
    ])

    static let chatReceipt: ApiTypeSchema = .object(typeName: "ChatReceipt", properties: [
        .string("request_id", propertyName: "requestId"),
        .string("message_id", propertyName: "messageId")
    ])

    static let chatRejection: ApiTypeSchema = .object(typeName: "ChatRejection", properties: [
        .string("request_id", propertyName: "requestId"),
        .string("reason")
    ])

    static let chatMessage: ApiTypeSchema = .object(typeName: "ChatMessage", properties: [
        .string("message_id", propertyName: "messageId"),
        .string("author"),
        .string("text"),
        .date("sent_at", propertyName: "sentAt")
    ])

    static let chatMember: ApiTypeSchema = .object(typeName: "ChatMember", properties: [
        .string("nickname")
    ])

    static let tenantStatus: ApiTypeSchema = .stringEnum(typeName: "TenantStatus", values: [
        (name: "Trial", rawName: "trial"),
        (name: "Active", rawName: "active"),
        (name: "Suspended", rawName: "suspended")
    ])

    static let apiMeta: ApiTypeSchema = .object(typeName: "ApiMeta", properties: [
        .arrayOfInt("majors")
    ])

    static let productCategory: ApiTypeSchema = .object(typeName: "ProductCategory", properties: [
        .string("id"),
        .string("name")
    ])

    /// A v1 product: a name and a price in cents.
    static let productV1: ApiTypeSchema = .object(typeName: "Product", properties: [
        .string("id"),
        .string("name"),
        .int("price_cents", propertyName: "priceCents")
    ])

    /// A v2 product: the name became a title and the price carries its currency.
    static let productV2: ApiTypeSchema = .object(typeName: "Product", properties: [
        .string("id"),
        .string("title"),
        .ref("price", of: .predefined.money)
    ])

    static let money: ApiTypeSchema = .object(typeName: "Money", properties: [
        .string("amount"),
        .string("currency")
    ])
}

extension ApiRestResource {
    static let structure = ApiRestResource(
        name: "Structure",
        dataType: .object(typeName: "Structure", properties: [
            .string("name"),
            .ref("type", of: .predefined.structureType)
        ]),
        identifierProperty: .int64("id"),
        identifierPathParamType: .int64(),
        operationTypes: [
            .create,
            .update,
            .patch,
            .delete,
            .list([
                .query("text", .string()).optional,
                .query("type", .stringEnumArray(type: .predefined.structureType, defaultValues: nil))
            ], paged: true),
            .retrieve
        ],
        metadataProperties: [
            .date("creation_date"),
            .date("last_update_date")
        ],
        references: [],
        subResources: [],
        subOperations: [],
    )

    static let role = ApiRestResource(
        name: "Role",
        dataType: .object(typeName: "Role", properties: [
            .string("name")
        ]),
        identifierProperty: .int64("id"),
        identifierPathParamType: .int64(),
        operationTypes: [
            .create,
            .update,
            .patch,
            .delete,
            .list([
                .query("text", .string()).optional
            ], paged: true),
            .retrieve
        ],
        metadataProperties: [
            .date("creation_date"),
            .date("last_update_date")
        ],
        references: [],
        subResources: [],
        subOperations: [],
    )

    static let group = ApiRestResource(
        name: "Group",
        dataType: .object(typeName: "Group", properties: [
            .string("name")
        ]),
        identifierProperty: .int64("id"),
        identifierPathParamType: .int64(),
        operationTypes: [
            .create,
            .update,
            .patch,
            .delete,
            .list([
                .query("text", .string()).optional
            ], paged: true),
            .retrieve
        ],
        metadataProperties: [
            .date("creation_date"),
            .date("last_update_date")
        ],
        references: [],
        subResources: [],
        subOperations: [],
    )

    static let user = ApiRestResource(
        name: "User",
        dataType: .object(typeName: "User", properties: [
            .string("first_name"),
            .string("last_name"),
            .string("username"),
            .string("email").optional,
            .string("phone").optional,
            .date("hire_date").optional,
            .date("birth_date").optional,
            .url("picture").optional
        ]),
        identifierProperty: .int64("id"),
        identifierPathParamType: .int64(),
        operationTypes: [
            .create,
            .update,
            .patch,
            .delete,
            .list([
                .query("text", .string()).optional
            ], paged: true),
            .retrieve
        ],
        metadataProperties: [
            .date("creation_date"),
            .date("last_update_date")
        ],
        references: [],
        subOperations: [],
    )

    /// A resource that is not identified by an `id`. A patch cannot withdraw it, nor set the nickname to `null`.
    static let consent = ApiRestResource(
        dataType: .object(typeName: "Consent", properties: [
            .string("email"),
            .boolLiteral("accepted", value: true),
            .string("nickname").omittable,
            .string("comment").optional
        ], protocols: ["Hashable"]),
        identifierProperty: .string("consent_key", propertyName: "consentKey"),
        identifierPathParamType: .string(),
        operationTypes: [.create, .patch, .retrieve],
    )

    static let project = ApiRestResource(
        name: "Project",
        dataType: .object(typeName: "Project", properties: [
            .string("name"),
            .ref("status", of: .predefined.tenantStatus),
            .arrayOfRef("owners", of: .predefined.namedObject),
            .keyedByString("labels", valueType: .string(), valueOptional: true)
        ]),
        identifierProperty: .uuid("id"),
        identifierPathParamType: .string(),
        operationTypes: [
            .create,
            .update,
            .delete,
            .list([
                .query("status", .stringEnumArray(type: .predefined.tenantStatus.asRef, defaultValues: ["active"])).optional,
                .query("include_archived", .bool(false), propertyName: "includeArchived").optional
            ], paged: false),
            .retrieve
        ],
        metadataProperties: [
            .date("creation_date"),
            .date("last_update_date")
        ],
        references: [
            .predefined.tenantStatus
        ],
        subResources: [
            .task
        ],
        subOperations: [
            .post(
                name: "archive",
                path: .relative("/archive"),
                security: .secured,
                parameters: [
                    .query("cascade", .bool(false)).optional
                ],
                request: nil,
                response: .predefined.idObject.asRef,
                acceptableStatuses: [200, 202],
            )
            .idempotent()
        ],
    )

    static let task = ApiRestResource(
        name: "Task",
        dataType: .object(typeName: "Task", properties: [
            .string("title"),
            .string("details").optional,
            .date("due_at").optional,
            .bool("done", initialValue: false)
        ]),
        identifierProperty: .uuid("id"),
        identifierPathParamType: .string(),
        operationTypes: [
            .create,
            .patch,
            .list([
                .query("done", .bool()).optional
            ], paged: true),
            .retrieve
        ],
        metadataProperties: [
            .date("creation_date"),
            .date("last_update_date")
        ],
        subOperations: [
            .patch(
                name: "complete",
                path: .relative("/complete"),
                security: .optional,
                parameters: [
                    .query("notify", .bool(true)).optional
                ],
                request: .object(typeName: "CompleteTaskRequest", properties: [
                    .date("completed_at")
                ]),
                response: .predefined.idObject.asRef,
            )
        ],
    )
}

private extension ApiModule {
    var linuxPortableVaporSample: ApiModule {
        ApiModule(
            name: name,
            // Vapor refuses a placeholder that is only a part of a segment.
            definitions: definitions.filter { $0.name != ApiService.partialPaths.name }.map(\.linuxPortableVaporSample),
            references: references.map(\.linuxPortableVaporSample),
        )
    }
}

private extension ApiService {
    var linuxPortableVaporSample: ApiService {
        ApiService(
            name: name,
            operations: operations.map(\.linuxPortableVaporSample),
            references: referencedTypes.map(\.linuxPortableVaporSample),
        )
    }
}

private extension ApiOperation {
    var linuxPortableVaporSample: ApiOperation {
        ApiOperation(
            name: name,
            method: method,
            path: path,
            security: security,
            parameters: parameters,
            request: request.linuxPortableVaporSample,
            repeatedMultipartParts: repeatedMultipartParts,
            optionalMultipartParts: optionalMultipartParts,
            textMultipartParts: textMultipartParts,
            maxMultipartParts: maxMultipartParts,
            response: response.linuxPortableVaporSample,
            acceptableStatuses: acceptableStatuses,
            extraImports: extraImports.linuxPortableVaporSampleImports,
            majors: majors,
        )
    }
}

private extension ApiRequestBody {
    var linuxPortableVaporSample: ApiRequestBody {
        switch self {
            case .none,
                 .binary,
                 .file,
                 .multiPart:
                self
            case let .json(dataType):
                .json(dataType?.linuxPortableVaporSample)
        }
    }
}

private extension ApiChannelMessage {
    var linuxPortableVaporSample: ApiChannelMessage {
        ApiChannelMessage(rawName, dataType?.linuxPortableVaporSample, propertyName: propertyName)
    }
}

private extension ApiResponseBody {
    var linuxPortableVaporSample: ApiResponseBody {
        switch self {
            case .none,
                 .binary:
                self
            case let .json(dataType):
                .json(dataType?.linuxPortableVaporSample)
            case let .eventStream(stream):
                .eventStream(resumable: stream.resumable, events: stream.events.map { event in
                    ApiStreamEvent(event.rawName, event.dataType?.linuxPortableVaporSample, propertyName: event.propertyName)
                })
            case let .messageChannel(channel):
                .messageChannel(ApiMessageChannel(
                    clientMessages: channel.clientMessages.map(\.linuxPortableVaporSample),
                    serverMessages: channel.serverMessages.map(\.linuxPortableVaporSample),
                ))
        }
    }
}

private extension ApiTypeSchema {
    var linuxPortableVaporSample: ApiTypeSchema {
        switch self {
            case let .object(typeName, properties, protocols, imports, isValueType, uuid):
                return .object(
                    typeName: typeName,
                    properties: properties.map(\.linuxPortableVaporSample),
                    protocols: protocols,
                    imports: imports.linuxPortableVaporSampleImports,
                    isValueType: isValueType,
                    uuid: uuid,
                )
            case let .dynamicObject(
                typeName,
                objectTypePropertyName,
                objectDataPropertyName,
                alternateObjectDataPropertyName,
                objectTypes,
                supportGarbage,
                imports,
                uuid,
                extraProperties,
            ):
                return .dynamicObject(
                    typeName: typeName,
                    objectTypePropertyName: objectTypePropertyName,
                    objectDataPropertyName: objectDataPropertyName,
                    alternateObjectDataPropertyName: alternateObjectDataPropertyName,
                    objectTypes: objectTypes.map {
                        (
                            objectTypeName: $0.objectTypeName,
                            objectTypeRawName: $0.objectTypeRawName,
                            objectType: $0.objectType.linuxPortableVaporSample,
                        )
                    },
                    supportGarbage: supportGarbage,
                    imports: imports.linuxPortableVaporSampleImports,
                    uuid: uuid,
                    extraProperties: extraProperties.map(\.linuxPortableVaporSample),
                )
            case let .reference(typeName, strict, imports, uuid, dataType):
                if !strict, imports.contains(where: \.isForbiddenVaporSampleImport) {
                    return .string()
                }
                return .reference(
                    typeName: typeName,
                    strict: strict,
                    imports: imports.linuxPortableVaporSampleImports,
                    uuid: uuid,
                    dataType: dataType?.linuxPortableVaporSample,
                )
            case let .array(dataType):
                return .array(dataType.linuxPortableVaporSample)
            case let .keyedByString(dataType, isOptional):
                return .keyedByString(dataType.linuxPortableVaporSample, isOptional: isOptional)
            case let .genericReference(typeName, genericTypes):
                return .genericReference(typeName: typeName, genericTypes: genericTypes.map(\.linuxPortableVaporSample))
            default:
                return self
        }
    }
}

private extension ApiModelProperty {
    var linuxPortableVaporSample: ApiModelProperty {
        var property = self
        property.dataType = dataType.linuxPortableVaporSample
        return property
    }
}

private extension [ApiImport] {
    var linuxPortableVaporSampleImports: [ApiImport] {
        filter { !$0.isForbiddenVaporSampleImport }
    }
}

private extension ApiImport {
    var isForbiddenVaporSampleImport: Bool {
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
            "SLFoundation",
            "SwiftUI",
            "UIKit",
            "UniformTypeIdentifiers",
            "UserNotifications",
            "WebKit"
        ]).contains(name)
    }
}
