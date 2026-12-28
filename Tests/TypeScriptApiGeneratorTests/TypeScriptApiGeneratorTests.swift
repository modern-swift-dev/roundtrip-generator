import Foundation
import GeneratorModels
import Testing
@testable import TypeScriptApiGenerator

@Suite(.serialized) struct TypeScriptApiGeneratorTests {
    @Test func `options expose package defaults`() {
        let options = TypeScriptGeneratorOptions()

        #expect(options.packageName == "generated-api")
        #expect(options.packageVersion == "1.0.0")
        #expect(options.sourceDirectory == "src/generated")
        #expect(options.generateRuntime)
        #expect(options.flavor == .plain)
        #expect(options.mapping(for: "PagedResults")?.typeScriptType == "PagedResults")
        #expect(options.overwritePolicy == .replaceManagedFiles)
    }

    @Test func `generated project includes package tsconfig runtime models and operations`() throws {
        let files = try TypeScriptApiPackageGenerator(package: testPackage()).generatedFiles()
        let paths = Set(files.map(\.relativePath))

        #expect(paths.contains("package.json"))
        #expect(paths.contains("tsconfig.json"))
        #expect(paths.contains("src/index.ts"))
        #expect(paths.contains("src/generated/index.ts"))
        #expect(paths.contains("src/generated/runtime.ts"))
        #expect(paths.contains("src/generated/models.ts"))
        #expect(paths.contains("src/generated/operations.ts"))
        #expect(!paths.contains("src/generated/tanstack-query.ts"))

        let packageJSON = try #require(files.first { $0.relativePath == "package.json" }?.contents)
        #expect(packageJSON.contains(#""x-generated": "Generated code. Do not edit. Generator: TypeScriptApiGenerator.""#))
        #expect(packageJSON.contains(#""build": "tsc -p tsconfig.json""#))
        #expect(!packageJSON.contains(#""@tanstack/react-query""#))

        let tsconfig = try #require(files.first { $0.relativePath == "tsconfig.json" }?.contents)
        #expect(tsconfig.hasPrefix("// Generated code. Do not edit."))
        #expect(tsconfig.contains(#""strict": true"#))
    }

    @Test func `tan stack query flavor generates options factories and dependencies`() throws {
        let createOperation = ApiOperation.post(
            name: "create",
            path: .relative("/users"),
            security: .unsecured,
            requestType: .none,
            responseType: .none,
        )
        let files = try TypeScriptApiPackageGenerator(
            package: testPackage(operations: nil).addingOperation(createOperation),
            options: TypeScriptGeneratorOptions(flavor: .tanStackQuery),
        )
        .generatedFiles()
        let paths = Set(files.map(\.relativePath))

        #expect(paths.contains("src/generated/tanstack-query.ts"))

        let packageJSON = try #require(files.first { $0.relativePath == "package.json" }?.contents)
        #expect(packageJSON.contains(#""peerDependencies": {"#))
        #expect(packageJSON.contains(#""@tanstack/react-query": "^5.0.0""#))

        let index = try #require(files.first { $0.relativePath == "src/generated/index.ts" }?.contents)
        #expect(index.contains(#"export * from "./tanstack-query.js";"#))

        let tanStack = try #require(files.first { $0.relativePath == "src/generated/tanstack-query.ts" }?.contents)
        #expect(tanStack.contains(#"import { mutationOptions, queryOptions } from "@tanstack/react-query";"#))
        #expect(tanStack.contains(#"AdminUsersGetRequest"#))
        #expect(tanStack.contains(#"export function adminUsersGetKey(request: AdminUsersGetRequest, keyPrefix: readonly unknown[] = [])"#))
        #expect(tanStack.contains(#"return [...keyPrefix, "AdminUsersApi", "get_", request] as const;"#))
        #expect(tanStack.contains(#"export function adminUsersGetQueryOptions(api: AdminUsersApi, request: AdminUsersGetRequest, keyPrefix: readonly unknown[] = [])"#))
        #expect(tanStack.contains(#"queryFn: ({ signal }) => api.get_(request, signal)"#))
        #expect(tanStack.contains(#"export function adminUsersCreateMutationOptions(api: AdminUsersApi, keyPrefix: readonly unknown[] = [])"#))
        #expect(tanStack.contains(#"mutationFn: (request: AdminUsersCreateRequest) => api.create(request)"#))
    }

    @Test func `generated type script contains models operations services and runtime`() throws {
        let files = try TypeScriptApiPackageGenerator(package: testPackage()).generatedFiles()
        let output = files.map(\.contents).joined(separator: "\n")

        #expect(output.contains("export interface User"))
        #expect(output.contains("displayName: string;"))
        #expect(output.contains("export function decodeUser"))
        #expect(output.contains("export interface AdminUsersGetRequest"))
        #expect(output.contains("id: number;"))
        #expect(output.contains("fields?: string[] | null | undefined;"))
        #expect(output.contains("export function buildAdminUsersGetRequest"))
        #expect(output.contains("export interface AdminUsersApi"))
        #expect(output.contains("export class AdminUsersApiService"))
        #expect(output.contains("export class AdminApiModule"))
        #expect(output.contains("export class ApiModules"))
        #expect(output.contains("export class ApiClient"))
        #expect(output.contains("this._client.execute(buildAdminUsersGetRequest(adaptedRequest), [200], (value) => ModelCodecs.decodeUser(value), signal)"))
    }

    @Test func `omittable model fields exclude null and preserve omission`() throws {
        let update = ApiTypeSchema.object(typeName: "UpdateFields", properties: [
            .string("name").omittable,
            .string("nullable_note", propertyName: "nullableNote").optional
        ])
        let files = try TypeScriptApiPackageGenerator(
            package: testPackage(response: update.asRef, references: [update]),
        ).generatedFiles()
        let models = try #require(files.first { $0.relativePath == "src/generated/models.ts" }?.contents)

        #expect(models.contains("name?: string | undefined;"))
        #expect(models.contains("nullableNote?: string | null | undefined;"))
        #expect(models.contains("name: object[\"name\"] === undefined ? undefined"))
        #expect(models.contains("if (value.name !== undefined)"))
        #expect(models.contains("if (value.name === null) throw"))
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_TYPESCRIPT_RUNTIME_TEST"] != nil))
    func `generated type script client enforces omittable fields at wire boundary`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let update = ApiTypeSchema.object(typeName: "UpdateFields", properties: [
            .string("name").omittable,
            .string("nullable_note", propertyName: "nullableNote").optional
        ])
        let files = try TypeScriptApiPackageGenerator(
            package: testPackage(response: update.asRef, references: [update]),
        ).generatedFiles()
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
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

        try runNpm(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try runNpm(["run", "build"], in: root)
        try runNpm(["exec", "--", "node", "test.mjs"], in: root)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_TYPESCRIPT_RUNTIME_TEST"] != nil))
    func `patched fields travel as their plain values`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let address = ApiTypeSchema.object(typeName: "Address", properties: [
            .string("zip_code", propertyName: "zipCode"),
            .date("moved_at", propertyName: "movedAt")
        ])
        let level = ApiTypeSchema.stringEnum(typeName: "Level", values: [(name: "topTier", rawName: "top-tier")])
        let rank = ApiTypeSchema.intEnum(typeName: "Rank", values: [(name: "first", rawValue: 1)])
        let resource = ApiRestResource(
            name: "Person",
            dataType: .object(typeName: "Person", properties: [
                .string("first_name", propertyName: "firstName"),
                .date("born_at", propertyName: "bornAt").optional,
                .url("home_page", propertyName: "homePage").omittable,
                .binary("avatar"),
                .ref("level", of: level),
                .ref("rank", of: rank),
                .ref("main_address", propertyName: "mainAddress", of: address),
                .arrayOfRef("addresses", of: address),
                .keyedByString("notes", valueType: .string(), valueOptional: true),
                .array("keys", of: .binary)
            ]),
            identifierProperty: .int64("id"),
            identifierPathParamType: .int64(),
            operationTypes: [.patch],
            references: [address, level, rank],
        )
        let package = ApiPackage(name: "Patching", targetDirUrl: root, modules: [
            ApiRestResourceGroup(name: "Admin", resources: [resource]).module()
        ])
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try TypeScriptApiPackageGenerator(package: package).generatedFiles() {
            try file.write(to: root)
        }
        try """
        import assert from "node:assert/strict";
        import { decodePatchedPerson, encodePatchedPerson } from "./dist/generated/models.js";

        const fields = ["firstName", "bornAt", "homePage", "avatar", "level", "rank", "mainAddress", "addresses", "notes", "keys"];
        const wireNames = ["first_name", "born_at", "home_page", "avatar", "level", "rank", "main_address", "addresses", "notes", "keys"];
        const all = (state) => Object.fromEntries(fields.map((field) => [field, state]));
        const unmodified = { state: "unmodified" };
        const deleted = { state: "modified", value: null };

        assert.deepEqual(encodePatchedPerson(all(unmodified)), {});
        assert.deepEqual(decodePatchedPerson({}), all(unmodified));

        const deletions = Object.fromEntries(wireNames.map((name) => [name, null]));
        assert.deepEqual(encodePatchedPerson(all(deleted)), deletions);
        assert.deepEqual(decodePatchedPerson(deletions), all(deleted));

        const movedAt = new Date("2026-01-02T03:04:05.000Z");
        const patch = Object.fromEntries(Object.entries({
            firstName: "Ada",
            bornAt: new Date("1815-12-10T00:00:00.000Z"),
            homePage: new URL("https://example.com/ada"),
            avatar: new Uint8Array([1, 2, 3]).buffer,
            level: "top-tier",
            rank: 1,
            mainAddress: { zipCode: "H2X", movedAt },
            addresses: [{ zipCode: "H3A", movedAt }],
            notes: { kept: "yes", cleared: null },
            keys: [new Uint8Array([255]).buffer]
        }).map(([field, value]) => [field, { state: "modified", value }]));
        const wire = {
            first_name: "Ada",
            born_at: "1815-12-10T00:00:00.000Z",
            home_page: "https://example.com/ada",
            avatar: "AQID",
            level: "top-tier",
            rank: 1,
            main_address: { zip_code: "H2X", moved_at: "2026-01-02T03:04:05.000Z" },
            addresses: [{ zip_code: "H3A", moved_at: "2026-01-02T03:04:05.000Z" }],
            notes: { kept: "yes", cleared: null },
            keys: ["/w=="]
        };
        assert.deepEqual(encodePatchedPerson(patch), wire);
        assert.deepEqual(decodePatchedPerson(JSON.parse(JSON.stringify(wire))), patch);
        // An optional field may also be left out, or be null to delete it.
        assert.deepEqual(encodePatchedPerson({ ...all(unmodified), bornAt: undefined }), {});
        assert.deepEqual(encodePatchedPerson({ ...all(unmodified), bornAt: null }), { born_at: null });
        """.write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)

        try runNpm(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try runNpm(["run", "build"], in: root)
        try runNpm(["exec", "--", "node", "test.mjs"], in: root)
    }

    @Test func `models reach runtime helpers through a namespace so model names cannot clash with them`() throws {
        let files = try runtimeNameClashFiles()
        let models = try #require(files.first { $0.relativePath == "src/generated/models.ts" }?.contents)
        let index = try #require(files.first { $0.relativePath == "src/generated/index.ts" }?.contents)

        #expect(models.contains("import * as runtime from \"./runtime.js\";"))
        #expect(!models.contains("import type {"))
        #expect(!models.contains("} from \"./runtime.js\";\n\nexport"))
        #expect(models.contains("export function decodeUrl("))
        #expect(models.contains("export function encodeJsonValue("))
        #expect(models.contains("export function checkJsonObject("))
        #expect(models.contains("runtime.checkJsonObject(value, path, {"))
        #expect(models.contains("runtime.decodeDate("))
        #expect(models.contains("runtime.encodeJsonValue("))
        #expect(index.contains("""
        export * from "./models.js";
        export * from "./operations.js";
        export {
            checkJsonObject,
            decodeUrl,
            encodeJsonValue
        } from "./models.js";
        """))
    }

    @Test func `each file imports only what it uses and types as types`() throws {
        let color = ApiTypeSchema.stringEnum(typeName: "Color", values: [(name: "red", rawName: "red")])
        let get = ApiOperation.get(name: "get", path: .relative("/color"), security: .unsecured, response: color.asRef)
        let files = try TypeScriptApiPackageGenerator(package: testPackage(operations: [get], references: [color])).generatedFiles()
        let models = try #require(files.first { $0.relativePath == "src/generated/models.ts" }?.contents)
        let operations = try #require(files.first { $0.relativePath == "src/generated/operations.ts" }?.contents)

        #expect(!models.contains("import "))
        #expect(operations.contains("""
        import type {
            ApiClient,
            ApiOperationResult,
            ApiRequest
        } from "./runtime.js";
        import type * as Models from "./models.js";
        import * as ModelCodecs from "./models.js";
        """))
    }

    @Test func `a model named like a generated operation type is rejected instead of making the index ambiguous`() {
        let request = ApiTypeSchema.object(typeName: "AdminUsersGetRequest", properties: [.string("id")])

        #expect(throws: TypeScriptGeneratorError.ambiguousExports(names: ["AdminUsersGetRequest"], files: ["models.ts", "operations.ts"])) {
            try TypeScriptApiPackageGenerator(package: testPackage(response: request.asRef, references: [request])).generatedFiles()
        }
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_TYPESCRIPT_RUNTIME_TEST"] != nil))
    func `generated type script client compiles models named like runtime helpers`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try runtimeNameClashFiles() {
            try file.write(to: root)
        }
        try """
        import assert from "node:assert/strict";
        import { checkJsonObject, decodeJsonValue, encodeJsonValue } from "./dist/generated/models.js";

        const wire = { inner: { url: { href: "https://example.com" }, count: 1 }, at: "2026-01-02T03:04:05.000Z" };
        const value = decodeJsonValue(wire);
        assert.equal(value.inner.url.href, "https://example.com");
        assert.deepEqual(encodeJsonValue(value), wire);
        checkJsonObject(wire.inner, "$");
        assert.throws(() => checkJsonObject({ url: { href: "x" } }, "$"));
        """.write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)

        try runNpm(["install", "--ignore-scripts", "--package-lock=false"], in: root)
        try runNpm(["run", "build"], in: root)
        try runNpm(["exec", "--", "node", "test.mjs"], in: root)
    }

    /// A client whose models share names with runtime helpers: `decodeUrl`, `checkJsonObject` and `encodeJsonValue`.
    private func runtimeNameClashFiles() throws -> [TypeScriptGeneratedTextFile] {
        let url = ApiTypeSchema.object(typeName: "Url", properties: [.string("href")])
        let jsonObject = ApiTypeSchema.object(typeName: "JsonObject", properties: [.ref("url", of: url), .int("count")])
        let jsonValue = ApiTypeSchema.object(typeName: "JsonValue", properties: [.ref("inner", of: jsonObject), .date("at")])
        let read = ApiOperation.get(name: "read", path: .relative("/values"), security: .unsecured, response: jsonValue.asRef)
        let watch = ApiOperation.get(
            name: "watch",
            path: .relative("/values/live"),
            security: .unsecured,
            events: .eventStream(events: [ApiStreamEvent("changed", jsonObject.asRef)]),
        )
        return try TypeScriptApiPackageGenerator(
            package: testPackage(operations: [read, watch], references: [jsonValue, jsonObject, url]),
        ).generatedFiles()
    }

    @Test func `generated type script uses swift defaults for optional bool and dynamic garbage`() throws {
        let payload = ApiTypeSchema.object(typeName: "Payload", properties: [.string("value")])
        let dynamic = ApiTypeSchema.dynamicObject(
            typeName: "EventEnvelope",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "payload",
            alternateObjectDataPropertyName: "data",
            objectTypes: [
                (objectTypeName: "Message", objectTypeRawName: "message", objectType: payload.asRef)
            ],
            supportGarbage: true,
            extraProperties: [.bool("visible", required: false)],
        )
        let operation = ApiOperation.get(
            name: "read",
            path: .relative("/events"),
            security: .unsecured,
            parameters: [.query("enabled", .bool(false)).optional],
            response: dynamic.asRef,
        )
        let files = try TypeScriptApiPackageGenerator(
            package: testPackage(operations: [operation], references: [dynamic, payload]),
        )
        .generatedFiles()
        let output = files.map(\.contents).joined(separator: "\n")

        #expect(output.contains("enabled?: boolean | null | undefined;"))
        #expect(output.contains("appendQueryParameter(queryParameters, \"enabled\", (request.enabled ?? false));"))
        #expect(output.contains("export type EventEnvelope"))
        #expect(output.contains("{ objectType: \"__garbage__\"; rawValue: unknown }"))
        #expect(output.contains("const objectType = object[\"kind\"];"))
        #expect(output.contains("payload: decodePayload((object[\"payload\"] ?? object[\"data\"])),"))
    }

    @Test func `generated type script decodes array and dictionary responses`() throws {
        let payload = ApiTypeSchema.object(typeName: "Payload", properties: [.date("created_at", propertyName: "createdAt")])
        let listOperation = ApiOperation.get(
            name: "list",
            path: .relative("/payloads"),
            security: .unsecured,
            response: .array(payload.asRef),
        )
        let dictionaryOperation = ApiOperation.get(
            name: "dictionary",
            path: .relative("/payloads/by-key"),
            security: .unsecured,
            response: .keyedByString(payload.asRef, isOptional: true),
        )
        let files = try TypeScriptApiPackageGenerator(
            package: testPackage(operations: [listOperation, dictionaryOperation], references: [payload]),
        )
        .generatedFiles()
        let operations = try #require(files.first { $0.relativePath == "src/generated/operations.ts" }?.contents)

        #expect(operations.contains("((value ?? []) as unknown[]).map((item) => ModelCodecs.decodePayload(item))"))
        #expect(operations.contains("[key, item == null ? null : ModelCodecs.decodePayload(item)]"))
    }

    @Test func `mapped type imports are emitted`() throws {
        let external = ApiTypeSchema.reference(typeName: "ExternalThing", strict: false)
        let files = try TypeScriptApiPackageGenerator(
            package: testPackage(response: external),
            options: TypeScriptGeneratorOptions(
                typeMappings: TypeScriptTypeMapping.defaultMappings + [
                    .init(apiTypeName: "ExternalThing", typeScriptType: "ExternalThing", imports: ["import type { ExternalThing } from \"external-lib\";"])
                ],
            ),
        )
        .generatedFiles()
        let models = try #require(files.first { $0.relativePath == "src/generated/models.ts" }?.contents)
        let operations = try #require(files.first { $0.relativePath == "src/generated/operations.ts" }?.contents)

        #expect(!models.contains("external-lib"))
        #expect(operations.contains("import type { ExternalThing } from \"external-lib\";"))
    }

    @Test func `shared schema graph generates each declaration once`() throws {
        var type = ApiTypeSchema.object(typeName: "SharedLeaf", properties: [.string("value")])
        var types = [type]
        for depth in 0 ..< 24 {
            type = .object(typeName: "SharedNode\(depth)", properties: [
                .init(rawName: "left", propertyName: "left", dataType: type.asRef),
                .init(rawName: "right", propertyName: "right", dataType: type.asRef)
            ])
            types.append(type)
        }
        let files = try TypeScriptApiPackageGenerator(
            package: testPackage(response: type.asRef, references: types),
        ).generatedFiles()
        let models = try #require(files.first { $0.relativePath == "src/generated/models.ts" }?.contents)
        #expect(models.components(separatedBy: "export interface ").count - 1 == 25)
        #expect(models.contains("export interface SharedLeaf"))
        #expect(models.contains("export interface SharedNode23"))
    }

    @Test func `referenced declarations are generated once`() throws {
        let child = ApiTypeSchema.object(typeName: "Child", properties: [.string("value")])
        let parent = ApiTypeSchema.object(typeName: "Parent", properties: [
            .init(rawName: "child", propertyName: "child", dataType: child.asRef)
        ])
        let files = try TypeScriptApiPackageGenerator(
            package: testPackage(operations: [], references: [parent, child]),
        ).generatedFiles()
        let models = try #require(files.first { $0.relativePath == "src/generated/models.ts" }?.contents)
        #expect(models.contains("export interface Parent"))
        #expect(models.components(separatedBy: "export interface Child").count == 2)
    }

    @Test func `duplicate generated type script operation names fail validation`() {
        let operations = [
            ApiOperation.get(name: "read-user", path: .relative("/one"), security: .unsecured),
            ApiOperation.get(name: "read_user", path: .relative("/two"), security: .unsecured)
        ]

        #expect(throws: ApiValidationError.failed("Operation Admin.Users.ReadUser is declared more than once")) {
            try TypeScriptApiPackageGenerator(package: testPackage(operations: operations, references: [])).generatedFiles()
        }
    }

    @Test(arguments: [
        (["Admin.User.GroupsList", "Admin.UserGroups.List"], "Operations Admin.User.GroupsList and Admin.UserGroups.List"),
        (["Admin.UserGroups.List", "AdminUser.Groups.List"], "Operations Admin.UserGroups.List and AdminUser.Groups.List"),
        (["Admin.UserGroups.List", "AdminUser.Groups.Get"], "Services Admin.UserGroups and AdminUser.Groups")
    ])
    func `names that clash across services or modules fail validation`(paths: [String], clash: String) {
        let modules = Dictionary(grouping: paths.map { $0.split(separator: ".").map(String.init) }) { $0[0] }
            .sorted { $0.key < $1.key }
            .map { module, operations in
                ApiModule(name: module, definitions: operations.map { path in
                    ApiService(name: path[1], operations: [.get(name: path[2], path: .relative("/\(path[1])"), security: .unsecured)])
                })
            }
        let package = ApiPackage(name: "Example", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: modules)

        #expect(throws: TypeScriptGeneratorError.invalidPackage(reason: "\(clash) generate the same TypeScript names; rename one of them")) {
            try TypeScriptApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test(arguments: ["", "/models.ts", "../models.ts", "src/../models.ts"])
    func `generated text file rejects invalid paths without writing`(path: String) {
        #expect(throws: TypeScriptGeneratedTextFileError.invalidRelativePath(path)) {
            try TypeScriptGeneratedTextFile(relativePath: path, contents: "")
                .validatedPathComponents()
        }
    }

    @Test func `generated text file validates nested path without writing`() throws {
        let file = TypeScriptGeneratedTextFile(relativePath: "src/generated/models.ts", contents: "")
        #expect(try file.validatedPathComponents() == ["src", "generated", "models.ts"])
    }

    @Test func `generated text file refuses to overwrite user owned files`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        try "user".write(to: root.appendingPathComponent("package.json"), atomically: true, encoding: .utf8)

        #expect(throws: TypeScriptGeneratedTextFileError.refusingToOverwriteUserFile("package.json")) {
            try TypeScriptGeneratedTextFile(relativePath: "package.json", contents: "{}")
                .write(to: root, overwritePolicy: .replaceManagedFiles)
        }
    }

    @Test func `unresolved external type requires mapping`() {
        let external = ApiTypeSchema.reference(typeName: "ExternalThing", strict: false)

        #expect(throws: TypeScriptGeneratorError.unresolvedExternalType("ExternalThing")) {
            try TypeScriptApiPackageGenerator(package: testPackage(response: external)).generatedFiles()
        }
    }

    @Test(arguments: [
        (ApiParameter.DataType.int64(.max), "9223372036854775807"),
        (.int(-9_007_199_254_740_992), "-9007199254740992"),
        (.uint64Array([1, .max]), "18446744073709551615"),
        (.intEnumValue(type: .intEnum(typeName: "Level", values: [(name: "max", rawValue: .max)]), defaultValue: .max), "9223372036854775807")
    ]) func `a default that a number would round is refused`(dataType: ApiParameter.DataType, value: String) {
        #expect(throws: TypeScriptGeneratorError.inexactDefault(operationName: "List", parameterName: "page_size", value: value)) {
            try TypeScriptApiPackageGenerator(package: testPackage(operations: [list(defaultingTo: dataType)])).generatedFiles()
        }
    }

    @Test func `the largest exact defaults are kept`() throws {
        let operation = list(defaultingTo: .int64Array([-9_007_199_254_740_991, 9_007_199_254_740_991]))
        let files = try TypeScriptApiPackageGenerator(package: testPackage(operations: [operation])).generatedFiles()
        #expect(files.contains { $0.contents.contains("[-9007199254740991, 9007199254740991]") })
    }

    private func list(defaultingTo dataType: ApiParameter.DataType) -> ApiOperation {
        .get(name: "list", path: .relative("/items"), parameters: [.query("page_size", dataType).optional], response: .string())
    }

    private func testPackage(
        response: ApiTypeSchema? = nil,
        operations: [ApiOperation]? = nil,
        references: [ApiTypeSchema]? = nil,
    ) -> ApiPackage {
        let user = ApiTypeSchema.object(
            typeName: "User",
            properties: [
                .string("display_name", propertyName: "displayName"),
                .int64("id")
            ],
            protocols: ["Identifiable"],
        )
        let operation = ApiOperation.get(
            name: "get",
            path: .relative("/users/{id}"),
            security: .optional,
            parameters: [
                .path("id", .int64()),
                .query("fields", .stringArray()).optional
            ],
            response: response ?? user.asRef,
        )
        return ApiPackage(
            name: "Test",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Users", operations: operations ?? [operation], references: references ?? [user])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )
    }

    private func runNpm(_ arguments: [String], in directory: URL) throws {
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
            let message = String(data: output.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
            throw NSError(domain: "TypeScriptApiGeneratorTests", code: Int(process.terminationStatus), userInfo: [NSLocalizedDescriptionKey: message])
        }
    }
}

private extension ApiPackage {
    func addingOperation(_ operation: ApiOperation) -> ApiPackage {
        ApiPackage(
            name: name,
            targetDirUrl: targetDirUrl,
            modules: modules.map { module in
                ApiModule(
                    name: module.name,
                    definitions: module.definitions.map { definition in
                        ApiService(
                            name: definition.name,
                            operations: definition.operations + [operation],
                            references: definition.referencedTypes,
                        )
                    },
                    references: module.references,
                )
            },
            referencedModules: referencedModules,
            references: references,
            commonReferences: commonReferences,
            imports: imports,
            generateApiModules: generateApiModules,
        )
    }
}
