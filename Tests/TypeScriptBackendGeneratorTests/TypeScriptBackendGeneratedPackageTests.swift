import Foundation
import GeneratorModels
import Testing
@testable import TypeScriptBackendGenerator

struct TypeScriptBackendGeneratedPackageTests {
    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated models distinguish omission from explicit null`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let update = ApiTypeSchema.object(typeName: "UpdateFields", properties: [
            .string("name").omittable,
            .string("nullable_note", propertyName: "nullableNote").optional
        ])
        let operation = ApiOperation.post(
            name: "update",
            path: .relative("/fields"),
            security: .unsecured,
            request: update.asRef,
            response: update.asRef,
        )
        let package = ApiPackage(
            name: "FieldPresence",
            targetDirUrl: root,
            modules: [ApiModule(name: "Fields", definitions: [ApiService(name: "Updates", operations: [operation], references: [update])])],
        )

        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let files = try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles()
        let models = try #require(files.first { $0.relativePath == "src/generated/models.ts" }?.contents)
        #expect(models.contains("name?: string | undefined;"))
        #expect(models.contains("nullableNote?: string | null | undefined;"))
        for file in files {
            try file.write(to: root)
        }
        try """
        import assert from "node:assert/strict";
        import { decodeUpdateFields, encodeUpdateFields } from "./dist/generated/models.js";

        assert.equal(decodeUpdateFields({}).name, undefined);
        assert.equal(decodeUpdateFields({ name: "Ada" }).name, "Ada");
        assert.throws(() => decodeUpdateFields({ name: null }));
        assert.equal(decodeUpdateFields({ nullable_note: null }).nullableNote, null);
        assert.equal(JSON.stringify(encodeUpdateFields({})), "{}");
        assert.equal(JSON.stringify(encodeUpdateFields({ name: "Ada", nullableNote: null })), '{"name":"Ada","nullable_note":null}');
        assert.throws(() => encodeUpdateFields({ name: null }));
        """.write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)

        try run(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try run(["run", "build"], in: root)
        try run(["exec", "--", "node", "test.mjs"], in: root)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated models reuse one wire schema per type`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let address = ApiTypeSchema.object(typeName: "Address", properties: [.string("street_name", propertyName: "streetName")])
        let profile = ApiTypeSchema.object(typeName: "Profile", properties: [
            .uuid("id"),
            .arrayOfRef("addresses", of: address)
        ])
        let operation = ApiOperation.post(
            name: "create",
            path: .relative("/profiles"),
            security: .unsecured,
            request: profile.asRef,
            response: profile.asRef,
        )
        let package = ApiPackage(
            name: "SchemaReuse",
            targetDirUrl: root,
            modules: [ApiModule(name: "Profiles", definitions: [ApiService(name: "Profiles", operations: [operation], references: [profile, address])])],
        )

        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles() {
            try file.write(to: root)
        }
        try """
        import assert from "node:assert/strict";
        import { AddressWireSchema, ProfileWireSchema, decodeProfile, encodeProfile } from "./dist/generated/models.js";

        assert.equal(ProfileWireSchema(), ProfileWireSchema());
        assert.equal(ProfileWireSchema().shape.addresses.element, AddressWireSchema());
        const wire = { id: "3f2504e0-4f89-11d3-9a0c-0305e82c3301", addresses: [{ street_name: "Main" }] };
        assert.deepEqual(encodeProfile(decodeProfile(wire)), wire);
        assert.throws(() => decodeProfile({ ...wire, id: "not-a-uuid" }));
        assert.throws(() => decodeProfile({ ...wire, addresses: [{}] }));
        """.write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)

        try run(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try run(["run", "build"], in: root)
        try run(["exec", "--", "node", "test.mjs"], in: root)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package compiles and serves its route`() throws {
        let dumpPath = ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_DUMP_PATH"]
        let root = dumpPath.map(URL.init(fileURLWithPath:)) ?? FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer {
            if dumpPath == nil {
                try? FileManager.default.removeItem(at: root)
            }
        }

        let address = ApiTypeSchema.object(
            typeName: "Address",
            properties: [
                .string("street_name", propertyName: "streetName"),
                .bool("verified")
            ],
        )
        let profile = ApiTypeSchema.object(
            typeName: "Profile",
            properties: [
                .ref("address", of: address),
                .arrayOfRef("previous_addresses", propertyName: "previousAddresses", of: address),
                .keyedByString("labels", valueType: .string(), required: false, valueOptional: true),
                .string("nickname", required: false)
            ],
        )
        let state = ApiTypeSchema.stringEnum(
            typeName: "State",
            values: [(name: "inProgress", rawName: "in-progress")],
            initialValue: "inProgress",
            supportGarbage: true,
        )
        let magnitude = ApiTypeSchema.intEnum(
            typeName: "Magnitude",
            values: [
                (name: "small", rawValue: 1),
                (name: "maximum", rawValue: 9_223_372_036_854_775_807)
            ],
        )
        let messagePayload = ApiTypeSchema.object(
            typeName: "MessagePayload",
            properties: [.string("message_text", propertyName: "messageText")],
        )
        let imagePayload = ApiTypeSchema.object(
            typeName: "ImagePayload",
            properties: [.string("image_url", propertyName: "imageUrl")],
        )
        let eventEnvelope = ApiTypeSchema.dynamicObject(
            typeName: "EventEnvelope",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "payload",
            alternateObjectDataPropertyName: "data",
            objectTypes: [
                (objectTypeName: "Message", objectTypeRawName: "message", objectType: messagePayload.asRef),
                (objectTypeName: "Image", objectTypeRawName: "image", objectType: imagePayload.asRef)
            ],
            supportGarbage: true,
            extraProperties: [
                .bool("visible", required: false),
                .keyedByString("metadata", valueType: .string(), required: false, valueOptional: true)
            ],
        )
        let embeddedEnvelope = ApiTypeSchema.dynamicObject(
            typeName: "EmbeddedEventEnvelope",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "__self__",
            objectTypes: [
                (objectTypeName: "Message", objectTypeRawName: "message", objectType: messagePayload.asRef)
            ],
            extraProperties: [.bool("visible", required: false)],
        )
        let patchedUser = ApiTypeSchema.object(
            typeName: "PatchedUser",
            properties: [
                ApiModelProperty(rawName: "display_name", propertyName: "displayName", dataType: .string().asPatchable),
                ApiModelProperty(rawName: "profile_data", propertyName: "profile", dataType: profile.asPatchable),
                .string("nickname", required: false),
                .keyedByString("labels", valueType: .string(), required: false, valueOptional: true)
            ],
        )
        let transformedUser = ApiTypeSchema.object(
            typeName: "TransformedUser",
            properties: [
                .string("display_name", propertyName: "displayName"),
                .bool("active")
            ],
        )
        let externalEnvelope = ApiTypeSchema.object(
            typeName: "ExternalEnvelope",
            properties: [
                ApiModelProperty(
                    rawName: "external_user",
                    propertyName: "externalUser",
                    dataType: .reference(typeName: "ExternalUser", strict: false),
                ),
                ApiModelProperty(
                    rawName: "paged_results",
                    propertyName: "pagedResults",
                    dataType: .genericReference(typeName: "PagedResults", genericTypes: [.string()]),
                )
            ],
        )
        let user = ApiTypeSchema.object(
            typeName: "User",
            properties: [
                .string("display_name", propertyName: "displayName"),
                .bool("active"),
                .double("score"),
                .ref("profile", of: profile),
                .ref("state", of: state),
                .ref("magnitude", of: magnitude),
                .date("created_at", propertyName: "createdAt"),
                .url("website"),
                .binary("payload"),
                .uuid("identifier"),
                .timelessDate("business_date", propertyName: "businessDate"),
                .time("business_time", propertyName: "businessTime"),
                .int64("id"),
                .uint64("count"),
                .int32("attempts")
            ],
        )
        let operation = ApiOperation.post(
            name: "create",
            path: .relative("/users"),
            security: .unsecured,
            request: user.asRef,
            response: user.asRef,
            acceptableStatuses: [200],
        )
        let eventOperation = ApiOperation.post(
            name: "createEvent",
            path: .relative("/events"),
            security: .unsecured,
            request: eventEnvelope.asRef,
            response: eventEnvelope.asRef,
            acceptableStatuses: [200],
        )
        let embeddedOperation = ApiOperation.post(
            name: "createEmbedded",
            path: .relative("/embedded-events"),
            security: .unsecured,
            request: embeddedEnvelope.asRef,
            response: embeddedEnvelope.asRef,
            acceptableStatuses: [200],
        )
        let patchOperation = ApiOperation.patch(
            name: "update",
            path: .relative("/users/patch"),
            security: .unsecured,
            request: patchedUser.asRef,
            response: patchedUser.asRef,
            acceptableStatuses: [200],
        )
        let transformOperation = ApiOperation.post(
            name: "transform",
            path: .relative("/transformed-users"),
            security: .unsecured,
            request: transformedUser.asRef,
            response: transformedUser.asRef,
            acceptableStatuses: [200],
        )
        let externalOperation = ApiOperation.post(
            name: "external",
            path: .relative("/external"),
            security: .unsecured,
            request: externalEnvelope.asRef,
            response: externalEnvelope.asRef,
            acceptableStatuses: [200],
        )
        let package = ApiPackage(
            name: "Example",
            targetDirUrl: root,
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(
                        name: "Users",
                        operations: [operation, eventOperation, embeddedOperation, patchOperation, transformOperation, externalOperation],
                        references: [user, profile, address, state, magnitude, eventEnvelope, embeddedEnvelope, patchedUser, transformedUser, externalEnvelope, messagePayload, imagePayload],
                    )
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )

        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles() {
            try file.write(to: root)
        }
        if dumpPath != nil {
            return
        }
        try typeFixture().write(
            to: root.appendingPathComponent("src/handler-fixture.ts"),
            atomically: true,
            encoding: .utf8,
        )
        try runtimeTest().write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)

        try run(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try run(["run", "build"], in: root)
        try run(["exec", "--", "node", "test.mjs"], in: root)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package serves root generic bodies`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let address = ApiTypeSchema.object(typeName: "Address", properties: [.string("street_name", propertyName: "streetName")])
        let pagedAddresses = ApiTypeSchema.genericReference(typeName: "PagedResults", genericTypes: [address.asRef])
        let operations = [
            ApiOperation.get(name: "list", path: .relative("/addresses"), security: .unsecured, response: pagedAddresses),
            ApiOperation.post(name: "importPage", path: .relative("/addresses/import"), security: .unsecured, request: pagedAddresses, response: .array(address.asRef)),
            ApiOperation.patch(name: "patchHome", path: .relative("/addresses/home"), security: .unsecured, request: address.asPatchable, response: address.asRef)
        ]
        let package = ApiPackage(
            name: "Places",
            targetDirUrl: root,
            modules: [ApiModule(name: "Places", definitions: [ApiService(name: "Addresses", operations: operations, references: [address])])],
        )

        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles() {
            try file.write(to: root)
        }
        try rootGenericBodiesRuntimeTest().write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)

        try run(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try run(["run", "build"], in: root)
        try run(["exec", "--", "node", "test.mjs"], in: root)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package serves declared public errors`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let success = ApiTypeSchema.object(typeName: "Success", properties: [.string("value")])
        let failure = ApiTypeSchema.object(typeName: "Failure", properties: [.string("code")])
        let operation = ApiOperation.get(
            name: "read",
            path: .relative("/records"),
            security: .unsecured,
            response: success.asRef,
            publicErrors: [.init(status: 409, response: .json(failure.asRef))],
        )
        let package = ApiPackage(
            name: "Errors",
            targetDirUrl: root,
            modules: [ApiModule(name: "Records", definitions: [ApiService(name: "Records", operations: [operation], references: [success, failure])])],
        )

        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles() {
            try file.write(to: root)
        }
        try publicErrorRuntimeTest().write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)

        try run(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try run(["run", "build"], in: root)
        try run(["exec", "--", "node", "test.mjs"], in: root)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package serves a success response with its own model`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let report = ApiTypeSchema.object(typeName: "Report", properties: [.string("text")])
        let progress = ApiTypeSchema.object(typeName: "Progress", properties: [.int32("percent_done", propertyName: "percentDone")])
        let operation = ApiOperation.get(
            name: "read",
            path: .relative("/reports/{id}"),
            security: .unsecured,
            parameters: [.path("id", .string())],
            response: report.asRef,
            acceptableStatuses: [200, 202],
        ).withSuccessResponse(status: 202, response: .json(progress.asRef), requiredHeaders: ["Retry-After"])
        let package = ApiPackage(
            name: "Reports",
            targetDirUrl: root,
            modules: [ApiModule(name: "Work", definitions: [ApiService(name: "Reports", operations: [operation], references: [report, progress])])],
        )

        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles() {
            try file.write(to: root)
        }
        // Typed handlers, so that the build checks the type of the override too.
        try """
        import express from "express";
        import { z } from "zod";
        import { generatedResponse, registerGeneratedRoutes } from "./generated/index.js";

        export const app = express();
        registerGeneratedRoutes(app, {
            workReportsRead: async ({ id }) => {
                switch (id) {
                    case "done": return { text: "ready" };
                    case "running": return generatedResponse({ percentDone: 40 }, { status: 202, headers: { "Retry-After": "5" } });
                    default: return generatedResponse({ percentDone: 40 }, { status: 202 });
                }
            }
        });

        // One output schema handles the bodies of both statuses.
        const output = z.union([
            z.string().transform((text) => ({ text })),
            z.number().transform((percentDone) => ({ percentDone }))
        ]);
        export const boundApp = express();
        registerGeneratedRoutes(boundApp, {
            workReportsRead: async ({ id }) => id === "done"
                ? "ready"
                : generatedResponse(40, { status: 202, headers: { "Retry-After": "5" } })
        }, { workReportsRead: { output } });
        """.write(to: root.appendingPathComponent("src/server.ts"), atomically: true, encoding: .utf8)
        try """
        import assert from "node:assert/strict";
        import { app, boundApp } from "./dist/server.js";

        for (const application of [app, boundApp]) {
            const server = application.listen(0, "127.0.0.1");
            await new Promise((resolve) => server.once("listening", resolve));
            const base = `http://127.0.0.1:${server.address().port}/reports`;
            try {
                const done = await fetch(`${base}/done`);
                assert.deepEqual([done.status, await done.json()], [200, { text: "ready" }]);
                const running = await fetch(`${base}/running`);
                assert.deepEqual([running.status, running.headers.get("retry-after"), await running.json()], [202, "5", { percent_done: 40 }]);
                if (application === app) {
                    assert.equal((await fetch(`${base}/missing-header`)).status, 500);
                }
            } finally {
                server.close();
            }
        }
        """.write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)

        try run(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try run(["run", "build"], in: root)
        try run(["exec", "--", "node", "test.mjs"], in: root)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package preserves raw and bodyless transport`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let upload = ApiOperation.post(
            name: "upload",
            path: .relative("/upload"),
            security: .unsecured,
            requestType: .binary(mimeType: "application/json"),
            responseType: .binary(mimeType: "image/png"),
            acceptableStatuses: [201, 204],
        )
        let health = ApiOperation(
            name: "health",
            method: .get,
            path: .relative("/health"),
            security: .unsecured,
            parameters: [],
            request: .none,
            response: .none,
            acceptableStatuses: [204],
            extraImports: [],
        )
        let fileUpload = ApiOperation.post(
            name: "fileUpload",
            path: .relative("/file-upload"),
            security: .unsecured,
            requestType: .file,
            responseType: .binary(mimeType: "application/octet-stream"),
            acceptableStatuses: [200],
        )
        let receipt = ApiOperation(
            name: "receipt",
            method: .get,
            path: .relative("/receipts/{id}"),
            security: .unsecured,
            parameters: [.path("id", .string())],
            request: .none,
            response: .binary(mimeType: "image/png"),
            acceptableStatuses: [200, 302],
            extraImports: [],
        ).withSuccessResponse(status: 302, response: .none, requiredHeaders: ["Location"])
        let package = ApiPackage(
            name: "RawExample",
            targetDirUrl: root,
            modules: [ApiModule(name: "Files", definitions: [ApiService(name: "Transport", operations: [upload, fileUpload, health, receipt])])],
        )

        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles() {
            try file.write(to: root)
        }
        try rawRuntimeTest().write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)

        try run(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try run(["run", "build"], in: root)
        try run(["exec", "--", "node", "test.mjs"], in: root)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package integrates authentication context and application errors`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let payload = ApiTypeSchema.object(typeName: "Payload", properties: [.string("value")])
        let result = ApiTypeSchema.object(
            typeName: "PolicyResult",
            properties: [
                .string("policy"),
                .string("identity", required: false),
                .string("value")
            ],
        )
        let secured = ApiOperation.get(
            name: "secured",
            path: .relative("/secured/{id}"),
            security: .secured,
            parameters: [.path("id", .string())],
            response: result.asRef,
        )
        let optional = ApiOperation.get(
            name: "optional",
            path: .relative("/optional"),
            security: .optional,
            response: result.asRef,
        )
        let publicOperation = ApiOperation.post(
            name: "public",
            path: .relative("/public"),
            security: .unsecured,
            request: payload.asRef,
            response: result.asRef,
            acceptableStatuses: [200],
        )
        let package = ApiPackage(
            name: "PolicyExample",
            targetDirUrl: root,
            modules: [
                ApiModule(name: "Auth", definitions: [
                    ApiService(name: "Policies", operations: [secured, optional, publicOperation], references: [payload, result])
                ])
            ],
        )

        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles() {
            try file.write(to: root)
        }
        try securityTypeFixture().write(
            to: root.appendingPathComponent("src/security-fixture.ts"),
            atomically: true,
            encoding: .utf8,
        )
        try securityRuntimeTest().write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)

        try run(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try run(["run", "build"], in: root)
        try run(["exec", "--", "node", "test.mjs"], in: root)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package serves structured and raw multipart requests`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let result = ApiTypeSchema.object(
            typeName: "UploadResult",
            properties: [
                .string("filename"),
                .int32("size"),
                .string("metadata"),
                .string("additional"),
                .int32("repeat_count", propertyName: "repeatCount")
            ],
        )
        let profile = ApiOperation.postMultipart(
            name: "profile",
            path: .relative("/profile"),
            security: .secured,
            parameters: [.query("compress", .bool()).optional],
            multiParts: ["file", "metadata"],
            response: result.asRef,
            acceptableStatuses: [200],
        )
        let rawReceipt = ApiOperation.post(
            name: "rawReceipt",
            path: .relative("/raw-receipts"),
            security: .unsecured,
            requestType: .binary(mimeType: "multipart/form-data"),
            responseType: .binary(mimeType: "multipart/form-data"),
            acceptableStatuses: [200],
        )
        let package = ApiPackage(
            name: "MultipartExample",
            targetDirUrl: root,
            modules: [
                ApiModule(name: "Files", definitions: [
                    ApiService(name: "Uploads", operations: [profile, rawReceipt], references: [result])
                ])
            ],
        )

        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles() {
            try file.write(to: root)
        }
        try multipartTypeFixture().write(
            to: root.appendingPathComponent("src/multipart-fixture.ts"),
            atomically: true,
            encoding: .utf8,
        )
        try multipartRuntimeTest().write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)

        try run(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try run(["run", "build"], in: root)
        try run(["exec", "--", "node", "test.mjs"], in: root)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package serves complete numeric and root body matrix`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let matrix = ApiTypeSchema.object(
            typeName: "NumericMatrix",
            properties: [
                .int("platform_signed", propertyName: "platformSigned"),
                .uint("platform_unsigned", propertyName: "platformUnsigned"),
                .int8("tiny_signed", propertyName: "tinySigned"),
                .int16("small_signed", propertyName: "smallSigned"),
                .int32("medium_signed", propertyName: "mediumSigned"),
                .uint8("tiny_unsigned", propertyName: "tinyUnsigned"),
                .uint16("small_unsigned", propertyName: "smallUnsigned"),
                .uint32("medium_unsigned", propertyName: "mediumUnsigned"),
                .array("wide_values", propertyName: "wideValues", of: .int64()),
                .array("unsigned_values", propertyName: "unsignedValues", of: .uint64()),
                .keyedByString("wide_map", propertyName: "wideMap", valueType: .int64()),
                .string("internal_note", propertyName: "internalNote").unpublished
            ],
        )
        let operations = [
            ApiOperation.post(
                name: "echoMatrix",
                path: .relative("/matrix"),
                security: .unsecured,
                request: matrix.asRef,
                response: matrix.asRef,
            ),
            ApiOperation(
                name: "putWide",
                method: .put,
                path: .relative("/root/wide"),
                security: .unsecured,
                parameters: [],
                request: .json(.int64()),
                response: .json(.int64()),
                acceptableStatuses: [200],
                extraImports: [],
            ),
            ApiOperation(
                name: "deleteArray",
                method: .delete,
                path: .relative("/root/array"),
                security: .unsecured,
                parameters: [],
                request: .json(.array(.uint32())),
                response: .json(.array(.uint32())),
                acceptableStatuses: [200],
                extraImports: [],
            ),
            ApiOperation.post(
                name: "echoDictionary",
                path: .relative("/root/dictionary"),
                security: .unsecured,
                request: .keyedByString(.int16()),
                response: .keyedByString(.int16()),
            )
        ]
        let package = ApiPackage(
            name: "MatrixExample",
            targetDirUrl: root,
            modules: [
                ApiModule(name: "Matrix", definitions: [
                    ApiService(name: "Scalars", operations: operations, references: [matrix])
                ])
            ],
        )

        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles() {
            try file.write(to: root)
        }
        try numericMatrixTypeFixture().write(
            to: root.appendingPathComponent("src/matrix-fixture.ts"),
            atomically: true,
            encoding: .utf8,
        )
        try numericMatrixRuntimeTest().write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)

        try run(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try run(["run", "build"], in: root)
        try run(["exec", "--", "node", "test.mjs"], in: root)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package binds route parameters over HTTP`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let observed = ApiTypeSchema.object(
            typeName: "Observed",
            properties: [
                .string("user_id", propertyName: "userId"),
                .array("tags", of: .string()),
                .string("state"),
                .string("magnitude"),
                .array("flags", of: .bool()),
                .array("integers", of: .string()),
                .array("states", of: .string()),
                .array("magnitudes", of: .string()),
                .string("trace"),
                .string("session"),
                .string("when"),
                .string("date"),
                .string("time"),
                .int32("limit"),
                .int32("small"),
                .bool("enabled")
            ],
        )
        let state = ApiTypeSchema.stringEnum(
            typeName: "State",
            values: [(name: "ready", rawName: "ready")],
        )
        let magnitude = ApiTypeSchema.intEnum(
            typeName: "Magnitude",
            values: [
                (name: "small", rawValue: 1),
                (name: "maximum", rawValue: 9_223_372_036_854_775_807)
            ],
        )
        let operation = ApiOperation(
            name: "inspect",
            method: .get,
            path: .relative("/users/{user_id}"),
            security: .unsecured,
            parameters: [
                .path("user_id", .int64(), propertyName: "userId"),
                .query("include_tags", .stringArray(), propertyName: "includeTags", required: false),
                .query("state", .stringEnumValue(type: state.asRef), propertyName: "state"),
                .query("magnitude", .intEnumValue(type: magnitude.asRef), propertyName: "magnitude"),
                .query("flags", .boolArray(), propertyName: "flags"),
                .query("integers", .int64Array(), propertyName: "integers"),
                .query("states", .stringEnumArray(type: state.asRef), propertyName: "states"),
                .query("magnitudes", .intEnumArray(type: magnitude.asRef), propertyName: "magnitudes"),
                .query("when", .dateTime, propertyName: "when"),
                .query("date", .date, propertyName: "date"),
                .query("time", .time, propertyName: "time"),
                .query("limit", .int32(), propertyName: "limit"),
                .query("small", .uint16(), propertyName: "small"),
                .header("X-Trace", .string(), propertyName: "trace"),
                .header("X-Enabled", .bool(), propertyName: "enabled"),
                .cookie("session_id", .string(), propertyName: "sessionId")
            ],
            request: .none,
            response: .json(observed.asRef),
            acceptableStatuses: [200],
            extraImports: [],
        )
        let escapedPathOperation = ApiOperation(
            name: "inspectFile",
            method: .get,
            path: .relative("/files/{file_name}"),
            security: .unsecured,
            parameters: [.path("file_name", .string(), propertyName: "fileName")],
            request: .none,
            response: .json(.string()),
            acceptableStatuses: [200],
            extraImports: [],
        )
        let numericParameterOperation = ApiOperation.get(
            name: "inspectNumericParameters",
            path: .relative("/numeric-parameters"),
            security: .unsecured,
            parameters: [
                .query("signed", .int()),
                .query("signed_array", .intArray(), propertyName: "signedArray"),
                .query("small_signed", .int16(), propertyName: "smallSigned"),
                .query("small_signed_array", .int16Array(), propertyName: "smallSignedArray"),
                .query("medium_signed_array", .int32Array(), propertyName: "mediumSignedArray"),
                .query("unsigned", .uint()),
                .query("unsigned_array", .uintArray(), propertyName: "unsignedArray"),
                .query("small_unsigned_array", .uint16Array(), propertyName: "smallUnsignedArray"),
                .query("medium_unsigned", .uint32(), propertyName: "mediumUnsigned"),
                .query("medium_unsigned_array", .uint32Array(), propertyName: "mediumUnsignedArray"),
                .query("large_unsigned", .uint64(), propertyName: "largeUnsigned"),
                .query("large_unsigned_array", .uint64Array(), propertyName: "largeUnsignedArray")
            ],
            response: .string(),
        )
        let package = ApiPackage(
            name: "ParameterExample",
            targetDirUrl: root,
            modules: [ApiModule(
                name: "Admin",
                definitions: [ApiService(name: "Users", operations: [operation, escapedPathOperation, numericParameterOperation], references: [observed, state, magnitude])]
            )],
        )

        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles() {
            try file.write(to: root)
        }
        try parameterRuntimeTest().write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)

        try run(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try run(["run", "build"], in: root)
        try run(["exec", "--", "node", "test.mjs"], in: root)
    }

    private func run(_ arguments: [String], in directory: URL) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = ["npm"] + arguments
        process.currentDirectoryURL = directory
        let output = Pipe()
        process.standardOutput = output
        process.standardError = output
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else {
            let text = String(data: output.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
            throw NSError(domain: "TypeScriptBackendGeneratedPackageTests", code: Int(process.terminationStatus), userInfo: [NSLocalizedDescriptionKey: text])
        }
    }

    private func rawRuntimeTest() -> String {
        """
        import assert from "node:assert/strict";
        import express from "express";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";
        import { GeneratedValidationError } from "./dist/generated/runtime.js";
        import { generatedResponse } from "./dist/generated/runtime.js";

        const app = express();
        const handlers = {
            filesTransportUpload: async (input) => generatedResponse(input, {
                status: 201,
                headers: { "x-page": "1" }
            }),
            filesTransportFileUpload: async (input) => generatedResponse(input),
            filesTransportHealth: async () => generatedResponse(undefined, {
                status: 204,
                headers: { "x-health": "ok" }
            }),
            filesTransportReceipt: async (input) => {
                if (input.id === "signed") {
                    return generatedResponse(undefined, {
                        status: 302,
                        headers: { Location: "https://example.com/signed-receipt" }
                    });
                }
                if (input.id === "missing-location") {
                    return generatedResponse(undefined, { status: 302 });
                }
                if (input.id === "invalid-body") {
                    return generatedResponse(new Uint8Array([9]), {
                        status: 302,
                        headers: { Location: "https://example.com/signed-receipt" }
                    });
                }
                return generatedResponse(new Uint8Array([137, 80, 78, 71]), {
                    status: 200,
                    headers: {
                        "Content-Type": "image/heic",
                        "Content-Disposition": "inline; filename=receipt.heic",
                        Vary: "Authorization",
                        "Cache-Control": "private, no-store",
                        Pragma: "no-cache",
                        Expires: "0"
                    }
                });
            }
        };
        registerGeneratedRoutes(app, handlers);
        app.use((error, _request, response, _next) => {
            const status = error instanceof GeneratedValidationError && error.phase === "input" ? 400 : 500;
            response.status(status).json({ error: "Request failed" });
        });
        const server = app.listen(0);
        await new Promise((resolve) => server.once("listening", resolve));
        try {
            const address = server.address();
            const requestBytes = new Uint8Array([0, 255, 1, 10]);
            const upload = await fetch(`http://127.0.0.1:${address.port}/upload`, {
                method: "POST",
                headers: { "content-type": "application/json" },
                body: requestBytes
            });
            assert.equal(upload.status, 201);
            assert.equal(upload.headers.get("content-type"), "image/png");
            assert.equal(upload.headers.get("x-page"), "1");
            assert.deepEqual(new Uint8Array(await upload.arrayBuffer()), requestBytes);

            const fileBytes = new Uint8Array([9, 8, 7, 6]);
            const fileUpload = await fetch(`http://127.0.0.1:${address.port}/file-upload`, {
                method: "POST",
                headers: { "content-type": "application/octet-stream" },
                body: fileBytes
            });
            assert.equal(fileUpload.status, 200);
            assert.equal(fileUpload.headers.get("content-type"), "application/octet-stream");
            assert.deepEqual(new Uint8Array(await fileUpload.arrayBuffer()), fileBytes);

            const health = await fetch(`http://127.0.0.1:${address.port}/health`);
            assert.equal(health.status, 204);
            assert.equal(health.headers.get("x-health"), "ok");
            assert.equal(await health.text(), "");

            const image = await fetch(`http://127.0.0.1:${address.port}/receipts/image`);
            assert.equal(image.status, 200);
            assert.equal(image.headers.get("content-type"), "image/heic");
            assert.equal(image.headers.get("content-disposition"), "inline; filename=receipt.heic");
            assert.equal(image.headers.get("vary"), "Authorization");
            assert.equal(image.headers.get("cache-control"), "private, no-store");
            assert.equal(image.headers.get("pragma"), "no-cache");
            assert.equal(image.headers.get("expires"), "0");
            assert.deepEqual(new Uint8Array(await image.arrayBuffer()), new Uint8Array([137, 80, 78, 71]));

            const redirect = await fetch(`http://127.0.0.1:${address.port}/receipts/signed`, { redirect: "manual" });
            assert.equal(redirect.status, 302);
            assert.equal(redirect.headers.get("location"), "https://example.com/signed-receipt");
            assert.equal(await redirect.text(), "");

            const missingLocation = await fetch(`http://127.0.0.1:${address.port}/receipts/missing-location`, { redirect: "manual" });
            assert.equal(missingLocation.status, 500);
            const invalidBody = await fetch(`http://127.0.0.1:${address.port}/receipts/invalid-body`, { redirect: "manual" });
            assert.equal(invalidBody.status, 500);
        } finally {
            await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
        }
        """
    }

    private func rootGenericBodiesRuntimeTest() -> String {
        """
        import assert from "node:assert/strict";
        import express from "express";
        import { z } from "zod";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";

        // Generic types such as PagedResults require application-provided schema bindings (ADR-0001).
        const page = z.object({ results: z.array(z.object({ streetName: z.string() })), next: z.string().nullable().optional(), count: z.number().nullable().optional() });
        const app = express();
        registerGeneratedRoutes(app, {
            placesAddressesList: async () => ({ results: [{ streetName: "Main" }], next: null, count: 1 }),
            placesAddressesImportPage: async (input) => input.results,
            placesAddressesPatchHome: async (patch) => patch.state === "modified" && patch.value !== null ? patch.value : { streetName: "none" }
        }, {
            placesAddressesList: { output: page },
            placesAddressesImportPage: { input: page }
        });
        const server = app.listen(0);
        await new Promise((resolve) => server.once("listening", resolve));
        try {
            const base = `http://127.0.0.1:${server.address().port}/addresses`;
            const post = (path, method, body) => fetch(`${base}${path}`, { method, headers: { "content-type": "application/json" }, body: JSON.stringify(body) });

            const list = await fetch(base);
            assert.equal(list.status, 200);
            assert.deepEqual(await list.json(), { results: [{ street_name: "Main" }], next: null, count: 1 });

            const imported = await post("/import", "POST", { results: [{ street_name: "Side" }], count: 1 });
            assert.equal(imported.status, 200);
            assert.deepEqual(await imported.json(), [{ street_name: "Side" }]);
            assert.notEqual((await post("/import", "POST", { results: [{}] })).status, 200);

            const patched = await post("/home", "PATCH", { street_name: "Home" });
            assert.equal(patched.status, 200);
            assert.deepEqual(await patched.json(), { street_name: "Home" });
            const cleared = await post("/home", "PATCH", null);
            assert.deepEqual(await cleared.json(), { street_name: "none" });
        } finally {
            await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
        }
        """
    }

    private func publicErrorRuntimeTest() -> String {
        """
        import assert from "node:assert/strict";
        import express from "express";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";
        import { generatedResponse } from "./dist/generated/runtime.js";

        const app = express();
        registerGeneratedRoutes(app, {
            recordsRecordsRead: async () => generatedResponse({ code: "CONFLICT", internal: "must-not-escape" }, { status: 409 })
        });
        const server = app.listen(0);
        await new Promise((resolve) => server.once("listening", resolve));
        try {
            const address = server.address();
            const response = await fetch(`http://127.0.0.1:${address.port}/records`);
            assert.equal(response.status, 409);
            assert.deepEqual(await response.json(), { code: "CONFLICT" });
        } finally {
            await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
        }
        """
    }

    private func securityTypeFixture() -> String {
        """
        import type {
            GeneratedHandlers,
            GeneratedRequestPolicy
        } from "./generated/routes.js";

        type Integration = {
            secured: GeneratedRequestPolicy<{ identity: string; requestId: string }>;
            optional: GeneratedRequestPolicy<{ identity: string | null; requestId: string }>;
            unsecured: GeneratedRequestPolicy<{ requestId: string; parserWasPending: boolean }>;
        };

        const handlers: GeneratedHandlers<{}, Integration> = {
            authPoliciesSecured: async (input, context) => ({ policy: "secured", identity: context.identity, value: input.id }),
            authPoliciesOptional: async (_input, context) => ({ policy: "optional", identity: context.identity ?? undefined, value: context.requestId }),
            authPoliciesPublic: async (input, context) => ({ policy: "public", value: context.parserWasPending ? input.value : "late-parser" })
        };

        const securedHandler: GeneratedHandlers<{}, Integration>["authPoliciesSecured"] = async (_input, context) => {
            // @ts-expect-error secured identity remains a string
            const identity: number = context.identity;
            return { policy: "secured", identity: context.identity, value: identity.toString() };
        };

        const optionalHandler: GeneratedHandlers<{}, Integration>["authPoliciesOptional"] = async (_input, context) => {
            // @ts-expect-error optional identity can be null
            const identity: string = context.identity;
            return { policy: "optional", identity, value: context.requestId };
        };

        const publicHandlerWithoutIntegration: GeneratedHandlers<{}, {}>["authPoliciesPublic"] = async (input, context) => {
            // @ts-expect-error omitted unsecured policy produces undefined context
            const requestId = context.requestId;
            return { policy: "public", value: requestId ?? input.value };
        };

        void handlers;
        void securedHandler;
        void optionalHandler;
        void publicHandlerWithoutIntegration;
        """
    }

    private func securityRuntimeTest() -> String {
        """
        import assert from "node:assert/strict";
        import express from "express";
        import { z } from "zod";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";
        import { GeneratedValidationError, generatedResponse } from "./dist/generated/runtime.js";

        class HandlerFailure extends Error {}
        class BindingFailure extends Error {}
        const order = [];
        let handlerCalls = 0;

        const integration = {
            secured: {
                middleware: [
                    (request, response, next) => {
                        order.push("secured:middleware");
                        if (request.get("Authorization") === "Bearer accepted") {
                            response.locals.identity = "user-1";
                            next();
                            return;
                        }
                        response.status(401).json({ code: "AUTH_REQUIRED" });
                    }
                ],
                context: (_request, response) => {
                    order.push("secured:context");
                    return { identity: response.locals.identity, requestId: "secured-request" };
                }
            },
            optional: {
                middleware: [
                    (request, response, next) => {
                        order.push("optional:middleware");
                        response.locals.identity = request.get("Authorization") === "Bearer accepted" ? "user-1" : null;
                        next();
                    }
                ],
                context: (_request, response) => {
                    order.push("optional:context");
                    return { identity: response.locals.identity, requestId: "optional-request" };
                }
            },
            unsecured: {
                middleware: [(request, _response, next) => { order.push("public:middleware"); next(); }],
                context: (request) => {
                    order.push("public:context");
                    return { requestId: "public-request", parserWasPending: request.body === undefined };
                }
            }
        };

        const handlers = {
            authPoliciesSecured: async (input, context) => {
                handlerCalls += 1;
                order.push("secured:handler");
                if (input.id === "throw") {
                    throw new HandlerFailure("handler failed");
                }
                if (input.id === "invalid-output") {
                    return generatedResponse(42, { headers: { "x-success": "must-not-escape" } });
                }
                return { policy: "secured", identity: context.identity, value: input.id };
            },
            authPoliciesOptional: async (_input, context) => {
                handlerCalls += 1;
                order.push("optional:handler");
                return { policy: "optional", identity: context.identity ?? undefined, value: context.requestId };
            },
            authPoliciesPublic: async (input, context) => {
                handlerCalls += 1;
                order.push("public:handler");
                return { policy: "public", value: context.parserWasPending ? input.value : "late-parser" };
            }
        };
        const bindings = {
            authPoliciesSecured: {
                output: z.object({
                    policy: z.string(),
                    identity: z.string().optional(),
                    value: z.string()
                }).transform((value) => {
                    if (value.value === "binding-output-error") {
                        throw new BindingFailure("output binding failed");
                    }
                    return value;
                })
            },
            authPoliciesPublic: {
                input: z.object({ value: z.string().min(1) }).transform((value) => {
                    if (value.value === "binding-input-error") {
                        throw new BindingFailure("input binding failed");
                    }
                    return value;
                })
            }
        };

        assert.throws(
            () => registerGeneratedRoutes(express(), handlers),
            /Missing secured request policy/
        );

        const app = express();
        registerGeneratedRoutes(app, handlers, bindings, { integration });
        app.use((error, _request, response, _next) => {
            if (error instanceof GeneratedValidationError) {
                response.status(error.phase === "input" ? 400 : 500).json({ code: `GENERATED_${error.phase.toUpperCase()}`, operation: error.operationId });
                return;
            }
            if (error instanceof HandlerFailure) {
                response.status(409).json({ code: "HANDLER_FAILURE" });
                return;
            }
            if (error instanceof BindingFailure) {
                response.status(422).json({ code: "BINDING_FAILURE" });
                return;
            }
            response.status(500).json({ code: "UNEXPECTED" });
        });

        const server = app.listen(0);
        await new Promise((resolve) => server.once("listening", resolve));
        try {
            const address = server.address();
            const base = `http://127.0.0.1:${address.port}`;

            const rejected = await fetch(`${base}/secured/rejected`);
            assert.equal(rejected.status, 401);
            assert.deepEqual(await rejected.json(), { code: "AUTH_REQUIRED" });
            assert.equal(handlerCalls, 0);

            order.length = 0;
            const accepted = await fetch(`${base}/secured/accepted`, { headers: { authorization: "Bearer accepted" } });
            assert.equal(accepted.status, 200);
            assert.deepEqual(await accepted.json(), { policy: "secured", identity: "user-1", value: "accepted" });
            assert.deepEqual(order, ["secured:middleware", "secured:context", "secured:handler"]);

            const anonymous = await fetch(`${base}/optional`);
            assert.equal(anonymous.status, 200);
            assert.deepEqual(await anonymous.json(), { policy: "optional", value: "optional-request" });

            const identified = await fetch(`${base}/optional`, { headers: { authorization: "Bearer accepted" } });
            assert.equal(identified.status, 200);
            assert.deepEqual(await identified.json(), { policy: "optional", identity: "user-1", value: "optional-request" });

            order.length = 0;
            const publicResponse = await fetch(`${base}/public`, {
                method: "POST",
                headers: { "content-type": "application/json" },
                body: '{"value":"parsed"}'
            });
            assert.equal(publicResponse.status, 200);
            assert.deepEqual(await publicResponse.json(), { policy: "public", value: "parsed" });
            assert.deepEqual(order, ["public:middleware", "public:context", "public:handler"]);

            const handlerFailure = await fetch(`${base}/secured/throw`, { headers: { authorization: "Bearer accepted" } });
            assert.equal(handlerFailure.status, 409);
            assert.deepEqual(await handlerFailure.json(), { code: "HANDLER_FAILURE" });

            const malformed = await fetch(`${base}/public`, {
                method: "POST",
                headers: { "content-type": "application/json" },
                body: "{"
            });
            assert.equal(malformed.status, 400);
            assert.deepEqual(await malformed.json(), { code: "GENERATED_INPUT", operation: "Auth.Policies.Public" });

            const invalidBindingInput = await fetch(`${base}/public`, {
                method: "POST",
                headers: { "content-type": "application/json" },
                body: '{"value":""}'
            });
            assert.equal(invalidBindingInput.status, 400);
            assert.deepEqual(await invalidBindingInput.json(), { code: "GENERATED_INPUT", operation: "Auth.Policies.Public" });

            const bindingInputFailure = await fetch(`${base}/public`, {
                method: "POST",
                headers: { "content-type": "application/json" },
                body: '{"value":"binding-input-error"}'
            });
            assert.equal(bindingInputFailure.status, 422);
            assert.deepEqual(await bindingInputFailure.json(), { code: "BINDING_FAILURE" });

            const bindingOutputFailure = await fetch(`${base}/secured/binding-output-error`, { headers: { authorization: "Bearer accepted" } });
            assert.equal(bindingOutputFailure.status, 422);
            assert.deepEqual(await bindingOutputFailure.json(), { code: "BINDING_FAILURE" });

            const invalidOutput = await fetch(`${base}/secured/invalid-output`, { headers: { authorization: "Bearer accepted" } });
            assert.equal(invalidOutput.status, 500);
            assert.equal(invalidOutput.headers.get("x-success"), null);
            assert.deepEqual(await invalidOutput.json(), { code: "GENERATED_OUTPUT", operation: "Auth.Policies.Secured" });
        } finally {
            await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
        }
        """
    }

    private func multipartTypeFixture() -> String {
        """
        import type {
            GeneratedHandlers,
            GeneratedMultipartAdapterFactory,
            GeneratedRequestPolicy
        } from "./generated/routes.js";

        type UploadPart = {
            filename?: string;
            contentType?: string;
            bytes: Uint8Array;
        };
        type Integration = {
            secured: GeneratedRequestPolicy<{ identity: string }>;
        };
        type Multipart = {
            filesUploadsProfile: GeneratedMultipartAdapterFactory<UploadPart>;
        };

        const handlers: GeneratedHandlers<{}, Integration, Multipart> = {
            filesUploadsProfile: async (input, context) => {
                const file = input.body.required.file[0];
                const metadata = input.body.required.metadata[0];
                const additional = input.body.parts.get("caption") ?? [];
                return {
                    filename: `${context.identity}:${file.filename ?? "unknown"}`,
                    size: file.bytes.length,
                    metadata: new TextDecoder().decode(metadata.bytes),
                    additional: additional.map((part) => new TextDecoder().decode(part.bytes)).join(","),
                    repeatCount: additional.length
                };
            },
            filesUploadsRawReceipt: async (input) => input
        };

        const profileHandler: GeneratedHandlers<{}, Integration, Multipart>["filesUploadsProfile"] = async (input) => {
            // @ts-expect-error adapter part bytes remain Uint8Array
            const bytes: string = input.body.required.file[0].bytes;
            return { filename: "invalid", size: bytes.length, metadata: "", additional: "", repeatCount: 0 };
        };

        void handlers;
        void profileHandler;
        """
    }

    private func multipartRuntimeTest() -> String {
        """
        import assert from "node:assert/strict";
        import express from "express";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";
        import { GeneratedValidationError } from "./dist/generated/runtime.js";

        class UploadFailure extends Error {}

        function parseMultipart(request) {
            const contentType = request.get("content-type") ?? "";
            const match = /boundary=(?:"([^"]+)"|([^;]+))/.exec(contentType);
            if (!match || !(request.body instanceof Uint8Array)) {
                throw new UploadFailure("Missing multipart body or boundary");
            }
            const boundary = match[1] ?? match[2];
            const source = Buffer.from(request.body).toString("latin1");
            const result = new Map();
            for (let section of source.split(`--${boundary}`).slice(1)) {
                if (section.startsWith("--")) break;
                if (section.startsWith("\\r\\n")) section = section.slice(2);
                if (section.endsWith("\\r\\n")) section = section.slice(0, -2);
                const separator = section.indexOf("\\r\\n\\r\\n");
                if (separator < 0) continue;
                const headers = section.slice(0, separator);
                const disposition = /content-disposition:\\s*form-data;([^\\r\\n]*)/i.exec(headers);
                const name = /(?:^\\s*|;\\s*)name="([^"]+)"/i.exec(disposition?.[1] ?? "")?.[1];
                const filename = /(?:^\\s*|;\\s*)filename="([^"]*)"/i.exec(disposition?.[1] ?? "")?.[1];
                if (!name) continue;
                const content = section.slice(separator + 4);
                const contentTypeMatch = /content-type:\\s*([^\\r\\n]+)/i.exec(headers);
                const part = {
                    filename: filename || undefined,
                    contentType: contentTypeMatch?.[1],
                    bytes: Uint8Array.from(Buffer.from(content, "latin1"))
                };
                result.set(name, [...(result.get(name) ?? []), part]);
            }
            return result;
        }

        const order = [];
        let factoryCalls = 0;
        let handlerCalls = 0;
        const integration = {
            secured: {
                middleware: [(request, response, next) => {
                    order.push("auth");
                    if (request.get("authorization") !== "Bearer accepted") {
                        response.status(401).json({ code: "AUTH_REQUIRED" });
                        return;
                    }
                    next();
                }],
                context: () => {
                    order.push("context");
                    return { identity: "user-1" };
                }
            }
        };
        const multipart = {
            filesUploadsProfile: (operation) => {
                factoryCalls += 1;
                assert.deepEqual(operation, {
                    id: "Files.Uploads.Profile",
                    requiredParts: ["file", "metadata"],
                    maxParts: {},
                    maxBodySize: 20 * 1024 * 1024
                });
                return {
                    middleware: [
                        express.raw({ type: "multipart/form-data", limit: "1mb" }),
                        (_request, _response, next) => { order.push("upload"); next(); }
                    ],
                    read: (request) => {
                        const parts = parseMultipart(request);
                        const file = parts.get("file")?.[0];
                        if (file?.contentType !== "image/png") {
                            throw new UploadFailure("Only PNG files are accepted");
                        }
                        return parts;
                    }
                };
            }
        };
        const handlers = {
            filesUploadsProfile: async (input, context) => {
                handlerCalls += 1;
                order.push("handler");
                const file = input.body.required.file[0];
                const metadata = input.body.required.metadata[0];
                const captions = input.body.parts.get("caption") ?? [];
                return {
                    filename: `${context.identity}:${file.filename}`,
                    size: input.body.required.file.reduce((total, part) => total + part.bytes.length, 0),
                    metadata: new TextDecoder().decode(metadata.bytes),
                    additional: captions.map((part) => new TextDecoder().decode(part.bytes)).join(","),
                    repeatCount: captions.length
                };
            },
            filesUploadsRawReceipt: async (input) => input
        };

        assert.throws(
            () => registerGeneratedRoutes(express(), handlers, undefined, { integration }),
            /Missing multipart adapter for filesUploadsProfile/
        );

        const app = express();
        registerGeneratedRoutes(app, handlers, undefined, { integration, multipart });
        assert.equal(factoryCalls, 1);
        app.use((error, _request, response, _next) => {
            if (error instanceof GeneratedValidationError) {
                response.status(400).json({ code: "INVALID_MULTIPART", operation: error.operationId });
                return;
            }
            if (error instanceof UploadFailure) {
                response.status(415).json({ code: "UPLOAD_REJECTED" });
                return;
            }
            response.status(500).json({ code: "UNEXPECTED" });
        });

        const server = app.listen(0);
        await new Promise((resolve) => server.once("listening", resolve));
        try {
            const address = server.address();
            const base = `http://127.0.0.1:${address.port}`;

            const rejectedAuth = await fetch(`${base}/profile`, { method: "POST" });
            assert.equal(rejectedAuth.status, 401);
            assert.equal(handlerCalls, 0);

            order.length = 0;
            const form = new FormData();
            form.append("file", new Blob([new Uint8Array([0, 255, 1])], { type: "image/png" }), "avatar.png");
            form.append("file", new Blob([new Uint8Array([2, 3])], { type: "image/png" }), "second.png");
            form.append("metadata", new Blob(["profile-metadata"], { type: "application/json" }));
            form.append("caption", "first");
            form.append("caption", "second");
            const uploaded = await fetch(`${base}/profile?compress=true`, {
                method: "POST",
                headers: { authorization: "Bearer accepted" },
                body: form
            });
            assert.equal(uploaded.status, 200);
            assert.deepEqual(await uploaded.json(), {
                filename: "user-1:avatar.png",
                size: 5,
                metadata: "profile-metadata",
                additional: "first,second",
                repeat_count: 2
            });
            assert.deepEqual(order, ["auth", "context", "upload", "handler"]);

            const missing = new FormData();
            missing.append("file", new Blob([new Uint8Array([1])], { type: "image/png" }), "avatar.png");
            const missingResponse = await fetch(`${base}/profile`, {
                method: "POST",
                headers: { authorization: "Bearer accepted" },
                body: missing
            });
            assert.equal(missingResponse.status, 400);
            assert.deepEqual(await missingResponse.json(), { code: "INVALID_MULTIPART", operation: "Files.Uploads.Profile" });

            const invalid = new FormData();
            invalid.append("file", new Blob(["not-an-image"], { type: "text/plain" }), "avatar.txt");
            invalid.append("metadata", "metadata");
            const invalidResponse = await fetch(`${base}/profile`, {
                method: "POST",
                headers: { authorization: "Bearer accepted" },
                body: invalid
            });
            assert.equal(invalidResponse.status, 415);
            assert.deepEqual(await invalidResponse.json(), { code: "UPLOAD_REJECTED" });

            const boundary = "raw-receipt-boundary";
            const rawText = `--${boundary}\\r\\nContent-Disposition: form-data; name="receipt"\\r\\n\\r\\nfirst\\r\\n--${boundary}\\r\\nContent-Disposition: form-data; name="receipt"\\r\\n\\r\\nsecond\\r\\n--${boundary}--\\r\\n`;
            const rawBytes = new TextEncoder().encode(rawText);
            const rawResponse = await fetch(`${base}/raw-receipts`, {
                method: "POST",
                headers: { "content-type": `multipart/form-data; boundary=${boundary}` },
                body: rawBytes
            });
            assert.equal(rawResponse.status, 200);
            assert.deepEqual(new Uint8Array(await rawResponse.arrayBuffer()), rawBytes);
        } finally {
            await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
        }
        """
    }

    private func numericMatrixTypeFixture() -> String {
        """
        import type { GeneratedHandlers } from "./generated/routes.js";

        export const handlers: GeneratedHandlers = {
            matrixScalarsEchoMatrix: async (input) => ({ ...input, internalNote: "must not escape" }),
            matrixScalarsPutWide: async (input) => input,
            matrixScalarsDeleteArray: async (input) => input,
            matrixScalarsEchoDictionary: async (input) => input
        };

        const wideHandler: GeneratedHandlers["matrixScalarsPutWide"] = async (input) => {
            const exact: bigint = input;
            // @ts-expect-error wide root bodies remain bigint
            const rounded: number = input;
            void exact;
            void rounded;
            return input;
        };

        void wideHandler;
        """
    }

    private func numericMatrixRuntimeTest() -> String {
        """
        import assert from "node:assert/strict";
        import express from "express";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";
        import { GeneratedValidationError } from "./dist/generated/runtime.js";
        import { handlers } from "./dist/matrix-fixture.js";

        const app = express();
        registerGeneratedRoutes(app, handlers);
        app.use((error, _request, response, _next) => {
            response.status(error instanceof GeneratedValidationError && error.phase === "input" ? 400 : 500).end();
        });
        const server = app.listen(0);
        await new Promise((resolve) => server.once("listening", resolve));
        try {
            const address = server.address();
            const base = `http://127.0.0.1:${address.port}`;
            const matrix = '{"platform_signed":9223372036854775807,"platform_unsigned":18446744073709551615,"tiny_signed":-128,"small_signed":-32768,"medium_signed":-2147483648,"tiny_unsigned":255,"small_unsigned":65535,"medium_unsigned":4294967295,"wide_values":[-9223372036854775808,9223372036854775807],"unsigned_values":[0,18446744073709551615],"wide_map":{"minimum":-9223372036854775808,"maximum":9223372036854775807},"internal_note":"private"}';
            const matrixResponse = await fetch(`${base}/matrix`, {
                method: "POST",
                headers: { "content-type": "application/json" },
                body: matrix
            });
            assert.equal(matrixResponse.status, 200);
            assert.equal(await matrixResponse.text(), matrix.replace(',"internal_note":"private"', ""));

            const wideResponse = await fetch(`${base}/root/wide`, {
                method: "PUT",
                headers: { "content-type": "application/json" },
                body: "-9223372036854775808"
            });
            assert.equal(wideResponse.status, 200);
            assert.equal(await wideResponse.text(), "-9223372036854775808");

            const arrayResponse = await fetch(`${base}/root/array`, {
                method: "DELETE",
                headers: { "content-type": "application/json" },
                body: "[0,4294967295]"
            });
            assert.equal(arrayResponse.status, 200);
            assert.equal(await arrayResponse.text(), "[0,4294967295]");

            const dictionaryResponse = await fetch(`${base}/root/dictionary`, {
                method: "POST",
                headers: { "content-type": "application/json" },
                body: '{"minimum":-32768,"maximum":32767}'
            });
            assert.equal(dictionaryResponse.status, 200);
            assert.equal(await dictionaryResponse.text(), '{"minimum":-32768,"maximum":32767}');

            const outOfRange = await fetch(`${base}/root/dictionary`, {
                method: "POST",
                headers: { "content-type": "application/json" },
                body: '{"invalid":32768}'
            });
            assert.equal(outOfRange.status, 400);
        } finally {
            await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
        }
        """
    }

    private func parameterRuntimeTest() -> String {
        """
        import assert from "node:assert/strict";
        import express from "express";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";
        import { GeneratedValidationError } from "./dist/generated/runtime.js";

        const app = express();
        let handlerCalls = 0;
        const handlers = {
            adminUsersInspect: async (input) => {
                handlerCalls += 1;
                return {
                    userId: input.userId.toString(),
                    tags: input.includeTags ?? [],
                    state: input.state,
                    magnitude: input.magnitude.toString(),
                    flags: input.flags,
                    integers: input.integers.map((value) => value.toString()),
                    states: input.states,
                    magnitudes: input.magnitudes.map((value) => value.toString()),
                    trace: input.trace,
                    session: input.sessionId,
                    when: input.when.toISOString(),
                    date: input.date,
                    time: input.time,
                    limit: input.limit,
                    small: input.small,
                    enabled: input.enabled
                };
            },
            adminUsersInspectFile: async (input) => input.fileName,
            adminUsersInspectNumericParameters: async (input) => {
                assert.equal(input.signed, -9223372036854775808n);
                assert.deepEqual(input.signedArray, [-1n, 9223372036854775807n]);
                assert.equal(input.smallSigned, -32768);
                assert.deepEqual(input.smallSignedArray, [-32768, 32767]);
                assert.deepEqual(input.mediumSignedArray, [-2147483648, 2147483647]);
                assert.equal(input.unsigned, 18446744073709551615n);
                assert.deepEqual(input.unsignedArray, [0n, 18446744073709551615n]);
                assert.deepEqual(input.smallUnsignedArray, [0, 65535]);
                assert.equal(input.mediumUnsigned, 4294967295);
                assert.deepEqual(input.mediumUnsignedArray, [0, 4294967295]);
                assert.equal(input.largeUnsigned, 18446744073709551615n);
                assert.deepEqual(input.largeUnsignedArray, [0n, 18446744073709551615n]);
                return "ok";
            }
        };
        registerGeneratedRoutes(app, handlers);
        app.use((error, _request, response, _next) => {
            const status = error instanceof GeneratedValidationError && error.phase === "input" ? 400 : 500;
            response.status(status).json({ error: "Request failed" });
        });
        const server = app.listen(0);
        await new Promise((resolve) => server.once("listening", resolve));
        try {
            const address = server.address();
            const response = await fetch(`http://127.0.0.1:${address.port}/users/9223372036854775807?include_tags=alpha%2Cbeta,gamma&state=ready&magnitude=9223372036854775807&flags=true,false&integers=-9223372036854775808,9223372036854775807&states=ready,ready&magnitudes=1,9223372036854775807&when=2026-09-21T12:34:56Z&date=2026-09-21&time=12:34:56.789&limit=32767&small=65535`, {
                headers: {
                    "x-trace": "trace-value",
                    "x-enabled": "true",
                    "cookie": "session_id=session%20value%2C1"
                }
            });
            assert.equal(response.status, 200);
            assert.deepEqual(await response.json(), {
                user_id: "9223372036854775807",
                tags: ["alpha", "beta", "gamma"],
                state: "ready",
                magnitude: "9223372036854775807",
                flags: [true, false],
                integers: ["-9223372036854775808", "9223372036854775807"],
                states: ["ready", "ready"],
                magnitudes: ["1", "9223372036854775807"],
                trace: "trace-value",
                session: "session value,1",
                when: "2026-09-21T12:34:56.000Z",
                date: "2026-09-21",
                time: "12:34:56.789",
                limit: 32767,
                small: 65535,
                enabled: true
            });

            const escapedPath = await fetch(`http://127.0.0.1:${address.port}/files/alpha%20beta`);
            const escapedPathBody = await escapedPath.text();
            assert.equal(escapedPath.status, 200, escapedPathBody);
            assert.equal(JSON.parse(escapedPathBody), "alpha beta");

            const numericParameters = await fetch(`http://127.0.0.1:${address.port}/numeric-parameters?signed=-9223372036854775808&signed_array=-1,9223372036854775807&small_signed=-32768&small_signed_array=-32768,32767&medium_signed_array=-2147483648,2147483647&unsigned=18446744073709551615&unsigned_array=0,18446744073709551615&small_unsigned_array=0,65535&medium_unsigned=4294967295&medium_unsigned_array=0,4294967295&large_unsigned=18446744073709551615&large_unsigned_array=0,18446744073709551615`);
            assert.equal(numericParameters.status, 200);
            assert.equal(await numericParameters.text(), '"ok"');

            const emptyArray = await fetch(`http://127.0.0.1:${address.port}/users/1?include_tags=&state=ready&magnitude=9223372036854775807&flags=true,false&integers=1&states=ready&magnitudes=1&when=2026-09-21T12:34:56Z&date=2026-09-21&time=12:34:56&limit=1&small=1`, {
                headers: { "x-trace": "trace-value", "x-enabled": "true", "cookie": "session_id=session" }
            });
            assert.equal(emptyArray.status, 200);
            assert.deepEqual((await emptyArray.json()).tags, []);

            const omittedArray = await fetch(`http://127.0.0.1:${address.port}/users/1?state=ready&magnitude=9223372036854775807&flags=true,false&integers=1&states=ready&magnitudes=1&when=2026-09-21T12:34:56Z&date=2026-09-21&time=12:34:56&limit=1&small=1`, {
                headers: { "x-trace": "trace-value", "x-enabled": "true", "cookie": "session_id=session" }
            });
            assert.equal(omittedArray.status, 200);
            assert.deepEqual((await omittedArray.json()).tags, []);

            const invalidWideInteger = await fetch(`http://127.0.0.1:${address.port}/users/9223372036854775808?state=ready&magnitude=9223372036854775807&flags=true,false&integers=1&states=ready&magnitudes=1&when=2026-09-21T12:34:56Z&date=2026-09-21&time=12:34:56&limit=1&small=1`, {
                headers: { "x-trace": "trace-value", "x-enabled": "true", "cookie": "session_id=session" }
            });
            assert.equal(invalidWideInteger.status, 400);

            const missingRequired = await fetch(`http://127.0.0.1:${address.port}/users/1?magnitude=9223372036854775807&flags=true,false&integers=1&states=ready&magnitudes=1&when=2026-09-21T12:34:56Z&date=2026-09-21&time=12:34:56&limit=1&small=1`, {
                headers: { "x-trace": "trace-value", "x-enabled": "true", "cookie": "session_id=session" }
            });
            assert.equal(missingRequired.status, 400);

            const invalidBoolean = await fetch(`http://127.0.0.1:${address.port}/users/1?state=ready&magnitude=9223372036854775807&flags=true,false&integers=1&states=ready&magnitudes=1&when=2026-09-21T12:34:56Z&date=2026-09-21&time=12:34:56&limit=1&small=1`, {
                headers: { "x-trace": "trace-value", "x-enabled": "not-a-boolean", "cookie": "session_id=session" }
            });
            assert.equal(invalidBoolean.status, 400);

            const invalidNarrowInteger = await fetch(`http://127.0.0.1:${address.port}/users/1?state=ready&magnitude=9223372036854775807&flags=true,false&integers=1&states=ready&magnitudes=1&when=2026-09-21T12:34:56Z&date=2026-09-21&time=12:34:56&limit=1&small=65536`, {
                headers: { "x-trace": "trace-value", "x-enabled": "true", "cookie": "session_id=session" }
            });
            assert.equal(invalidNarrowInteger.status, 400);

            const invalidDate = await fetch(`http://127.0.0.1:${address.port}/users/1?state=ready&magnitude=9223372036854775807&flags=true,false&integers=1&states=ready&magnitudes=1&when=2026-09-21T12:34:56Z&date=2026-02-30&time=12:34:56&limit=1&small=1`, {
                headers: { "x-trace": "trace-value", "x-enabled": "true", "cookie": "session_id=session" }
            });
            assert.equal(invalidDate.status, 400);

            const invalidTime = await fetch(`http://127.0.0.1:${address.port}/users/1?state=ready&magnitude=9223372036854775807&flags=true,false&integers=1&states=ready&magnitudes=1&when=2026-09-21T12:34:56Z&date=2026-09-21&time=25:34:56&limit=1&small=1`, {
                headers: { "x-trace": "trace-value", "x-enabled": "true", "cookie": "session_id=session" }
            });
            assert.equal(invalidTime.status, 400);

            const invalidEnum = await fetch(`http://127.0.0.1:${address.port}/users/1?state=unknown&magnitude=9223372036854775807&flags=true,false&integers=1&states=ready&magnitudes=1&when=2026-09-21T12:34:56Z&date=2026-09-21&time=12:34:56&limit=1&small=1`, {
                headers: { "x-trace": "trace-value", "x-enabled": "true", "cookie": "session_id=session" }
            });
            assert.equal(invalidEnum.status, 400);
            assert.equal(handlerCalls, 3);
        } finally {
            await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
        }
        """
    }

    private func runtimeTest() -> String {
        """
        import assert from "node:assert/strict";
        import express from "express";
        import { z } from "zod";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";
        import { GeneratedValidationError } from "./dist/generated/runtime.js";

        const app = express();
        let handlerCalls = 0;
        const transformedInput = z.object({
            displayName: z.string(),
            active: z.boolean()
        }).refine((value) => value.displayName.length > 0, "displayName is required").transform((value) => ({
            name: value.displayName,
            active: value.active
        }));
        const transformedOutput = z.object({
            name: z.string(),
            active: z.boolean()
        }).transform((value) => ({
            displayName: value.name,
            active: value.active
        }));
        const pagedResultsSchema = (item) => z.object({
            results: z.array(item),
            next: z.string().nullable().optional(),
            count: z.union([z.number(), z.bigint()]).transform(Number).refine((value) => Number.isSafeInteger(value) && value >= 0).nullable().optional()
        });
        const externalInput = z.object({
            externalUser: z.object({ id: z.string(), role: z.string() }),
            pagedResults: pagedResultsSchema(z.string())
        }).transform((value) => ({
            id: value.externalUser.id,
            labels: value.pagedResults.results
        }));
        const externalOutput = z.object({
            id: z.string(),
            labels: z.array(z.string())
        }).transform((value) => ({
            externalUser: { id: value.id, role: "reader" },
            pagedResults: { results: value.labels, count: value.labels.length }
        }));
        const bindings = {
            adminUsersTransform: { input: transformedInput, output: transformedOutput },
            adminUsersExternal: { input: externalInput, output: externalOutput }
        };
        const handlers = {
            adminUsersCreate(input) {
                handlerCalls += 1;
                if (input.score === 1.5) {
                    assert.equal(input.profile.address.streetName, "Main Street");
                    assert.equal(input.profile.address.verified, true);
                    assert.equal(input.profile.previousAddresses[0].streetName, "Old Street");
                    assert.equal(input.profile.previousAddresses[1].verified, true);
                    assert.deepEqual(input.profile.labels, { primary: "home", secondary: null, extra: "removed" });
                    assert.equal(input.profile.nickname, null);
                    assert.equal(input.state, "in-progress");
                    assert.equal(input.magnitude, 9223372036854775807n);
                    assert.equal(input.createdAt.toISOString(), "2026-09-21T12:34:56.789Z");
                    assert.equal(input.website.toString(), "https://example.com/path");
                    assert.deepEqual(Array.from(input.payload), [1, 2, 3]);
                    assert.equal(input.identifier, "550e8400-e29b-41d4-a716-446655440000");
                    assert.equal(input.businessDate, "2026-09-21");
                    assert.equal(input.businessTime, "12:34:56.789");
                    assert.equal(input.id, 9223372036854775807n);
                    assert.equal(input.count, 18446744073709551615n);
                    assert.equal(input.attempts, 12);
                }
                if (input.score === 1.6) {
                    assert.equal(input.createdAt.toISOString(), "2026-09-21T12:34:56.789Z");
                    assert.equal(input.website.toString(), "https://example.com/path");
                    assert.deepEqual(Array.from(input.payload), [1, 2, 3]);
                    assert.equal(input.id, -9223372036854775808n);
                    assert.equal(input.count, 0n);
                    assert.equal(input.attempts, -2147483648);
                }
                if (input.score === 1.8) {
                    assert.equal(input.magnitude, 1n);
                }
                if (input.score === 1.7) {
                    assert.equal(input.profile.nickname, undefined);
                }
                if (input.score === 2) {
                    return { ...input, score: "invalid" };
                }
                if (input.score === 3) {
                    return { ...input, id: 9223372036854775808n };
                }
                if (input.score === 4) {
                    return { ...input, createdAt: new Date("invalid") };
                }
                if (input.score === 5) {
                    return { ...input, website: {} };
                }
                if (input.score === 6) {
                    return { ...input, identifier: "not-a-UUID" };
                }
                if (input.score === 7) {
                    return { ...input, payload: [] };
                }
                if (input.score === 8) {
                    return { ...input, state: "unknown" };
                }
                return { ...input, privateValue: "removed" };
            },
            adminUsersCreateEvent(input) {
                if (input.objectType === "message") {
                    if (input.payload.messageText === "bad") {
                        return { ...input, payload: { messageText: 42 } };
                    }
                    assert.equal(input.payload.messageText, "hello");
                    assert.equal(input.visible, true);
                    assert.deepEqual(input.metadata, { source: "test", extra: "kept" });
                }
                if (input.objectType === "image") {
                    assert.equal(input.payload.imageUrl, "https://example.com/image.png");
                    assert.equal(input.visible, undefined);
                }
                return input;
            },
            adminUsersCreateEmbedded(input) {
                assert.equal(input.objectType, "message");
                assert.equal(input.payload.messageText, "embedded");
                assert.equal(input.visible, true);
                return input;
            },
            adminUsersUpdate(input) {
                if (input.profile !== undefined) {
                    assert.equal(input.profile.state, "modified");
                    assert.equal(input.profile.value?.address.streetName, "Main Street");
                }
                if (input.displayName !== undefined) {
                    assert.equal(input.displayName.state, "modified");
                    assert.equal(input.displayName.value, null);
                }
                if (input.nickname === "return-unmodified") {
                    return { ...input, displayName: { state: "unmodified" } };
                }
                return input;
            },
            adminUsersTransform(input) {
                assert.equal(input.name, "Ada");
                assert.equal(input.active, true);
                return input;
            },
            adminUsersExternal(input) {
                if (input.id === "invalid-output") {
                    return { id: input.id, labels: [42] };
                }
                assert.equal(input.id, "external-1");
                assert.deepEqual(input.labels, ["first", "second"]);
                return input;
            }
        };
        assert.throws(
            () => registerGeneratedRoutes(express(), handlers),
            /Missing schema binding for adminUsersExternal input/
        );
        registerGeneratedRoutes(app, handlers, bindings);
        app.use((error, _request, response, _next) => {
            const status = error instanceof GeneratedValidationError && error.phase === "input" ? 400 : 500;
            response.status(status).json({ error: "Request failed" });
        });
        const server = await new Promise((resolve) => {
            const value = app.listen(0, () => resolve(value));
        });
        const port = server.address().port;
        const url = "http://127.0.0.1:" + port + "/users";
        const eventUrl = "http://127.0.0.1:" + port + "/events";
        const embeddedUrl = "http://127.0.0.1:" + port + "/embedded-events";
        const patchUrl = "http://127.0.0.1:" + port + "/users/patch";
        const transformedUrl = "http://127.0.0.1:" + port + "/transformed-users";
        const externalUrl = "http://127.0.0.1:" + port + "/external";
        const body = (score, id, count, attempts, magnitude = "9223372036854775807") =>
            `{"display_name":"Ada","active":true,"score":${score},"profile":{"address":{"street_name":"Main Street","verified":true,"extra":"removed"},"previous_addresses":[{"street_name":"Old Street","verified":false},{"street_name":"New Street","verified":true}],"labels":{"primary":"home","secondary":null,"extra":"removed"},"nickname":null,"extra":"removed"},"state":"in-progress","magnitude":${magnitude},"created_at":"2026-09-21T12:34:56.789Z","website":"https://example.com/path","payload":"AQID","identifier":"550e8400-e29b-41d4-a716-446655440000","business_date":"2026-09-21","business_time":"12:34:56.789","id":${id},"count":${count},"attempts":${attempts}}`;

        const valid = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.5", "9223372036854775807", "18446744073709551615", "12").replace("}", ',"undeclared":"removed"}')
        });
        assert.equal(valid.status, 200);
        assert.equal(await valid.text(), '{"display_name":"Ada","active":true,"score":1.5,"profile":{"address":{"street_name":"Main Street","verified":true},"previous_addresses":[{"street_name":"Old Street","verified":false},{"street_name":"New Street","verified":true}],"labels":{"primary":"home","secondary":null,"extra":"removed"},"nickname":null},"state":"in-progress","magnitude":9223372036854775807,"created_at":"2026-09-21T12:34:56.789Z","website":"https://example.com/path","payload":"AQID","identifier":"550e8400-e29b-41d4-a716-446655440000","business_date":"2026-09-21","business_time":"12:34:56.789","id":9223372036854775807,"count":18446744073709551615,"attempts":12}');

        const messageEvent = await fetch(eventUrl, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: '{"kind":"message","payload":{"message_text":"hello","extra":"removed"},"visible":true,"metadata":{"source":"test","extra":"kept"},"undeclared":"removed"}'
        });
        assert.equal(messageEvent.status, 200);
        assert.equal(await messageEvent.text(), '{"kind":"message","payload":{"message_text":"hello"},"visible":true,"metadata":{"source":"test","extra":"kept"}}');

        const alternateImageEvent = await fetch(eventUrl, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: '{"kind":"image","data":{"image_url":"https://example.com/image.png","extra":"removed"}}'
        });
        assert.equal(alternateImageEvent.status, 200);
        assert.equal(await alternateImageEvent.text(), '{"kind":"image","payload":{"image_url":"https://example.com/image.png"}}');

        const invalidDynamicDiscriminator = await fetch(eventUrl, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: '{"kind":"unknown","payload":{}}'
        });
        assert.equal(invalidDynamicDiscriminator.status, 400);

        const malformedDynamicPayload = await fetch(eventUrl, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: '{"kind":"message","payload":{}}'
        });
        assert.equal(malformedDynamicPayload.status, 400);

        const invalidDynamicOutput = await fetch(eventUrl, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: '{"kind":"message","payload":{"message_text":"bad"},"visible":true}'
        });
        assert.equal(invalidDynamicOutput.status, 500);

        const embeddedEvent = await fetch(embeddedUrl, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: '{"kind":"message","message_text":"embedded","visible":true,"extra":"removed"}'
        });
        assert.equal(embeddedEvent.status, 200);
        assert.equal(await embeddedEvent.text(), '{"kind":"message","visible":true,"message_text":"embedded"}');

        const assignedPatch = await fetch(patchUrl, {
            method: "PATCH",
            headers: { "content-type": "application/json" },
            body: '{"profile_data":{"address":{"street_name":"Main Street","verified":true},"previous_addresses":[],"labels":null,"nickname":null},"labels":{"source":"test","removed":null}}'
        });
        assert.equal(assignedPatch.status, 200);
        assert.equal(await assignedPatch.text(), '{"profile_data":{"address":{"street_name":"Main Street","verified":true},"previous_addresses":[],"labels":null,"nickname":null},"labels":{"source":"test","removed":null}}');

        const deletedPatch = await fetch(patchUrl, {
            method: "PATCH",
            headers: { "content-type": "application/json" },
            body: '{"display_name":null,"nickname":null,"labels":null}'
        });
        assert.equal(deletedPatch.status, 200);
        assert.equal(await deletedPatch.text(), '{"display_name":null,"nickname":null,"labels":null}');

        const unmodifiedPatch = await fetch(patchUrl, {
            method: "PATCH",
            headers: { "content-type": "application/json" },
            body: '{"nickname":"return-unmodified"}'
        });
        assert.equal(unmodifiedPatch.status, 200);
        assert.equal(await unmodifiedPatch.text(), '{"nickname":"return-unmodified"}');

        const transformed = await fetch(transformedUrl, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: '{"display_name":"Ada","active":true,"private":"removed"}'
        });
        assert.equal(transformed.status, 200);
        assert.equal(await transformed.text(), '{"display_name":"Ada","active":true}');

        const invalidTransformed = await fetch(transformedUrl, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: '{"display_name":"","active":true}'
        });
        assert.equal(invalidTransformed.status, 400);

        const external = await fetch(externalUrl, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: '{"external_user":{"id":"external-1","role":"admin","private":"removed"},"paged_results":{"results":["first","second"],"count":2,"private":"removed"},"private":"removed"}'
        });
        assert.equal(external.status, 200);
        assert.equal(await external.text(), '{"external_user":{"id":"external-1","role":"reader"},"paged_results":{"results":["first","second"],"count":2}}');

        const invalidExternalOutput = await fetch(externalUrl, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: '{"external_user":{"id":"invalid-output","role":"admin"},"paged_results":{"results":["first"],"count":1}}'
        });
        assert.equal(invalidExternalOutput.status, 500);

        const malformedPatch = await fetch(patchUrl, {
            method: "PATCH",
            headers: { "content-type": "application/json" },
            body: '{"display_name":{"state":"modified","value":42}}'
        });
        assert.equal(malformedPatch.status, 400);

        const applicationStateOnWire = await fetch(patchUrl, {
            method: "PATCH",
            headers: { "content-type": "application/json" },
            body: '{"display_name":{"state":"modified","value":"Ada"}}'
        });
        assert.equal(applicationStateOnWire.status, 400);

        const omittedOptional = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.7", "1", "1", "12").replace(',"nickname":null', "")
        });
        assert.equal(omittedOptional.status, 200);
        assert.equal(await omittedOptional.text(), '{"display_name":"Ada","active":true,"score":1.7,"profile":{"address":{"street_name":"Main Street","verified":true},"previous_addresses":[{"street_name":"Old Street","verified":false},{"street_name":"New Street","verified":true}],"labels":{"primary":"home","secondary":null,"extra":"removed"}},"state":"in-progress","magnitude":9223372036854775807,"created_at":"2026-09-21T12:34:56.789Z","website":"https://example.com/path","payload":"AQID","identifier":"550e8400-e29b-41d4-a716-446655440000","business_date":"2026-09-21","business_time":"12:34:56.789","id":1,"count":1,"attempts":12}');

        const safeIntegerEnum = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.8", "1", "1", "12", 1)
        });
        assert.equal(safeIntegerEnum.status, 200);
        assert.equal(await safeIntegerEnum.text(), '{"display_name":"Ada","active":true,"score":1.8,"profile":{"address":{"street_name":"Main Street","verified":true},"previous_addresses":[{"street_name":"Old Street","verified":false},{"street_name":"New Street","verified":true}],"labels":{"primary":"home","secondary":null,"extra":"removed"},"nickname":null},"state":"in-progress","magnitude":1,"created_at":"2026-09-21T12:34:56.789Z","website":"https://example.com/path","payload":"AQID","identifier":"550e8400-e29b-41d4-a716-446655440000","business_date":"2026-09-21","business_time":"12:34:56.789","id":1,"count":1,"attempts":12}');

        const signedBoundary = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.6", "-9223372036854775808", "0", "-2147483648")
        });
        assert.equal(signedBoundary.status, 200);
        assert.equal(await signedBoundary.text(), '{"display_name":"Ada","active":true,"score":1.6,"profile":{"address":{"street_name":"Main Street","verified":true},"previous_addresses":[{"street_name":"Old Street","verified":false},{"street_name":"New Street","verified":true}],"labels":{"primary":"home","secondary":null,"extra":"removed"},"nickname":null},"state":"in-progress","magnitude":9223372036854775807,"created_at":"2026-09-21T12:34:56.789Z","website":"https://example.com/path","payload":"AQID","identifier":"550e8400-e29b-41d4-a716-446655440000","business_date":"2026-09-21","business_time":"12:34:56.789","id":-9223372036854775808,"count":0,"attempts":-2147483648}');

        const invalidOutput = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("2", "1", "1", "12")
        });
        assert.equal(invalidOutput.status, 500);

        const invalidWideOutput = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("3", "1", "1", "12")
        });
        assert.equal(invalidWideOutput.status, 500);

        const invalidDateOutput = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("4", "1", "1", "12")
        });
        assert.equal(invalidDateOutput.status, 500);

        const invalidUrlOutput = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("5", "1", "1", "12")
        });
        assert.equal(invalidUrlOutput.status, 500);

        const invalidUUIDOutput = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("6", "1", "1", "12")
        });
        assert.equal(invalidUUIDOutput.status, 500);

        const invalidBinaryOutput = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("7", "1", "1", "12")
        });
        assert.equal(invalidBinaryOutput.status, 500);

        const invalidEnumOutput = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("8", "1", "1", "12")
        });
        assert.equal(invalidEnumOutput.status, 500);

        const invalid = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.5", "9223372036854775807", "18446744073709551615", "12").replace(',"attempts":12}', "}")
        });
        assert.equal(invalid.status, 400);
        assert.equal(handlerCalls, 11);

        const invalidDate = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.5", "1", "1", "12").replace("2026-09-21T12:34:56.789Z", "not-a-date")
        });
        assert.equal(invalidDate.status, 400);

        const invalidCalendarDate = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.5", "1", "1", "12").replace("2026-09-21", "2026-02-31")
        });
        assert.equal(invalidCalendarDate.status, 400);

        const invalidUrl = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.5", "1", "1", "12").replace("https://example.com/path", "not a url")
        });
        assert.equal(invalidUrl.status, 400);

        const invalidUUID = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.5", "1", "1", "12").replace("550e8400-e29b-41d4-a716-446655440000", "not-a-uuid")
        });
        assert.equal(invalidUUID.status, 400);

        const invalidBase64 = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.5", "1", "1", "12").replace("AQID", "not-base64")
        });
        assert.equal(invalidBase64.status, 400);

        const invalidEnumInput = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.5", "1", "1", "12").replace("in-progress", "unknown")
        });
        assert.equal(invalidEnumInput.status, 400);

        const missingRequiredEnum = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.5", "1", "1", "12").replace(',"state":"in-progress"', "")
        });
        assert.equal(missingRequiredEnum.status, 400);

        const wrongEnumType = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.5", "1", "1", "12").replace('"magnitude":9223372036854775807', '"magnitude":"9223372036854775807"')
        });
        assert.equal(wrongEnumType.status, 400);

        const negativeUnsigned = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.5", "1", "-1", "12")
        });
        assert.equal(negativeUnsigned.status, 400);

        const tooLargeSigned = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.5", "9223372036854775808", "1", "12")
        });
        assert.equal(tooLargeSigned.status, 400);

        const narrowOutOfRange = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.5", "1", "1", "2147483648")
        });
        assert.equal(narrowOutOfRange.status, 400);

        const fractionalWide = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: body("1.5", "1.5", "1", "12")
        });
        assert.equal(fractionalWide.status, 400);

        const malformed = await fetch(url, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: "{"
        });
        assert.equal(malformed.status, 400);
        assert.equal(handlerCalls, 11);

        await new Promise((resolve) => server.close(resolve));
        """
    }

    private func typeFixture() -> String {
        """
        import { z } from "zod";
        import type { GeneratedHandlers, GeneratedOperationBinding, GeneratedSchemaBindings } from "./generated/routes.js";

        type PagedResults<T> = { results: T[]; next?: string | null; count?: number | null };

        const pagedResultsSchema = <T extends z.ZodTypeAny>(item: T): z.ZodType<PagedResults<z.output<T>>> => z.object({
            results: z.array(item),
            next: z.string().nullable().optional(),
            count: z.number().nullable().optional()
        });

        type ExternalHandlerInput = { id: string; labels: string[] };
        type ExternalHandlerOutput = { id: string; labels: string[] };
        type ExternalWireOutput = { externalUser: { id: string }; pagedResults: PagedResults<string> };

        type BindingContract = GeneratedSchemaBindings & {
            adminUsersExternal: GeneratedOperationBinding<ExternalHandlerInput, ExternalHandlerOutput, ExternalWireOutput>;
        };

        const customBindings = {
            adminUsersTransform: {
                input: z.object({ displayName: z.string(), active: z.boolean() }).transform((value) => ({ name: value.displayName, active: value.active })),
                output: z.object({ name: z.string(), active: z.boolean() }).transform((value) => ({ displayName: value.name, active: value.active }))
            },
            adminUsersExternal: {
                input: z.object({ externalUser: z.object({ id: z.string() }), pagedResults: pagedResultsSchema(z.string()) }).transform((value) => ({ id: value.externalUser.id, labels: value.pagedResults.results })),
                output: z.object({ id: z.string(), labels: z.array(z.string()) }).transform((value) => ({ externalUser: { id: value.id }, pagedResults: { results: value.labels, count: value.labels.length } }))
            }
        };
        const typedBindings: BindingContract = customBindings;

        const incompatibleExternalBinding: BindingContract = {
            adminUsersExternal: {
                // @ts-expect-error external binding contracts reject incompatible transformed values
                input: z.object({ externalUser: z.object({ id: z.number() }), pagedResults: pagedResultsSchema(z.string()) }).transform((value) => ({ id: value.externalUser.id, labels: value.pagedResults.results }))
            }
        };

        const incompatibleGenericBinding: BindingContract = {
            adminUsersExternal: {
                // @ts-expect-error nested generic arguments remain part of the application binding contract
                input: z.object({ externalUser: z.object({ id: z.string() }), pagedResults: pagedResultsSchema(z.number()) }).transform((value) => ({ id: value.externalUser.id, labels: value.pagedResults.results }))
            }
        };

        const incompatibleOutputBinding: BindingContract = {
            adminUsersExternal: {
                // @ts-expect-error output bindings reject incompatible generated wire values
                output: z.object({ id: z.string(), labels: z.array(z.string()) }).transform((value) => ({ externalUser: { id: value.id }, pagedResults: { results: [42], count: 1 } }))
            }
        };

        const validHandlers: GeneratedHandlers<typeof customBindings> = {
            adminUsersCreate: async (input) => input,
            adminUsersCreateEvent: async (input) => input,
            adminUsersCreateEmbedded: async (input) => input,
            adminUsersUpdate: async (input) => input,
            adminUsersTransform: async (input) => ({ name: input.name, active: input.active }),
            adminUsersExternal: async (input) => ({ id: input.id, labels: input.labels }),
        };

        const incompatibleHandlers: Pick<GeneratedHandlers, "adminUsersCreate"> = {
            // @ts-expect-error generated handlers reject incompatible output types
            adminUsersCreate: async () => {
                return { displayName: "Ada", active: true, score: "not-a-number" };
            }
        };

        const incompatibleDynamicHandlers: Pick<GeneratedHandlers, "adminUsersCreateEvent"> = {
            // @ts-expect-error generated handlers reject incompatible dynamic payload types
            adminUsersCreateEvent: async () => {
                return { objectType: "message", payload: { messageText: 42 } };
            }
        };

        // @ts-expect-error application handlers must return the binding input type
        const incompatibleTransformHandler: GeneratedHandlers<typeof customBindings>["adminUsersTransform"] = async () => {
            return { name: 42, active: true };
        };

        void validHandlers;
        void incompatibleHandlers;
        void incompatibleDynamicHandlers;
        void incompatibleTransformHandler;
        void typedBindings;
        void incompatibleExternalBinding;
        void incompatibleGenericBinding;
        void incompatibleOutputBinding;
        """
    }
}

extension TypeScriptBackendGeneratedPackageTests {
    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated error boundary and operation middleware`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let payload = ApiTypeSchema.object(typeName: "Payload", properties: [.string("value")])
        let failure = ApiTypeSchema.object(typeName: "Failure", properties: [.string("code")])
        let errors = [400, 401, 409, 413].map { ApiPublicError(status: $0, response: .json(failure.asRef)) }
            + [ApiPublicError(status: 408, response: .none)]
        let operations = ["run", "absent"].map { name in
            ApiOperation.post(name: name, path: .relative("/\(name)"), security: .secured, request: payload.asRef, response: payload.asRef, publicErrors: errors)
        }
        let package = ApiPackage(name: "Boundary", targetDirUrl: root, modules: [
            ApiModule(name: "Test", definitions: [ApiService(name: "Boundary", operations: operations, references: [payload, failure])])
        ])
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles() {
            try file.write(to: root)
        }
        try """
        import type { GeneratedMappedError, GeneratedRouteOptions } from './generated/routes.js';
        const mapped: GeneratedMappedError = {status: 409, value: {code: 'failure'}};
        const options: GeneratedRouteOptions = {
            mapError: () => mapped,
            operationMiddleware: {
                testBoundaryRun: [],
                // @ts-expect-error operation names are generated, not arbitrary strings
                missingOperation: [],
            },
        };
        void options;
        """.write(to: root.appendingPathComponent("src/fixture.ts"), atomically: true, encoding: .utf8)
        try """
        import assert from 'node:assert/strict';
        import express from 'express';
        import {registerGeneratedRoutes} from './dist/generated/routes.js';
        import {GeneratedValidationError, generatedResponse} from './dist/generated/runtime.js';
        const app = express();
        let order = [];
        let mappedCount = 0;
        const fail = (status, code = 'FAIL') => ({status, value: {code, secret: 'must-not-escape'}, headers: {'x-error': 'yes'}});
        registerGeneratedRoutes(app, {
            testBoundaryRun: async (input, context) => {
                order.push('handler');
                switch (context.mode) {
                    case 'handler': throw fail(409);
                    case 'bodyless': throw fail(408);
                    case 'undeclared': throw fail(418);
                    case 'unmapped': throw new Error('private');
                    case 'bad-mapped': throw {status: 409, value: {wrong: 'private'}, headers: {'x-private': 'private'}};
                    case 'mapper-throws': throw {mapperThrows: true};
                    case 'bad-output': return {wrong: 'private'};
                    case 'returned': return generatedResponse(fail(409).value, {status: 409});
                    default: return input.body;
                }
            },
        }, {}, {
            integration: {secured: {
                middleware: [(req, res, next) => {
                    order.push('policy');
                    if (req.query.mode === 'auth') return next(fail(401));
                    if (req.query.mode === 'short') return res.status(204).end();
                    next();
                }],
                context(req) {
                    order.push('context');
                    if (req.query.mode === 'context') throw fail(409);
                    return {mode: req.query.mode};
                },
            }},
            operationMiddleware: {
                testBoundaryRun: [(req, res, next) => {
                    order.push('operation');
                    if (req.query.mode === 'middleware') return next(fail(409));
                    next();
                }],
                testBoundaryAbsent: [() => { throw new Error('must never register'); }],
            },
            jsonBodyParser(req, res, next) {
                order.push('parser');
                express.raw({type: 'application/json', limit: 128})(req, res, next);
            },
            mapError(error) {
                mappedCount++;
                if (error.mapperThrows) throw fail(418);
                if (error instanceof GeneratedValidationError) return fail(400, 'INPUT');
                if (error.type === 'entity.too.large') return fail(413, 'SIZE');
                return error.status ? error : undefined;
            },
        });
        app.use((error, req, res, next) => {
            // Deliberately mirrors hosts that otherwise trust an HttpError status.
            res.status(error.status ?? 500).json({code: 'SANITIZED'});
        });
        const server = app.listen(0);
        await new Promise(resolve => server.once('listening', resolve));
        try {
            const base = `http://127.0.0.1:${server.address().port}`;
            const call = (mode, body = '{"value":"ok"}', path = '/run') => fetch(`${base}${path}?mode=${mode}`, {
                method: 'POST', headers: {'content-type': 'application/json', Authorization: 'token'}, body,
            });
            const success = await call('ok');
            assert.equal(success.status, 200);
            assert.deepEqual(await success.json(), {value: 'ok'});
            assert.deepEqual(order, ['policy', 'operation', 'context', 'parser', 'handler']);
            for (const [mode, status, expectedOrder] of [
                ['auth', 401, ['policy']],
                ['middleware', 409, ['policy', 'operation']],
                ['context', 409, ['policy', 'operation', 'context']],
                ['handler', 409, ['policy', 'operation', 'context', 'parser', 'handler']],
            ]) {
                order = [];
                const response = await call(mode);
                assert.equal(response.status, status, mode);
                assert.deepEqual(await response.json(), {code: 'FAIL'});
                assert.equal(response.headers.get('x-error'), 'yes');
                assert.deepEqual(order, expectedOrder);
            }
            assert.equal((await call('short')).status, 204);
            const bodyless = await call('bodyless');
            assert.equal(bodyless.status, 408);
            assert.equal(await bodyless.text(), '');
            assert.equal(bodyless.headers.get('content-type'), null);
            assert.deepEqual(await (await call('returned')).json(), {code: 'FAIL'});
            for (const mode of ['undeclared', 'unmapped', 'bad-mapped', 'mapper-throws', 'bad-output']) {
                const before = mappedCount;
                const response = await call(mode);
                assert.equal(response.status, 500, mode);
                assert.deepEqual(await response.json(), {code: 'SANITIZED'});
                assert.equal(response.headers.get('x-private'), null);
                if (mode === 'bad-output') assert.equal(mappedCount, before);
            }
            assert.equal((await call('ok', '{')).status, 400);
            assert.equal((await call('ok', JSON.stringify({value: 'x'.repeat(200)}))).status, 413);
            order = [];
            assert.equal((await call('ok', '{}', '/absent')).status, 404);
            assert.deepEqual(order, []);
        } finally {
            await new Promise((resolve, reject) => server.close(error => error ? reject(error) : resolve()));
        }
        """.write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)
        try run(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try run(["run", "build"], in: root)
        try run(["exec", "--", "node", "test.mjs"], in: root)
    }
}

extension TypeScriptBackendGeneratedPackageTests {
    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package serves event streams over HTTP`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let notice = ApiTypeSchema.object(typeName: "Notice", properties: [
            .int64("sequence"),
            .date("sent_at", propertyName: "sentAt"),
            .string("text")
        ])
        let failure = ApiTypeSchema.object(typeName: "Failure", properties: [.string("code")])
        let watch = ApiOperation.get(
            name: "watch",
            path: .relative("/watch"),
            security: .unsecured,
            parameters: [.query("mode", .string())],
            events: .eventStream(resumable: true) {
                ApiStreamEvent("notice_sent", notice.asRef, propertyName: "noticeSent")
                ApiStreamEvent("heartbeat")
            },
            publicErrors: [.init(status: 409, response: .json(failure.asRef))],
        )
        let generate = ApiOperation.post(
            name: "generate",
            path: .relative("/generate"),
            security: .secured,
            request: notice.asRef,
            events: .eventStream {
                ApiStreamEvent("echo", notice.asRef)
            },
        )
        let bound = ApiOperation.get(
            name: "bound",
            path: .relative("/bound"),
            security: .unsecured,
            parameters: [.query("mode", .string())],
            events: .eventStream {
                ApiStreamEvent("note", ApiTypeSchema.reference(typeName: "ExternalNote", strict: false))
                ApiStreamEvent("notice_sent", notice.asRef, propertyName: "noticeSent")
            },
        )
        let package = ApiPackage(name: "Streams", targetDirUrl: root, modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [watch, generate, bound], references: [notice, failure])])
        ])
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles() {
            try file.write(to: root)
        }
        try eventStreamTypeFixture().write(to: root.appendingPathComponent("src/stream-fixture.ts"), atomically: true, encoding: .utf8)
        try eventStreamRuntimeTest().write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)
        try run(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try run(["run", "build"], in: root)
        try run(["exec", "--", "node", "test.mjs"], in: root)
    }

    private func eventStreamTypeFixture() -> String {
        """
        import { z } from "zod";
        import type { GeneratedHandlers, GeneratedSchemaBindings } from "./generated/routes.js";
        import { generatedResponse } from "./generated/runtime.js";

        const handlers: GeneratedHandlers = {
            liveFeedWatch: async (input, _context, signal) => {
                const lastEventId: string | undefined = input.lastEventId;
                return (async function* () {
                    if (signal.aborted) return;
                    yield { event: { type: "heartbeat" as const }, id: lastEventId };
                    yield { event: { type: "noticeSent" as const, data: { sequence: 1n, sentAt: new Date(), text: "hi" } } };
                })();
            },
            liveFeedGenerate: async (input) => generatedResponse((async function* () {
                yield { type: "echo" as const, data: input.body };
            })())
        };

        // @ts-expect-error resumable streams yield stream messages, not bare events
        const missingId: GeneratedHandlers["liveFeedWatch"] = async () => (async function* () {
            yield { type: "heartbeat" as const };
        })();

        // @ts-expect-error events are a closed union keyed by mapped name
        const undeclared: GeneratedHandlers["liveFeedGenerate"] = async () => (async function* () {
            yield { type: "notice_sent" as const };
        })();

        const bindings = {
            liveFeedBound: {
                events: {
                    note: z.object({ body: z.string() }).transform((value) => ({ note_body: value.body })),
                    noticeSent: z.object({ seq: z.bigint() }).transform((value) => ({ sequence: value.seq, sentAt: new Date(), text: "bound" }))
                }
            }
        };

        const boundHandlers: GeneratedHandlers<typeof bindings> = {
            liveFeedBound: async () => (async function* () {
                yield { type: "note" as const, data: { body: "hi" } };
                yield { type: "noticeSent" as const, data: { seq: 1n } };
            })()
        };

        // @ts-expect-error a bound event's data is the binding's input, not the generated DTO
        const unbound: GeneratedHandlers<typeof bindings>["liveFeedBound"] = async () => (async function* () {
            yield { type: "noticeSent" as const, data: { sequence: 1n, sentAt: new Date(), text: "hi" } };
        })();

        const wrongOutput = {
            liveFeedBound: {
                events: {
                    // @ts-expect-error an event binding must produce the generated event data
                    noticeSent: z.object({ seq: z.bigint() })
                }
            }
        } satisfies GeneratedSchemaBindings;

        void handlers;
        void missingId;
        void undeclared;
        void boundHandlers;
        void unbound;
        void wrongOutput;
        """
    }

    private func eventStreamRuntimeTest() -> String {
        #"""
        import assert from "node:assert/strict";
        import express from "express";
        import { setTimeout as sleep } from "node:timers/promises";
        import http from "node:http";
        import { z } from "zod";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";
        import { GeneratedValidationError, generatedResponse } from "./dist/generated/runtime.js";

        class Conflict extends Error {}
        const probe = { aborted: false, finalized: false, lastEventId: undefined };
        const notice = (sequence, text = "hello") => ({ sequence, sentAt: new Date("2026-12-19T10:00:00Z"), text });

        async function* watched(input, signal) {
            probe.lastEventId = input.lastEventId;
            try {
                switch (input.mode) {
                    case "framing":
                        yield { event: { type: "noticeSent", data: notice(9223372036854775807n, "line\nbreak") }, id: "8" };
                        yield { event: { type: "heartbeat" }, id: "9" };
                        yield { event: { type: "heartbeat" } };
                        return;
                    case "keep-alive":
                        await sleep(120);
                        yield { event: { type: "heartbeat" } };
                        return;
                    case "invalid":
                        yield { event: { type: "heartbeat" }, id: "1" };
                        yield { event: { type: "noticeSent", data: { sequence: "not-a-bigint" } }, id: "2" };
                        yield { event: { type: "heartbeat" }, id: "3" };
                        return;
                    case "undeclared":
                        yield { event: { type: "heartbeat" }, id: "1" };
                        yield { event: { type: "notice_sent", data: notice(1n) }, id: "2" };
                        return;
                    case "invalid-id":
                        yield { event: { type: "heartbeat" }, id: "bad\nid" };
                        return;
                    case "throws":
                        yield { event: { type: "heartbeat" }, id: "1" };
                        throw new Error("boom");
                    case "disconnect":
                        yield { event: { type: "heartbeat" }, id: "1" };
                        await new Promise((resolve) => signal.addEventListener("abort", resolve, { once: true }));
                        probe.aborted = signal.aborted;
                        yield { event: { type: "heartbeat" }, id: "2" };
                        return;
                }
            } finally {
                probe.finalized = true;
            }
        }

        const bindings = {
            liveFeedBound: {
                events: {
                    note: z.object({ body: z.string() }).transform((value) => ({ note_body: value.body.toUpperCase() })),
                    noticeSent: z.object({ seq: z.bigint() }).transform((value) => notice(value.seq, "bound"))
                }
            }
        };
        assert.throws(
            () => registerGeneratedRoutes(express(), { liveFeedBound: async () => (async function* () {})() }, { liveFeedBound: { events: {} } }),
            /Missing schema binding for liveFeedBound event note/
        );

        const app = express();
        registerGeneratedRoutes(app, {
            liveFeedWatch: async (input, _context, signal) => {
                if (input.mode === "conflict") throw new Conflict();
                if (input.mode === "public") return generatedResponse({ code: "RETURNED", secret: "hidden" }, { status: 409 });
                if (input.mode === "status") return generatedResponse(watched(input, signal), { status: 201 });
                if (input.mode === "not-iterable") return { not: "iterable" };
                return generatedResponse(watched(input, signal), { headers: { "x-stream": "yes" } });
            },
            liveFeedGenerate: async (input) => (async function* () {
                yield { type: "echo", data: input.body };
            })(),
            liveFeedBound: async (input) => (async function* () {
                if (input.mode === "invalid") {
                    yield { type: "note", data: { body: "ok" } };
                    yield { type: "note", data: { body: 1 } };
                    return;
                }
                yield { type: "note", data: { body: "hi", ignored: true } };
                yield { type: "noticeSent", data: { seq: 9223372036854775807n } };
            })()
        }, bindings, {
            integration: {
                secured: {
                    middleware: [(request, response, next) => {
                        if (request.get("authorization") !== "Bearer ok") {
                            response.status(401).json({ code: "AUTH_REQUIRED" });
                            return;
                        }
                        next();
                    }],
                    context: () => ({})
                }
            },
            mapError: (error) => error instanceof Conflict ? { status: 409, value: { code: "CONFLICT" } } : undefined,
            eventStreamKeepAliveIntervalMs: 30
        });
        app.use((error, _request, response, _next) => {
            response.status(error instanceof GeneratedValidationError && error.phase === "input" ? 400 : 500).json({ code: "FAILED" });
        });
        const server = app.listen(0);
        await new Promise((resolve) => server.once("listening", resolve));

        async function readUntil(response, predicate) {
            const reader = response.body.getReader();
            const decoder = new TextDecoder();
            let text = "";
            while (!predicate(text)) {
                const { value, done } = await reader.read();
                if (done) break;
                text += decoder.decode(value, { stream: true });
            }
            return { text, reader };
        }

        function rawGet(url) {
            return new Promise((resolve, reject) => {
                http.get(url, (response) => {
                    let text = "";
                    response.setEncoding("utf8");
                    response.on("data", (chunk) => { text += chunk; });
                    response.on("error", () => undefined);
                    response.on("close", () => resolve({ status: response.statusCode, text, complete: response.complete }));
                }).on("error", reject);
            });
        }

        async function waitFor(condition) {
            for (let attempt = 0; attempt < 100 && !condition(); attempt += 1) {
                await sleep(10);
            }
            assert.ok(condition());
        }

        try {
            const base = `http://127.0.0.1:${server.address().port}`;

            const framed = await fetch(`${base}/watch?mode=framing`, { headers: { "Last-Event-ID": "7" } });
            assert.equal(framed.status, 200);
            assert.equal(framed.headers.get("content-type"), "text/event-stream");
            assert.equal(framed.headers.get("cache-control"), "no-cache");
            assert.equal(framed.headers.get("x-accel-buffering"), "no");
            assert.equal(framed.headers.get("x-stream"), "yes");
            assert.equal(await framed.text(), [
                "event: notice_sent",
                "id: 8",
                'data: {"sequence":9223372036854775807,"sent_at":"2026-12-19T10:00:00.000Z","text":"line\\nbreak"}',
                "",
                "event: heartbeat",
                "id: 9",
                "data:",
                "",
                "event: heartbeat",
                "data:",
                "",
                ""
            ].join("\n"));
            assert.equal(probe.lastEventId, "7");

            const withoutId = await fetch(`${base}/watch?mode=framing`);
            await withoutId.text();
            assert.equal(probe.lastEventId, undefined);

            const keepAlive = await fetch(`${base}/watch?mode=keep-alive`);
            const keepAliveText = await keepAlive.text();
            assert.ok(keepAliveText.startsWith(": keep-alive\n\n"), keepAliveText);
            assert.ok(keepAliveText.endsWith("event: heartbeat\ndata:\n\n"), keepAliveText);

            const unauthorized = await fetch(`${base}/generate`, { method: "POST", body: "{}" });
            assert.equal(unauthorized.status, 401);
            assert.deepEqual(await unauthorized.json(), { code: "AUTH_REQUIRED" });

            const accepted = await fetch(`${base}/generate`, {
                method: "POST",
                headers: { authorization: "Bearer ok", "content-type": "application/json" },
                body: '{"sequence":9223372036854775807,"sent_at":"2026-12-19T10:00:00Z","text":"x"}'
            });
            assert.equal(await accepted.text(), 'event: echo\ndata: {"sequence":9223372036854775807,"sent_at":"2026-12-19T10:00:00.000Z","text":"x"}\n\n');

            const boundStream = await fetch(`${base}/bound?mode=ok`);
            assert.equal(await boundStream.text(), [
                "event: note",
                'data: {"note_body":"HI"}',
                "",
                "event: notice_sent",
                'data: {"sequence":9223372036854775807,"sent_at":"2026-12-19T10:00:00.000Z","text":"bound"}',
                "",
                ""
            ].join("\n"));
            const invalidBound = await rawGet(`${base}/bound?mode=invalid`);
            assert.equal(invalidBound.status, 200);
            assert.equal(invalidBound.text, 'event: note\ndata: {"note_body":"OK"}\n\n');
            assert.equal(invalidBound.complete, false);

            const mapped = await fetch(`${base}/watch?mode=conflict`);
            assert.equal(mapped.status, 409);
            assert.deepEqual(await mapped.json(), { code: "CONFLICT" });
            const returned = await fetch(`${base}/watch?mode=public`);
            assert.equal(returned.status, 409);
            assert.deepEqual(await returned.json(), { code: "RETURNED" });
            const undeclaredStatus = await fetch(`${base}/watch?mode=status`);
            assert.equal(undeclaredStatus.status, 500);
            assert.deepEqual(await undeclaredStatus.json(), { code: "FAILED" });
            const notIterable = await fetch(`${base}/watch?mode=not-iterable`);
            assert.equal(notIterable.status, 500);
            assert.deepEqual(await notIterable.json(), { code: "FAILED" });

            for (const [mode, delivered] of [
                ["invalid", "event: heartbeat\nid: 1\ndata:\n\n"],
                ["undeclared", "event: heartbeat\nid: 1\ndata:\n\n"],
                ["invalid-id", ""],
                ["throws", "event: heartbeat\nid: 1\ndata:\n\n"]
            ]) {
                probe.finalized = false;
                const aborted = await rawGet(`${base}/watch?mode=${mode}`);
                assert.equal(aborted.status, 200, mode);
                assert.equal(aborted.text, delivered, mode);
                assert.equal(aborted.complete, false, mode);
                await waitFor(() => probe.finalized);
            }

            probe.aborted = false;
            probe.finalized = false;
            const client = new AbortController();
            const disconnecting = await fetch(`${base}/watch?mode=disconnect`, { signal: client.signal });
            const { text: firstEvent } = await readUntil(disconnecting, (text) => text.includes("\n\n"));
            assert.equal(firstEvent, "event: heartbeat\nid: 1\ndata:\n\n");
            client.abort();
            await waitFor(() => probe.aborted && probe.finalized);
        } finally {
            server.closeAllConnections();
            await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
        }
        """#
    }
}

extension TypeScriptBackendGeneratedPackageTests {
    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package serves the most specific route whatever the declaration order`() throws {
        let get = { (name: String, path: String, security: ApiAuthorizationHeaderPolicy, parameters: [String]) in
            ApiOperation.get(
                name: name,
                path: .relative(path),
                security: security,
                parameters: parameters.map { .path($0, .string()) },
                response: .string(),
            )
        }
        let package = ApiPackage(name: "Ordering", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Api", definitions: [ApiService(name: "Users", operations: [
                get("any", "/{section}/{id}", .unsecured, ["section", "id"]),
                get("byId", "/users/{id}", .unsecured, ["id"]),
                get("posts", "/users/{id}/posts", .unsecured, ["id"]),
                get("export", "/users/{id}.json", .unsecured, ["id"]),
                get("archive", "/users/{id}.tar.json", .secured, ["id"]),
                get("me", "/users/me", .secured, []),
                get("myItem", "/users/me/{item}", .secured, ["item"])
            ])])
        ])
        try runRuntimeTest(package: package, script: """
        import assert from "node:assert/strict";
        import express from "express";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";

        const app = express();
        const names = ["Any", "ById", "Posts", "Export", "Archive", "Me", "MyItem"];
        let lastId;
        const handlers = Object.fromEntries(names.map((name) => [`apiUsers${name}`, async (input) => {
            lastId = input?.id;
            return name;
        }]));
        registerGeneratedRoutes(app, handlers, undefined, {
            integration: { secured: {
                middleware: [(request, response, next) => request.get("authorization") === "Bearer ok" ? next() : response.status(401).json("refused")],
                context: () => ({})
            } }
        });
        const server = app.listen(0, "127.0.0.1");
        await new Promise((resolve) => server.once("listening", resolve));
        try {
            const get = async (path, headers = {}) => {
                const response = await fetch(`http://127.0.0.1:${server.address().port}${path}`, { headers });
                return [response.status, await response.json()];
            };
            const authorized = { authorization: "Bearer ok" };
            for (const path of ["/users/me", "/users/%6de", "/%75sers/%6D%65?a=%6d", "/users/me/posts", "/users/a.tar.json", "/users/a%2Etar.json"]) {
                assert.deepEqual(await get(path), [401, "refused"], path);
            }
            assert.deepEqual(await get("/users/me", authorized), [200, "Me"]);
            assert.deepEqual(await get("/users/me/posts", authorized), [200, "MyItem"]);
            assert.deepEqual(await get("/users/a.tar.json", authorized), [200, "Archive"]);
            assert.deepEqual(await get("/users/a.json"), [200, "Export"]);
            assert.deepEqual(await get("/users/42"), [200, "ById"]);
            assert.deepEqual(await get("/users/m%2Fe"), [200, "ById"]);
            assert.equal(lastId, "m/e");
            assert.deepEqual(await get("/users/%6D%25%36%64%20%C3%A9%40"), [200, "ById"]);
            assert.equal(lastId, "m%6d é@");
            assert.deepEqual(await get("/users/42/posts"), [200, "Posts"]);
            assert.deepEqual(await get("/teams/42"), [200, "Any"]);
        } finally {
            server.closeAllConnections();
            await new Promise((resolve) => server.close(resolve));
        }
        """)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package serves every spelling of a path with the same route`() throws {
        // One secured route per printable ASCII character, next to an unsecured one that matches them all.
        let characters = (0x21 ... 0x7E).map { ApiOperation.get(name: "char\($0)", path: .relative("/files/a%\(String($0, radix: 16))b"), security: .secured, response: .string()) }
        let package = ApiPackage(name: "Spelling", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Api", definitions: [ApiService(name: "Files", operations: [
                .get(name: "any", path: .relative("/files/{id}"), security: .unsecured, parameters: [.path("id", .string()), .query("q", .string()).optional], response: .string())
            ] + characters)])
        ])
        try runRuntimeTest(package: package, script: #"""
        import assert from "node:assert/strict";
        import express from "express";
        import net from "node:net";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";

        const app = express();
        const codes = Array.from({ length: 0x7e - 0x21 + 1 }, (_, index) => 0x21 + index);
        const handlers = Object.fromEntries(codes.map((code) => [`apiFilesChar${code}`, async () => `char${code}`]));
        registerGeneratedRoutes(app, { ...handlers, apiFilesAny: async (input) => `any ${input.id} ${input.q}` }, undefined, {
            integration: { secured: {
                middleware: [(request, response, next) => request.get("authorization") === "Bearer ok" ? next() : response.status(401).json("refused")],
                context: () => ({})
            } }
        });
        app.use((request, response) => response.status(404).json(request.url));
        const server = app.listen(0, "127.0.0.1");
        await new Promise((resolve) => server.once("listening", resolve));

        /** Sends the target as it is, which `fetch` and `http.request` do not. */
        const get = (target, authorization = "none") => new Promise((resolve, reject) => {
            const socket = net.connect(server.address().port, "127.0.0.1", () => {
                socket.write(Buffer.from(`GET ${target} HTTP/1.1\r\nHost: x\r\nAuthorization: ${authorization}\r\nConnection: close\r\n\r\n`, "latin1"));
            });
            let text = "";
            socket.setEncoding("utf8");
            socket.on("data", (chunk) => { text += chunk; });
            socket.on("error", reject);
            socket.on("close", () => {
                const [head, body] = text.split("\r\n\r\n");
                const status = Number(head.split(" ")[1]);
                resolve([status, status === 400 ? undefined : JSON.parse(body)]);
            });
        });
        try {
            for (const code of codes) {
                const digits = code.toString(16);
                const character = String.fromCharCode(code);
                const spellings = [`%${digits}`, `%${digits.toUpperCase()}`, ...("/?%".includes(character) ? [] : [character])];
                for (const spelling of spellings) {
                    for (const target of [`/files/a${spelling}b`, `/f%69les/%61${spelling}b?q=#`, `http://x/files/a${spelling}b`, `http://[::1]/files/a${spelling}b`]) {
                        assert.deepEqual(await get(target), [401, "refused"], target);
                    }
                    assert.deepEqual(await get(`/files/a${spelling}b`, "Bearer ok"), [200, `char${code}`], spelling);
                }
            }
            assert.deepEqual(await get("/files/x|\"y?q=a#b"), [200, 'any x|"y a#b']);
            // A `%` without two digits is a malformed request, not another spelling.
            assert.equal((await get("/files/a%b"))[0], 400);
            // What follows in the app gets the target as it was sent.
            for (const target of ["/other/a|b%7c", "http://x/other"]) {
                assert.deepEqual(await get(target), [404, target]);
            }
        } finally {
            server.closeAllConnections();
            await new Promise((resolve) => server.close(resolve));
        }
        """#)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package answers every rejection with an error`() throws {
        let failure = ApiTypeSchema.object(typeName: "Failure", properties: [.string("code")])
        let errors = [ApiPublicError(status: 409, response: .json(failure.asRef))]
        let package = ApiPackage(name: "Rejections", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Api", definitions: [ApiService(name: "Vault", operations: [
                ApiOperation.post(name: "read", path: .relative("/vault/secret"), security: .secured, request: .string(), response: .string(), publicErrors: errors),
                ApiOperation.postMultipart(name: "upload", path: .relative("/vault/upload"), security: .unsecured, multiParts: ["file"], response: .string(), publicErrors: errors),
                ApiOperation.webSocket(
                    name: "chat",
                    path: .relative("/vault/chat"),
                    security: .secured,
                    clientMessages: [ApiChannelMessage("ping")],
                    serverMessages: [ApiChannelMessage("pong")],
                ),
                // A less specific route, which a skipped route would fall through to.
                ApiOperation.post(name: "open", path: .relative("/vault/{name}"), security: .unsecured, parameters: [.path("name", .string())], request: nil, response: .string())
            ], references: [failure])])
        ])
        try runRuntimeTest(package: package, script: """
        import assert from "node:assert/strict";
        import express from "express";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";

        class Conflict extends Error {}
        const conflict = new Conflict("conflict");
        const plain = { status: 409, code: "PLAIN" };
        const reasons = [undefined, null, "", 0, false, "route", "router", "text", plain, conflict];
        let stage;
        let reason;
        let reached = [];
        const failAt = (name, asynchronous) => {
            if (stage === name) {
                if (asynchronous) return Promise.reject(reason);
                throw reason;
            }
        };
        // Each stage fails synchronously, or with a rejected promise when its name ends in "Async".
        const step = (name) => {
            failAt(name, false);
            return failAt(`${name}Async`, true);
        };
        const middleware = (name) => (request, response, next) => {
            const failed = step(name);
            if (failed) return failed;
            next();
        };
        const app = (mapError) => {
            const app = express();
            registerGeneratedRoutes(app, {
                apiVaultRead: (input) => { reached.push("read"); return step("handler") ?? "secret"; },
                apiVaultUpload: () => { reached.push("upload"); return "uploaded"; },
                apiVaultChat: () => { reached.push("chat"); return step("handler") ?? (async function* () {})(); },
                apiVaultOpen: () => { reached.push("open"); return "open"; }
            }, undefined, {
                integration: { secured: { middleware: [middleware("policy")], context: () => step("context") ?? {} } },
                operationMiddleware: { apiVaultRead: [middleware("operation")] },
                multipart: { apiVaultUpload: () => ({
                    middleware: [middleware("multipart")],
                    read: () => step("read") ?? new Map([["file", ["part"]]])
                }) },
                mapError
            });
            app.use((error, _request, response, _next) => {
                hostErrors.push(error);
                response.status(500).json("failed");
            });
            return app;
        };
        const mapped = [];
        let hostErrors = [];
        const servers = [app(undefined), app((error) => {
            mapped.push(error);
            return { status: 409, value: { code: "MAPPED" } };
        })].map((app) => app.listen(0, "127.0.0.1"));
        await Promise.all(servers.map((server) => new Promise((resolve) => server.once("listening", resolve))));

        // An application error arrives as thrown. A reason Express would ignore arrives as an error that carries it.
        const assertReported = (error, label) => {
            if ([plain, conflict, "text"].includes(reason)) {
                assert.equal(error, reason, label);
            } else {
                assert.ok(error instanceof Error, label);
                assert.equal(error.cause, reason, label);
            }
        };
        try {
            for (const [path, stages, handler] of [
                ["/vault/secret", ["policy", "operation", "context", "handler"], "read"],
                ["/vault/upload", ["multipart", "read"], "upload"]
            ]) {
                for (stage of stages.flatMap((name) => [name, `${name}Async`])) {
                    for (reason of reasons) {
                        const label = `${path} ${stage} ${String(reason)}`;
                        const post = async (server) => {
                            reached = [];
                            const response = await fetch(`http://127.0.0.1:${server.address().port}${path}`, {
                                method: "POST", headers: { authorization: "token", "content-type": "application/json" }, body: '"x"'
                            });
                            assert.deepEqual(reached, stage.startsWith("handler") ? [handler] : [], label);
                            return [response.status, await response.json()];
                        };
                        hostErrors = [];
                        assert.deepEqual(await post(servers[0]), [500, "failed"], label);
                        assertReported(hostErrors[0], label);
                        mapped.length = 0;
                        assert.deepEqual(await post(servers[1]), [409, { code: "MAPPED" }], label);
                        assert.equal(mapped.length, 1, label);
                        assertReported(mapped[0], label);
                    }
                }
            }

            const { attachGeneratedWebSockets } = await import("./dist/generated/runtime.js");
            const { WebSocket } = await import("ws");
            const channels = app(undefined);
            const server = channels.listen(0, "127.0.0.1");
            servers.push(server);
            await new Promise((resolve) => server.once("listening", resolve));
            attachGeneratedWebSockets(server, channels);
            for (stage of ["policy", "context", "handler", "handlerAsync"]) {
                for (reason of reasons) {
                    reached = [];
                    const status = await new Promise((resolve) => {
                        const socket = new WebSocket(`ws://127.0.0.1:${server.address().port}/vault/chat`, { headers: { authorization: "token" } });
                        socket.on("error", () => undefined);
                        socket.on("open", () => { resolve("open"); socket.close(); });
                        socket.on("unexpected-response", (_request, response) => { response.resume(); resolve(response.statusCode); });
                    });
                    assert.equal(status, 500, `channel ${stage} ${String(reason)}`);
                    assert.deepEqual(reached, stage.startsWith("handler") ? ["chat"] : []);
                }
            }
        } finally {
            for (const server of servers) {
                server.closeAllConnections();
                await new Promise((resolve) => server.close(resolve));
            }
        }
        """)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package ends event streams that nobody reads`() throws {
        let failure = ApiTypeSchema.object(typeName: "Failure", properties: [.string("code")])
        let package = ApiPackage(name: "Unread", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [
                ApiOperation.get(
                    name: "watch",
                    path: .relative("/watch"),
                    security: .unsecured,
                    parameters: [.query("mode", .string())],
                    events: .eventStream { ApiStreamEvent("tick") },
                    publicErrors: [.init(status: 409, response: .json(failure.asRef))],
                ),
                ApiOperation.get(name: "ping", path: .relative("/ping"), security: .unsecured, response: .string())
            ], references: [failure])])
        ])
        try runRuntimeTest(package: package, script: #"""
        import assert from "node:assert/strict";
        import express from "express";
        import net from "node:net";
        import { setTimeout as sleep } from "node:timers/promises";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";
        import { generatedResponse } from "./dist/generated/runtime.js";

        const counts = { requests: 0, called: 0, running: 0, abortedAtReturn: 0, read: 0, returned: 0 };
        const reset = () => Object.keys(counts).forEach((key) => { counts[key] = 0; });
        // What the policy and the handler wait for before they continue.
        const gates = { context: undefined, handler: undefined };
        const close = (name) => {
            let open;
            gates[name] = new Promise((resolve) => { open = resolve; });
            return open;
        };
        // Never waits, so reading it for nobody would block the event loop.
        const endless = () => ({
            [Symbol.asyncIterator]: () => ({
                next: async () => {
                    counts.read += 1;
                    assert.ok(counts.read < 100_000, "the stream runs without a reader");
                    return { value: { type: "tick" }, done: false };
                },
                return: async () => {
                    counts.returned += 1;
                    return { value: undefined, done: true };
                }
            })
        });
        const app = express();
        registerGeneratedRoutes(app, {
            liveFeedWatch: async (input, _context, signal) => {
                counts.called += 1;
                counts.running += 1;
                signal.addEventListener("abort", () => { counts.running -= 1; }, { once: true });
                if (input.mode === "conflict") return generatedResponse({ code: "CONFLICT" }, { status: 409 });
                await gates.handler;
                counts.abortedAtReturn += signal.aborted ? 1 : 0;
                return generatedResponse(endless(), { headers: { "x-stream": "yes" } });
            },
            liveFeedPing: () => "pong"
        }, undefined, {
            integration: { unsecured: { context: async () => { counts.requests += 1; await gates.context; } } },
            eventStreamKeepAliveIntervalMs: 60_000
        });
        const server = app.listen(0, "127.0.0.1");
        await new Promise((resolve) => server.once("listening", resolve));
        const port = server.address().port;
        let connections = 0;
        server.on("connection", (socket) => {
            connections += 1;
            socket.once("close", () => { connections -= 1; });
        });
        const timers = () => process.getActiveResourcesInfo().filter((name) => name === "Timeout").length;
        async function waitFor(condition) {
            for (let attempt = 0; attempt < 200 && !condition(); attempt += 1) {
                await sleep(10);
            }
            assert.ok(condition(), JSON.stringify(counts));
        }
        /** Sends a request on each of `count` connections and closes them all once `arrived` holds. */
        async function leaveEarly(count, arrived) {
            const sockets = await Promise.all(Array.from({ length: count }, () => new Promise((resolve, reject) => {
                const socket = net.connect(port, "127.0.0.1", () => {
                    socket.write("GET /watch?mode=endless HTTP/1.1\r\nHost: x\r\n\r\n");
                    resolve(socket);
                }).once("error", reject);
            })));
            await waitFor(arrived);
            sockets.forEach((socket) => socket.destroy());
            await waitFor(() => connections === 0);
            assert.equal(counts.read, 0);
        }

        try {
            const idleTimers = timers();

            // The clients leave while the policy runs: the handler is never called.
            const finishPolicy = close("context");
            await leaveEarly(200, () => counts.requests === 200);
            finishPolicy();
            await sleep(100);
            assert.deepEqual(counts, { requests: 200, called: 0, running: 0, abortedAtReturn: 0, read: 0, returned: 0 });
            assert.equal(timers(), idleTimers);

            // The clients leave while the handler prepares the stream: its signal aborts and the stream is returned unread.
            reset();
            const finishHandler = close("handler");
            await leaveEarly(200, () => counts.called === 200);
            finishHandler();
            await waitFor(() => counts.returned === 200);
            assert.deepEqual(counts, { requests: 200, called: 200, running: 0, abortedAtReturn: 200, read: 0, returned: 200 });
            assert.equal(timers(), idleTimers);

            // HEAD answers with the headers of the stream and leaves the connection to the next request.
            reset();
            const socket = net.connect(port, "127.0.0.1");
            let received = "";
            socket.setEncoding("utf8").on("data", (chunk) => { received += chunk; });
            const send = async (method, path, end) => {
                received = "";
                socket.write(`${method} ${path} HTTP/1.1\r\nHost: x\r\n\r\n`);
                await waitFor(() => received.endsWith(end));
                return received;
            };
            const head = await send("HEAD", "/watch?mode=endless", "\r\n\r\n");
            assert.match(head, /^HTTP\/1\.1 200 OK\r\n/);
            for (const header of ["x-stream: yes", "Content-Type: text/event-stream", "Cache-Control: no-cache", "X-Accel-Buffering: no"]) {
                assert.ok(head.includes(`\r\n${header}\r\n`), header);
            }
            await waitFor(() => counts.returned === 1);
            assert.deepEqual(counts, { requests: 1, called: 1, running: 0, abortedAtReturn: 0, read: 0, returned: 1 });
            assert.match(await send("GET", "/ping", '"pong"'), /^HTTP\/1\.1 200 OK\r\n/);
            assert.match(await send("HEAD", "/watch?mode=conflict", "\r\n\r\n"), /^HTTP\/1\.1 409 Conflict\r\n/);
            socket.destroy();
        } finally {
            server.closeAllConnections();
            await new Promise((resolve) => server.close(resolve));
        }
        """#)
    }

    private func channel(_ name: String, _ path: String, security: ApiAuthorizationHeaderPolicy, parameters: [ApiParameter] = []) -> ApiOperation {
        .webSocket(
            name: name,
            path: .relative(path),
            security: security,
            parameters: parameters,
            clientMessages: [ApiChannelMessage("ping")],
            serverMessages: [ApiChannelMessage("name", .string())],
        )
    }

    /// Node code that sends a request over its own socket, with the `Upgrade` headers of a handshake or without.
    private var channelClient: String { #"""
    import net from "node:net";
    const ask = (port, path, { handshake = false, key = "none", method = "GET" } = {}) => new Promise((resolve, reject) => {
        const upgrade = ["Connection: Upgrade", "Upgrade: websocket", "Sec-WebSocket-Version: 13", "Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ=="];
        const socket = net.connect(port, "127.0.0.1", () => {
            socket.write([`${method} ${path} HTTP/1.1`, "Host: x", "Authorization: any", `X-Key: ${key}`, ...(handshake ? upgrade : ["Connection: close"]), "", ""].join("\r\n"));
        });
        let text = "";
        socket.setEncoding("latin1");
        socket.on("data", (chunk) => {
            text += chunk;
            // The channel's first message names the operation. Its close frame would wait for an answer.
            if (text.startsWith("HTTP/1.1 101 ") && text.includes('"}')) socket.destroy();
        });
        socket.on("error", reject);
        socket.on("close", () => {
            const [head, body] = text.split("\r\n\r\n");
            const status = Number(head.split(" ")[1]);
            resolve([status, status === 101 ? JSON.parse(body.slice(body.indexOf("{"), body.lastIndexOf("}") + 1)).data : body === "" ? undefined : JSON.parse(body.slice(body.indexOf('"'), body.lastIndexOf('"') + 1))]);
        });
    });
    """# }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil), arguments: [false, true])
    func `generated package serves handshakes with channels and other requests with ordinary routes`(channelsFirst: Bool) throws {
        let id = ApiParameter.path("id", .string())
        let channels = [
            channel("join", "/rooms", security: .secured),
            channel("live", "/live/{id}", security: .unsecured, parameters: [id]),
            channel("alone", "/alone", security: .secured)
        ]
        let gets: [ApiOperation] = [
            .get(name: "history", path: .relative("/rooms"), security: .unsecured, response: .string()),
            .get(name: "stats", path: .relative("/live/stats"), security: .secured, response: .string()),
            .get(name: "plain", path: .relative("/plain"), security: .unsecured, response: .string())
        ]
        let package = ApiPackage(name: "Sharing", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Api", definitions: [ApiService(name: "Rooms", operations: channelsFirst ? channels + gets : gets + channels)])
        ])
        try runRuntimeTest(package: package, script: channelClient + #"""

        import assert from "node:assert/strict";
        import express from "express";
        import { attachGeneratedWebSockets } from "./dist/generated/runtime.js";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";

        const policies = [];
        const policy = (name, key) => ({
            middleware: [(request, response, next) => {
                policies.push(name);
                return key === undefined || request.get("x-key") === key ? next() : response.status(401).json("refused");
            }],
            context: () => ({})
        });
        const channel = (name) => async () => (async function* () { yield { type: "name", data: name }; })();
        const get = (name) => async () => name;
        const app = express();
        registerGeneratedRoutes(app, {
            apiRoomsJoin: channel("join"), apiRoomsLive: channel("live"), apiRoomsAlone: channel("alone"),
            apiRoomsHistory: get("history"), apiRoomsStats: get("stats"), apiRoomsPlain: get("plain")
        }, undefined, { integration: { secured: policy("secured", "ok"), unsecured: policy("unsecured") } });
        const server = app.listen(0, "127.0.0.1");
        await new Promise((resolve) => server.once("listening", resolve));
        attachGeneratedWebSockets(server, app);
        const { port } = server.address();
        const handshake = true;
        try {
            for (const [path, options, expected, ran] of [
                ["/rooms", { handshake }, [401, "refused"], ["secured"]],
                ["/rooms", { handshake, key: "ok" }, [101, "join"], ["secured"]],
                ["/rooms", {}, [200, "history"], ["unsecured"]],
                ["/live/stats", { handshake }, [101, "live"], ["unsecured"]],
                ["/live/stats", {}, [401, "refused"], ["secured"]],
                ["/live/stats", { key: "ok" }, [200, "stats"], ["secured"]],
                // Only a `GET` can be a handshake.
                ["/rooms", { handshake, method: "HEAD" }, [200, undefined], ["unsecured"]],
                // Without a channel or a `GET` that matches.
                ["/plain", { handshake }, [200, "plain"], ["unsecured"]],
                ["/alone", { key: "ok" }, [426, undefined], []],
                ["/live/7", {}, [426, undefined], []]
            ]) {
                policies.length = 0;
                assert.deepEqual(await ask(port, path, options), expected, `${path} ${JSON.stringify(options)}`);
                assert.deepEqual(policies, ran, `${path} ${JSON.stringify(options)}`);
            }
        } finally {
            server.closeAllConnections();
            await new Promise((resolve) => server.close(resolve));
        }
        """#)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `two generated packages serve their channels on one server`() throws {
        let package = { (name: String) in
            ApiPackage(name: name, targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
                ApiModule(name: "Api", definitions: [ApiService(name: "Live", operations: [
                    channel("watch", "/\(name)", security: .unsecured)
                ])])
            ])
        }
        let second = try TypeScriptBackendApiPackageGenerator(package: package("second"), options: .existingProject(sourceDirectory: "src/second")).generatedFiles()
        let sources = Dictionary(uniqueKeysWithValues: second.map { ($0.relativePath, $0.contents) })
        try runRuntimeTest(package: package("first"), sources: sources, script: channelClient + #"""

        import assert from "node:assert/strict";
        import express from "express";
        import * as first from "./dist/generated/index.js";
        import * as second from "./dist/second/index.js";

        const channel = (name) => async () => (async function* () { yield { type: "name", data: name }; })();
        for (const attached of [[first, second], [first], [second], [second, first], [first, first]]) {
            const app = express();
            first.registerGeneratedRoutes(app, { apiLiveWatch: channel("first") });
            second.registerGeneratedRoutes(app, { apiLiveWatch: channel("second") });
            const server = app.listen(0, "127.0.0.1");
            await new Promise((resolve) => server.once("listening", resolve));
            attached.forEach((backend) => backend.attachGeneratedWebSockets(server, app));
            try {
                for (const name of ["first", "second", "first"]) {
                    assert.deepEqual(await ask(server.address().port, `/${name}`, { handshake: true }), [101, name]);
                }
                // One server hands its handshakes to one app.
                for (const backend of [first, second]) {
                    assert.throws(() => backend.attachGeneratedWebSockets(server, express()), /already serves the message channels of another app/);
                }
            } finally {
                server.closeAllConnections();
                await new Promise((resolve) => server.close(resolve));
            }
        }
        """#)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package cancels message channels whose client left before the upgrade`() throws {
        let package = ApiPackage(name: "Leaving", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Rooms", operations: [
                ApiOperation.webSocket(
                    name: "chat",
                    path: .relative("/chat"),
                    security: .unsecured,
                    clientMessages: [ApiChannelMessage("say", .string())],
                    serverMessages: [ApiChannelMessage("echo", .string())],
                )
            ])])
        ])
        try runRuntimeTest(package: package, script: #"""
        import assert from "node:assert/strict";
        import express from "express";
        import net from "node:net";
        import { setTimeout as sleep } from "node:timers/promises";
        import { attachGeneratedWebSockets } from "./dist/generated/runtime.js";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";

        const counts = { requests: 0, called: 0, aborted: 0, returned: 0, closed: 0 };
        const reset = () => Object.keys(counts).forEach((key) => { counts[key] = 0; });
        const gates = {};
        const close = (name) => {
            let open;
            gates[name] = new Promise((resolve) => { open = resolve; });
            return open;
        };
        const app = express();
        registerGeneratedRoutes(app, {
            liveRoomsChat: async (_input, _context, incoming, signal) => {
                counts.called += 1;
                signal.addEventListener("abort", () => { counts.aborted += 1; }, { once: true });
                await gates.handler;
                const messages = incoming[Symbol.asyncIterator]();
                return {
                    [Symbol.asyncIterator]: () => ({
                        next: async () => {
                            const { value, done } = await messages.next();
                            return done ? { value: undefined, done } : { value: { type: "echo", data: value.data }, done };
                        },
                        return: async () => {
                            counts.returned += 1;
                            return { value: undefined, done: true };
                        }
                    })
                };
            }
        }, undefined, {
            integration: { unsecured: { context: async () => { counts.requests += 1; await gates.policy; } } }
        });
        const server = app.listen(0, "127.0.0.1");
        await new Promise((resolve) => server.once("listening", resolve));
        server.on("connection", (socket) => socket.once("close", () => { counts.closed += 1; }));
        attachGeneratedWebSockets(server, app);

        const handshake = [
            "GET /chat HTTP/1.1", "Host: x", "Connection: Upgrade", "Upgrade: websocket",
            "Sec-WebSocket-Version: 13", "Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==", "", ""
        ].join("\r\n");
        const open = () => new Promise((resolve) => {
            const socket = net.connect({ port: server.address().port, host: "127.0.0.1", allowHalfOpen: true }, () => {
                socket.write(handshake);
                resolve(socket);
            });
            socket.on("error", () => undefined);
        });
        async function waitFor(condition) {
            for (let attempt = 0; attempt < 200 && !condition(); attempt += 1) {
                await sleep(10);
            }
            assert.ok(condition(), JSON.stringify(counts));
        }
        /** The ways a client can leave. */
        const departures = { closes: (socket) => socket.destroy(), resets: (socket) => socket.resetAndDestroy(), ends: (socket) => socket.end() };

        try {
            for (const [name, leave] of Object.entries(departures)) {
                // While the policy runs: the handler is never called.
                reset();
                const finishPolicy = close("policy");
                const early = await open();
                await waitFor(() => counts.requests === 1);
                leave(early);
                await waitFor(() => counts.closed === 1);
                finishPolicy();
                await sleep(50);
                assert.equal(counts.called, 0, name);

                // While the handler prepares the channel: its signal aborts at once, and its messages are returned unread.
                reset();
                const finishHandler = close("handler");
                const late = await open();
                await waitFor(() => counts.called === 1);
                leave(late);
                await waitFor(() => counts.aborted === 1);
                finishHandler();
                await waitFor(() => counts.returned === 1);
                early.destroy();
                late.destroy();
            }

            // A message sent before the server answers still reaches the handler.
            reset();
            const finishPolicy = close("policy");
            const eager = await open();
            await waitFor(() => counts.requests === 1);
            const payload = Buffer.from('{"type":"say","data":"hi"}');
            eager.write(Buffer.concat([Buffer.from([0x81, 0x80 | payload.length, 0, 0, 0, 0]), payload]));
            let received = "";
            eager.on("data", (chunk) => { received += chunk.toString("latin1"); });
            await sleep(50);
            finishPolicy();
            await waitFor(() => received.endsWith('{"type":"echo","data":"hi"}'));
            assert.ok(received.startsWith("HTTP/1.1 101 "));
            eager.destroy();
            await waitFor(() => counts.returned === 1);
        } finally {
            server.closeAllConnections();
            await new Promise((resolve) => server.close(resolve));
        }
        """#)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package accepts valid input only and gives handlers the documented types`() throws {
        let rank = ApiTypeSchema.intEnum(typeName: "Rank", values: [(name: "first", rawValue: 1), (name: "wide", rawValue: 9_223_372_036_854_775_807)])
        let labels = ApiTypeSchema.keyedByString(.string())
        let ranked = ApiTypeSchema.object(typeName: "Ranked", properties: [.ref("rank", of: rank), .int("count"), .binary("data").omittable])
        let wrapperLike = ApiTypeSchema.object(typeName: "WrapperLike", properties: [
            .string("kind"), .int32("status"), .keyedByString("headers", valueType: .string()), .string("value")
        ])
        let envelope = ApiTypeSchema.dynamicObject(
            typeName: "Envelope",
            objectTypePropertyName: "type",
            objectDataPropertyName: "data",
            alternateObjectDataPropertyName: "payload",
            objectTypes: [(objectTypeName: "Labels", objectTypeRawName: "labels", objectType: labels)],
            extraProperties: [.boolLiteral("accepted", value: true)],
        )
        let echo = { (name: String, type: ApiTypeSchema) in
            ApiOperation.post(name: name, path: .relative("/\(name)"), security: .unsecured, request: type, response: type, acceptableStatuses: [200])
        }
        let package = ApiPackage(name: "Strict", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Api", definitions: [ApiService(name: "All", operations: [
                echo("labels", labels),
                echo("groups", .array(labels)),
                echo("envelope", envelope.asRef),
                echo("ranked", ranked.asRef),
                echo("wrapper", wrapperLike.asRef),
                ApiOperation.get(
                    name: "parameters",
                    path: .relative("/parameters/{rank}"),
                    security: .unsecured,
                    parameters: [
                        .path("rank", .intEnumValue(type: rank.asRef)),
                        .query("ranks", .intEnumArray(type: rank.asRef)).optional,
                        .cookie("session", .string()).optional
                    ],
                    response: .string(),
                ),
                ApiOperation.webSocket(
                    name: "channel",
                    path: .relative("/channel"),
                    security: .unsecured,
                    clientMessages: [ApiChannelMessage("labels", labels)],
                    serverMessages: [ApiChannelMessage("done")],
                )
            ], references: [rank, ranked, wrapperLike, envelope])])
        ])
        try runRuntimeTest(package: package, sources: ["src/fixture.ts": """
        import type { Rank } from "./generated/models.js";
        import type { ApiAllParametersInput } from "./generated/routes.js";

        const name = (rank: Rank): string => {
            switch (rank) {
                case 1n: return "first";
                case 9223372036854775807n: return "wide";
            }
        };
        export const names = (input: ApiAllParametersInput): string[] => [input.rank, ...input.ranks ?? []].map(name);
        // @ts-expect-error an integer enum is a bigint
        export const number: Rank = 1;
        """], script: #"""
        import assert from "node:assert/strict";
        import express from "express";
        import { WebSocket } from "ws";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";
        import { attachGeneratedWebSockets, generatedResponse } from "./dist/generated/runtime.js";

        let input;
        let respond = (body) => body;
        const receive = (value) => {
            input = value;
            return respond(value);
        };
        const app = express();
        registerGeneratedRoutes(app, {
            apiAllLabels: receive, apiAllGroups: receive, apiAllEnvelope: receive, apiAllRanked: receive, apiAllWrapper: receive,
            apiAllParameters: (parameters) => { receive(parameters); return "ok"; },
            apiAllChannel: async (_input, _context, incoming) => (async function* () {
                for await (const message of incoming) input = message;
            })()
        }, undefined, { jsonBodyParser: express.raw({ type: "application/json", limit: "40mb" }) });
        app.use((error, _request, response, _next) => {
            response.status(error.phase === "input" ? 400 : 500).json(error.phase ?? "unexpected");
        });
        const server = app.listen(0, "127.0.0.1");
        await new Promise((resolve) => server.once("listening", resolve));
        attachGeneratedWebSockets(server, app);
        const origin = `127.0.0.1:${server.address().port}`;
        const post = async (path, body) => {
            input = undefined;
            const response = await fetch(`http://${origin}/${path}`, { method: "POST", headers: { "content-type": "application/json" }, body });
            return { status: response.status, text: await response.text(), headers: response.headers };
        };
        const accepts = async (path, body, expected = body) => {
            const { status, text } = await post(path, body);
            assert.deepEqual([status, text], [200, expected], `${path} ${body}`);
        };
        const refuses = async (path, body) => {
            assert.equal((await post(path, body)).status, 400, `${path} ${body}`);
            assert.equal(input, undefined);
        };

        try {
            // A dictionary is a JSON object, wherever it is used.
            await accepts("labels", '{"a":"b"}');
            await accepts("groups", '[{"a":"b"},{}]');
            await accepts("envelope", '{"type":"labels","data":{"a":"b"},"accepted":true}');
            for (const value of ['["a","b"]', '"hey"', "42", "true", "null", '{"a":1}']) {
                await refuses("labels", value);
                await refuses("groups", `[${value}]`);
                await refuses("envelope", `{"type":"labels","accepted":true,"data":${value}}`);
                input = undefined;
                const code = await new Promise((resolve) => {
                    const socket = new WebSocket(`ws://${origin}/channel`);
                    socket.on("open", () => socket.send(`{"type":"labels","data":${value}}`));
                    socket.on("close", resolve);
                });
                assert.equal(code, 1007, value);
                assert.equal(input, undefined);
            }
            for (const value of [["a"], new Map([["a", "b"]]), "a", 1]) {
                respond = () => value;
                assert.equal((await post("labels", "{}")).status, 500);
            }
            respond = (body) => body;

            // The fixed value of an extra property is enforced.
            await refuses("envelope", '{"type":"labels","accepted":false,"data":{}}');

            // Integers: any spelling of a whole number, and enums as bigint in every location.
            await accepts("ranked", '{"rank":1,"count":5}');
            assert.deepEqual(input, { rank: 1n, count: 5n, data: undefined });
            await accepts("ranked", '{"rank":1.0,"count":5.0}', '{"rank":1,"count":5}');
            assert.deepEqual(input, { rank: 1n, count: 5n, data: undefined });
            await accepts("ranked", '{"rank":9223372036854775807,"count":-9223372036854775808}');
            for (const [rank, count] of [["2", "5"], ["1", "5.5"], ["1", "9223372036854775808"], ["1", "1e400"], ['"1"', "5"], ["1", '"5"']]) {
                await refuses("ranked", `{"rank":${rank},"count":${count}}`);
            }
            const parameters = async (path, cookie) => {
                input = undefined;
                const response = await fetch(`http://${origin}/parameters/${path}`, { headers: cookie === undefined ? {} : { cookie } });
                return response.status;
            };
            assert.equal(await parameters("1?ranks=1,9223372036854775807"), 200);
            assert.deepEqual(input, { rank: 1n, ranks: [1n, 9223372036854775807n], session: undefined });
            assert.equal(await parameters("2"), 400);
            assert.equal(await parameters("one"), 400);

            // Cookies.
            for (const [cookie, expected] of [
                ["promo=50%; session=abc", "abc"],
                ["%=1; session=a%20b", "a b"],
                ['session="a b=c"; other="x"', "a b=c"],
                ['session="a%20b"', "a b"],
                ["session=", ""],
                ['session="', '"'],
                ["promo=50%", undefined]
            ]) {
                assert.equal(await parameters("1", cookie), 200, cookie);
                assert.equal(input.session, expected, cookie);
            }
            assert.equal(await parameters("1", "session=50%"), 400);

            // Large binary data, and what is not base64.
            const data = Buffer.alloc(20_000_000, 7);
            const large = await post("ranked", `{"rank":1,"count":1,"data":"${data.toString("base64")}"}`);
            assert.equal(large.status, 200);
            assert.ok(data.equals(input.data));
            assert.equal(large.text.length, 26_666_668 + '{"rank":1,"count":1,"data":""}'.length);
            for (const [text, bytes] of [["", ""], ["AQID", "010203"], ["AQI=", "0102"], ["AQ==", "01"]]) {
                await accepts("ranked", `{"rank":1,"count":1,"data":"${text}"}`);
                assert.equal(Buffer.from(input.data).toString("hex"), bytes);
            }
            for (const text of ["A", "AQ", "AQI", "A===", "====", "AQ=I", "AQ==AQID", "AQI-", "AQID\n", " AQI"]) {
                await refuses("ranked", JSON.stringify({ rank: 1, count: 1, data: text }));
            }

            // Invalid UTF-8 is refused, not replaced.
            await refuses("labels", Buffer.concat([Buffer.from('{"a":"'), Buffer.from([0xc3, 0x28]), Buffer.from('"}')]));

            // JSON that looks like the response wrapper is an ordinary value.
            await accepts("wrapper", '{"kind":"generated-response","status":201,"headers":{"x-fake":"1"},"value":"v"}');
            respond = (body) => generatedResponse(body, { headers: { "x-real": "1" } });
            const wrapped = await post("wrapper", '{"kind":"generated-response","status":201,"headers":{"x-fake":"1"},"value":"v"}');
            assert.deepEqual([wrapped.status, wrapped.headers.get("x-real"), wrapped.headers.get("x-fake")], [200, "1", null]);

            // One invalid header leaves none of the others on the error response.
            for (const headers of [{ "x-token": "abc", "x-bad": "a\nb" }, { "x-token": "abc", "bad name": "x" }]) {
                respond = (body) => generatedResponse(body, { headers });
                const failed = await post("labels", "{}");
                assert.equal(failed.status, 500);
                assert.equal(failed.headers.get("x-token"), null);
            }

            const upgradeRequired = await fetch(`http://${origin}/channel`);
            assert.equal(upgradeRequired.status, 426);
            assert.equal(upgradeRequired.headers.get("upgrade"), "websocket");
            assert.match(upgradeRequired.headers.get("connection"), /upgrade/i);
        } finally {
            server.closeAllConnections();
            await new Promise((resolve) => server.close(resolve));
        }
        """#)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package installs no route when a registration check fails`() throws {
        let open = ApiOperation.get(name: "open", path: .relative("/open"), security: .unsecured, response: .string())
        let package = ApiPackage(name: "Checks", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Api", definitions: [ApiService(name: "All", operations: [
                open,
                ApiOperation.get(name: "secured", path: .relative("/{id}/secured"), security: .secured, parameters: [.path("id", .string())], response: .string()),
                ApiOperation.post(
                    name: "bound",
                    path: .relative("/{id}/bound"),
                    security: .unsecured,
                    parameters: [.path("id", .string())],
                    request: .reference(typeName: "External", strict: false),
                    response: .string()
                ),
                ApiOperation.postMultipart(name: "upload", path: .relative("/{id}/upload"), security: .unsecured, parameters: [.path("id", .string())], multiParts: ["file"], response: .string())
            ])])
        ])
        try runRuntimeTest(package: package, script: """
        import assert from "node:assert/strict";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";

        const handler = () => "ok";
        for (const [handlers, options, message] of [
            [{ apiAllSecured: handler }, {}, /Missing secured request policy/],
            [{ apiAllBound: handler }, {}, /Missing schema binding/],
            [{ apiAllUpload: handler }, {}, /Missing multipart adapter/],
            [{ apiAllUpload: handler }, { multipart: { apiAllUpload: () => { throw new Error("no storage"); } } }, /no storage/]
        ]) {
            const installed = [];
            const app = new Proxy({}, { get: (_target, method) => (...route) => { installed.push([method, route[0]]); } });
            assert.throws(() => registerGeneratedRoutes(app, { apiAllOpen: handler, ...handlers }, undefined, options), message);
            assert.deepEqual(installed, []);
        }
        """)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package answers 413 to bodies over the limit, with and without an error mapper`() throws {
        let package = ApiPackage(name: "Limits", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Api", definitions: [ApiService(name: "All", operations: [
                ApiOperation.post(name: "json", path: .relative("/json"), security: .unsecured, request: .string(), response: .string()),
                ApiOperation.post(name: "file", path: .relative("/file"), security: .unsecured, requestType: .file, responseType: .json(.string())),
                ApiOperation.postMultipart(name: "form", path: .relative("/form"), security: .unsecured, multiParts: ["file"], response: .string())
            ])])
        ])
        try runRuntimeTest(package: package, script: """
        import assert from "node:assert/strict";
        import express from "express";
        import { registerGeneratedRoutes } from "./dist/generated/routes.js";

        const handlers = { apiAllJson: () => "ok", apiAllFile: () => "ok", apiAllForm: () => "ok" };
        let adapterLimit;
        const multipart = { apiAllForm: ({ maxBodySize }) => {
            adapterLimit = maxBodySize;
            return { middleware: [express.raw({ type: () => true, limit: maxBodySize })], read: () => new Map([["file", ["a"]]]) };
        } };
        const register = (app, options) => registerGeneratedRoutes(app, handlers, undefined, { multipart, ...options });

        async function statuses(path, contentType, sizes, options) {
            const app = express();
            register(app, options);
            app.use((error, _request, response, _next) => response.status(error.status ?? 500).end());
            const server = app.listen(0);
            await new Promise((resolve) => server.once("listening", resolve));
            try {
                const result = [];
                for (const size of sizes) {
                    const response = await fetch(`http://127.0.0.1:${server.address().port}${path}`, {
                        method: "POST", headers: { "Content-Type": contentType }, body: `"${"x".repeat(size - 2)}"`
                    });
                    result.push(response.status);
                }
                return result;
            } finally {
                server.closeAllConnections();
                server.close();
            }
        }

        const megabyte = 1024 * 1024;
        for (const mapError of [undefined, () => undefined]) {
            assert.deepEqual(await statuses("/json", "application/json", [megabyte, megabyte + 1], { mapError }), [200, 413]);
            assert.deepEqual(await statuses("/file", "image/png", [20 * megabyte, 20 * megabyte + 1], { mapError }), [200, 413]);
            assert.deepEqual(await statuses("/form", "multipart/form-data", [20 * megabyte, 20 * megabyte + 1], { mapError }), [200, 413]);
            const bodyLimits = { json: 10, upload: 20 };
            assert.deepEqual(await statuses("/json", "application/json", [10, 11], { mapError, bodyLimits }), [200, 413]);
            assert.deepEqual(await statuses("/file", "image/png", [20, 21], { mapError, bodyLimits }), [200, 413]);
            assert.deepEqual(await statuses("/form", "multipart/form-data", [20, 21], { mapError, bodyLimits }), [200, 413]);
            assert.equal(adapterLimit, 20);
        }
        for (const bodyLimits of [{ json: 0 }, { upload: -1 }, { json: Number.NaN }]) {
            assert.throws(() => register(express(), { bodyLimits }), /Body limits must be positive/);
        }
        """)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated package keeps the names of the contract and patches inside lists`() throws {
        let date = ApiTypeSchema.object("Date") {
            ApiModelProperty.date("class")
            ApiModelProperty(rawName: "names", propertyName: "names", dataType: .array(.string().asPatchable))
        }
        let envelope = ApiTypeSchema.dynamicObject(
            typeName: "Envelope",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "data",
            objectTypes: [(objectTypeName: "date", objectTypeRawName: "date", objectType: date.asRef)],
            extraProperties: [.string("payload")],
        )
        let status = ApiTypeSchema.reference(typeName: "ExternalStatus", strict: false)
        let package = ApiPackage(name: "Names", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Api", definitions: [ApiService(name: "All", operations: [
                .post(name: "echo", path: .relative("/echo"), security: .unsecured, request: envelope.asRef, response: envelope.asRef, acceptableStatuses: [200]),
                .get(
                    name: "list",
                    path: .relative("/list/{default}"),
                    security: .unsecured,
                    parameters: [.path("default", .stringEnumValue(type: status)), .query("in", .intEnumArray(type: status)).optional],
                    response: .string(),
                )
            ], references: [date, envelope])])
        ])
        try runRuntimeTest(package: package, script: """
        import assert from "node:assert/strict";
        import express from "express";
        import { z } from "zod";
        import { registerGeneratedRoutes } from "./dist/generated/index.js";

        const seen = [];
        const app = express();
        registerGeneratedRoutes(app, {
            apiAllEcho: (input) => { seen.push(input); return input; },
            apiAllList: (input) => { seen.push(input); return "ok"; }
        }, { apiAllList: { input: z.object({ default: z.enum(["open"]), in: z.array(z.bigint()).optional() }) } });
        app.use((_error, _request, response, _next) => response.status(400).end());
        const server = app.listen(0);
        await new Promise((resolve) => server.once("listening", resolve));
        const base = `http://127.0.0.1:${server.address().port}`;
        try {
            const wire = { kind: "date", payload: "extra", data: { class: "2026-01-02T03:04:05.000Z", names: ["a", null] } };
            const echoed = await fetch(`${base}/echo`, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(wire) });
            assert.deepEqual(await echoed.json(), wire);
            assert.deepEqual(seen.pop(), {
                objectType: "date",
                payload: { class: new Date("2026-01-02T03:04:05.000Z"), names: [{ state: "modified", value: "a" }, { state: "modified", value: null }] },
                payload_: "extra"
            });
            assert.equal((await fetch(`${base}/list/open?in=1,2`)).status, 200);
            assert.deepEqual(seen.pop(), { default: "open", in: [1n, 2n] });
            assert.equal((await fetch(`${base}/list/closed`)).status, 400);
        } finally {
            server.close();
        }
        """)
    }

    /// Generates `package`, compiles it and runs `script` as a Node module next to it.
    /// `sources` are extra files to compile, by path.
    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil))
    func `generated codecs validate models that lead back to themselves`() throws {
        let nodeID = UUID()
        let node = ApiTypeSchema.object(typeName: "Node", properties: [
            .string("name"),
            .object("parent", of: .reference(typeName: "Node", uuid: nodeID)).optional,
            .array("children", of: .reference(typeName: "Node", uuid: nodeID))
        ], uuid: nodeID)
        let blockID = UUID()
        let group = ApiTypeSchema.object(typeName: "Group", properties: [.array("blocks", of: .reference(typeName: "Block", uuid: blockID))])
        let block = ApiTypeSchema.dynamicObject(
            typeName: "Block",
            objectTypePropertyName: "type",
            objectDataPropertyName: "data",
            objectTypes: [
                (objectTypeName: "text", objectTypeRawName: "text", objectType: .string()),
                (objectTypeName: "group", objectTypeRawName: "group", objectType: group.asRef)
            ],
            uuid: blockID,
        )
        let package = ApiPackage(name: "Trees", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Trees", definitions: [ApiService(name: "All", operations: [
                .post(name: "save", path: .relative("/node"), security: .unsecured, request: node.asRef, response: node.asRef),
                .post(name: "add", path: .relative("/block"), security: .unsecured, request: block.asRef, response: block.asRef)
            ], references: [node, group, block])])
        ])
        try runRuntimeTest(package: package, script: """
        import assert from "node:assert/strict";
        import { decodeBlock, decodeNode, encodeBlock, encodeNode } from "./dist/generated/models.js";

        const leaf = { name: "leaf", children: [] };
        const tree = { name: "tree", parent: leaf, children: [{ name: "branch", children: [leaf] }] };
        assert.deepEqual(JSON.parse(JSON.stringify(encodeNode(decodeNode(tree)))), tree);
        assert.throws(() => decodeNode({ name: "tree", children: [{ name: "branch", children: [{ name: 1, children: [] }] }] }), /children/);

        const block = { type: "group", data: { blocks: [{ type: "text", data: "a" }, { type: "group", data: { blocks: [] } }] } };
        assert.deepEqual(encodeBlock(decodeBlock(block)), block);
        assert.throws(() => decodeBlock({ type: "group", data: { blocks: [{ type: "other" }] } }));
        """)
    }

    private func runRuntimeTest(package: ApiPackage, sources: [String: String] = [:], script: String) throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles() {
            try file.write(to: root)
        }
        for (path, source) in sources {
            let url = root.appendingPathComponent(path)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try source.write(to: url, atomically: true, encoding: .utf8)
        }
        try script.write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)
        try run(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try run(["run", "build"], in: root)
        try run(["exec", "--", "node", "test.mjs"], in: root)
    }
}
