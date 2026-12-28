import Foundation
import GeneratorModels
@testable import OpenApiYamlGenerator
import Testing

@Suite(.serialized) struct OpenApiYamlGeneratorTests {
    @Test func `shared reference graphs register each schema once`() throws {
        let depth = 24
        var model = ApiTypeSchema.object(typeName: "Leaf", properties: [.string("value")])
        var models = [model]
        for level in 0 ..< depth {
            model = .object(typeName: "Level\(level)", properties: [
                ApiModelProperty(rawName: "left", propertyName: "left", dataType: model.asRef),
                ApiModelProperty(rawName: "right", propertyName: "right", dataType: model.asRef)
            ])
            models.append(model)
        }
        let package = ApiPackage(
            name: "Shared", targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [], referencedModules: [], references: models,
            commonReferences: [], imports: [],
        )
        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents
        #expect(yaml.split(separator: "\n").filter { $0 == "      type: \"object\"" }.count == depth + 1)
        #expect(yaml.components(separatedBy: "#/components/schemas/Leaf").count - 1 == 2)
        #expect(yaml.contains("    \"Leaf\":"))
    }

    @Test func `deeply nested models register each schema`() throws {
        // A single chain previously traversed each subtree twice at every level.
        let depth = 18
        var model = ApiTypeSchema.object(typeName: "Leaf", properties: [.string("value")])
        for level in 0 ..< depth {
            model = .object(typeName: "Level\(level)", properties: [
                ApiModelProperty(rawName: "child", propertyName: "child", dataType: model)
            ])
        }
        let package = ApiPackage(
            name: "Nested", targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [], referencedModules: [], references: [model],
            commonReferences: [], imports: [],
        )
        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents
        #expect(yaml.split(separator: "\n").filter { $0 == "      type: \"object\"" }.count == depth + 1)
        #expect(yaml.contains("    \"Leaf\":"))
        for level in 0 ..< depth {
            #expect(yaml.contains("    \"Level\(level)\":"))
        }
    }

    @Test func `generated yaml contains paths schemas bodies and security`() throws {
        let files = try OpenApiYamlPackageGenerator(package: testPackage()).generatedFiles()
        let file = try #require(files.first)
        let yaml = file.contents

        #expect(file.relativePath == "openapi.yaml")
        #expect(yaml.hasPrefix("# Generated code. Do not edit."))
        #expect(yaml.contains("openapi: 3.2.0\n"))
        #expect(yaml.contains("""
        info:
          title: "Test"
          version: "1.0.0"
        """))
        #expect(yaml.contains(#""/users/{id}":"#))
        #expect(yaml.contains("operationId: \"AdminUsersGetUser\""))
        #expect(yaml.components(separatedBy: "\"Authorization\"").count == 2)
        #expect(yaml.contains("apiKey: []"))
        #expect(yaml.contains(#""200":"#))
        #expect(yaml.contains("$ref: \"#/components/schemas/User\""))
        #expect(yaml
            .contains(
                "\"User\":\n      type: \"object\"\n      properties:\n        \"id\":\n          type: \"integer\"\n          format: \"int64\"\n        \"display_name\":\n          type: \"string\"\n      required:\n        - \"id\"\n        - \"display_name\"",
            ))
    }

    @Test func `optional model properties accept explicit null in OpenAPI 3.1`() throws {
        let profile = ApiTypeSchema.object(typeName: "Profile", properties: [
            .string("name").optional
        ])
        let package = ApiPackage(name: "Optional", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [], references: [profile])

        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents

        #expect(yaml.contains("\"name\":\n          anyOf:\n            -\n              type: \"string\"\n            -\n              type: \"null\""))
        #expect(!yaml.contains("nullable:"))
        #expect(!yaml.contains("required:\n        - \"name\""))
    }

    @Test func `omittable model properties are not nullable`() throws {
        let profile = ApiTypeSchema.object(typeName: "Profile", properties: [
            .string("name").omittable,
            .string("nickname").optional
        ])
        let package = ApiPackage(name: "Omittable", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [], references: [profile])

        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents

        #expect(yaml
            .contains("\"name\":\n          type: \"string\"\n        \"nickname\":\n          anyOf:\n            -\n              type: \"string\"\n            -\n              type: \"null\""))
        #expect(!yaml.contains("required:\n        - \"name\""))
    }

    @Test func `patchable fields document their underlying wire values`() throws {
        let coordinates = ApiTypeSchema.object(typeName: "Coordinates", properties: [.double("lat")])
        let profile = ApiTypeSchema.object(typeName: "ProfilePatch", properties: [
            .init(rawName: "name", propertyName: "name", dataType: .genericReference(typeName: "PatchableValue", genericTypes: [.string()]), required: false),
            .init(rawName: "coordinates", propertyName: "coordinates", dataType: .genericReference(typeName: "PatchableValue", genericTypes: [coordinates.asRef]), required: false),
            .init(rawName: "tags", propertyName: "tags", dataType: .genericReference(typeName: "PatchableValue", genericTypes: [.array(.string())]), required: false)
        ])
        let package = ApiPackage(name: "Patch", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [], references: [profile, coordinates])

        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents

        #expect(yaml.contains("\"name\":\n          anyOf:\n            -\n              type: \"string\"\n            -\n              type: \"null\""))
        #expect(yaml.contains("\"coordinates\":\n          anyOf:\n            -\n              $ref: \"#/components/schemas/Coordinates\"\n            -\n              type: \"null\""))
        #expect(yaml.contains("\"tags\":\n          anyOf:\n            -\n              type: \"array\""))
        #expect(!yaml.contains("\"PatchableValueValue\":"))
        #expect(!yaml.contains("\"PatchableValueCoordinates\":"))
    }

    private func yaml(references: [ApiTypeSchema], title: String? = nil) throws -> String {
        let package = ApiPackage(name: "Values", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [], references: references)
        return try OpenApiYamlPackageGenerator(package: package, options: .init(title: title)).generatedFile().contents
    }

    @Test func `patchable fields accept null and are never required`() throws {
        let yaml = try yaml(references: [.object(typeName: "Patch", properties: [
            .init(rawName: "name", propertyName: "name", dataType: .string().asPatchable)
        ])])

        #expect(yaml.contains("\"name\":\n          anyOf:\n            -\n              type: \"string\"\n            -\n              type: \"null\""))
        #expect(!yaml.contains("required:"))
    }

    @Test func `patches document the rules of their properties`() throws {
        let resource = ApiRestResource(dataType: .object("Consent") {
            ApiModelProperty.string("nickname").omittable
            ApiModelProperty.boolLiteral("accepted", value: true)
            ApiModelProperty.boolLiteral("declined", value: false, required: false)
        })

        let yaml = try yaml(references: [resource.patchableDatatype])

        #expect(yaml.contains("\"nickname\":\n          type: \"string\"\n        \"accepted\":"))
        #expect(yaml.contains("\"accepted\":\n          type: \"boolean\"\n          enum:\n            - true\n        \"declined\":"))
        #expect(yaml
            .contains(
                "\"declined\":\n          anyOf:\n            -\n              type: \"boolean\"\n              enum:\n                - false\n            -\n              type: \"null\""
            ))
    }

    @Test(arguments: [
        ApiTypeSchema.int(5), .int8(5), .int16(5), .int32(5), .int64(5), .uint(5), .uint8(5), .uint16(5), .uint32(5), .uint64(5)
    ]) func `integer defaults are numbers`(dataType: ApiTypeSchema) throws {
        let yaml = try yaml(references: [.object(typeName: "Counter", properties: [.init(rawName: "count", propertyName: "count", dataType: dataType)])])

        #expect(yaml.contains("default: 5\n"))
    }

    @Test(arguments: [
        (ApiTypeSchema.int8(), "int8", ["minimum: -128", "maximum: 127"]),
        (.int16(), "int16", ["minimum: -32768", "maximum: 32767"]),
        (.int32(), "int32", ["minimum: -2147483648", "maximum: 2147483647"]),
        (.int64(), "int64", []),
        (.int(), "int64", []),
        (.uint8(), "uint8", ["minimum: 0", "maximum: 255"]),
        (.uint16(), "uint16", ["minimum: 0", "maximum: 65535"]),
        (.uint32(), "uint32", ["minimum: 0", "maximum: 4294967295"]),
        (.uint64(), "uint64", ["minimum: 0"]),
        (.uint(), "uint64", ["minimum: 0"])
    ]) func `integers have their format and range`(dataType: ApiTypeSchema, format: String, range: [String]) throws {
        let yaml = try yaml(references: [.object(typeName: "Counter", properties: [.init(rawName: "count", propertyName: "count", dataType: dataType)])])

        let lines = ["\"count\":", "  type: \"integer\"", "  format: \"\(format)\""] + range.map { "  \($0)" }
        #expect(yaml.contains(lines.joined(separator: "\n        ") + "\n      required:"))
    }

    @Test func `the default of an enum is the value in JSON, on the property`() throws {
        let mode = ApiTypeSchema.stringEnum(typeName: "Mode", values: [(name: "fast", rawName: "FAST_MODE")], initialValue: "fast")
        let yaml = try yaml(references: [mode, .object(typeName: "Job", properties: [.ref("mode", of: mode)])])

        #expect(yaml.components(separatedBy: "default:").count == 2)
        #expect(yaml.contains("\"mode\":\n          $ref: \"#/components/schemas/Mode\"\n          default: \"FAST_MODE\""))
    }

    @Test func `patch bodies have no defaults`() throws {
        let mode = ApiTypeSchema.stringEnum(typeName: "Mode", values: [(name: "fast", rawName: "fast")], initialValue: "fast")
        let patch = ApiTypeSchema.object(typeName: "JobPatch", properties: [
            .init(rawName: "retries", propertyName: "retries", dataType: ApiTypeSchema.int(3).asPatchable),
            .init(rawName: "mode", propertyName: "mode", dataType: mode.asRef.asPatchable),
            .bool("enabled").omittable
        ])
        let yaml = try OpenApiYamlPackageGenerator(package: package(operations: [
            .patch(name: "patch", path: .relative("/jobs"), security: .unsecured, request: patch.asRef),
            .patch(name: "patchInline", path: .relative("/inline"), security: .unsecured, request: .object(typeName: "InlinePatch", properties: [.bool("enabled").omittable]))
        ], references: [mode, patch])).generatedFile().contents

        #expect(yaml.contains("\"JobPatch\":"))
        #expect(!yaml.contains("default:"))
    }

    @Test func `pages and localized values document their contents`() throws {
        let user = ApiTypeSchema.object(typeName: "User", properties: [.string("name")])
        func generic(_ typeName: String, _ type: ApiTypeSchema) -> ApiTypeSchema {
            .genericReference(typeName: typeName, genericTypes: [type])
        }
        let yaml = try OpenApiYamlPackageGenerator(package: package(operations: [
            .get(name: "users", path: .relative("/users"), response: generic("PagedResults", user.asRef)),
            .get(name: "names", path: .relative("/names"), response: generic("PagedResults", .string())),
            .get(name: "counts", path: .relative("/counts"), response: generic("PagedResults", .int())),
            .get(name: "title", path: .relative("/title"), response: generic("LocalizedData", .array(user.asRef)))
        ], references: [user])).generatedFile().contents

        #expect(yaml.contains("""
            "PagedResultsUser":
              type: "object"
              properties:
                results:
                  type: "array"
                  items:
                    $ref: "#/components/schemas/User"
                next:
                  anyOf:
                    -
                      type: "string"
                    -
                      type: "null"
                count:
                  anyOf:
                    -
                      type: "integer"
                      minimum: 0
                    -
                      type: "null"
              required:
                - "results"
        """))
        #expect(yaml.contains("    \"PagedResultsString\":\n"))
        #expect(yaml.contains("    \"PagedResultsInt\":\n"))
        #expect(yaml.contains("""
            "LocalizedDataUserList":
              type: "object"
              properties:
                values:
                  type: "object"
                  additionalProperties:
                    type: "array"
                    items:
                      $ref: "#/components/schemas/User"
              required:
                - "values"
        """))
    }

    @Test func `each variant of a dynamic object is a component`() throws {
        let circle = ApiTypeSchema.object(typeName: "Circle", properties: [.double("radius")])
        func shape(_ typeName: String, data: String) -> ApiTypeSchema {
            .dynamicObject(
                typeName: typeName,
                objectTypePropertyName: "kind",
                objectDataPropertyName: data,
                objectTypes: [(objectTypeName: "round", objectTypeRawName: "ROUND", objectType: circle.asRef)],
                extraProperties: [.string("color")],
            )
        }
        let yaml = try yaml(references: [circle, shape("Shape", data: "size"), shape("MergedShape", data: "__self__")])

        #expect(yaml.contains("""
            "Shape":
              oneOf:
                -
                  $ref: "#/components/schemas/ShapeRoundVariant"
              discriminator:
                propertyName: "kind"
                mapping:
                  "ROUND": "#/components/schemas/ShapeRoundVariant"
              x-supports-unknown-values: true
            "ShapeRoundVariant":
              type: "object"
              properties:
                "kind":
                  type: "string"
                  const: "ROUND"
                "size":
                  $ref: "#/components/schemas/Circle"
                "color":
                  type: "string"
              required:
                - "kind"
                - "size"
                - "color"
        """))
        #expect(yaml.contains("""
            "MergedShapeRoundVariant":
              allOf:
                -
                  $ref: "#/components/schemas/Circle"
                -
                  type: "object"
                  properties:
                    "kind":
                      type: "string"
                      const: "ROUND"
                    "color":
                      type: "string"
                  required:
                    - "kind"
                    - "color"
        """))
        #expect(!yaml.contains("__self__"))
    }

    @Test func `binary model fields are base64 strings`() throws {
        let yaml = try yaml(references: [.object(typeName: "Attachment", properties: [.init(rawName: "bytes", propertyName: "bytes", dataType: .binary)])])

        #expect(yaml.contains("\"bytes\":\n          type: \"string\"\n          contentEncoding: \"base64\""))
    }

    @Test func `extra properties of dynamic objects follow the rules of model properties`() throws {
        let yaml = try yaml(references: [.dynamicObject(
            typeName: "Notice",
            objectTypePropertyName: "type",
            objectDataPropertyName: "data",
            objectTypes: [(objectTypeName: "Text", objectTypeRawName: "text", objectType: .string())],
            extraProperties: [.string("note").optional, .string("secret").unpublished, .string("id")],
        )])

        #expect(yaml.contains("\"note\":\n          anyOf:"))
        #expect(!yaml.contains("secret"))
        #expect(yaml.contains("- \"data\"\n        - \"id\""))
    }

    @Test func `strings escape line breaks and control characters`() throws {
        let yaml = try yaml(references: [], title: "One\nTwo\t\u{0}\u{2028}\"\\é")

        #expect(yaml.contains(#"title: "One\nTwo\t\u0000\u2028\"\\é""#))
    }

    @Test func `optional dictionary values accept explicit null`() throws {
        let requirements = ApiTypeSchema.object(typeName: "Requirements", properties: [
            .keyedByString("answers", valueType: .string(), valueOptional: true)
        ])
        let package = ApiPackage(name: "OptionalValues", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [], references: [requirements])

        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents

        #expect(yaml.contains("additionalProperties:\n            anyOf:\n              -\n                type: \"string\"\n              -\n                type: \"null\""))
    }

    @Test func `times without a time zone are documented as local times`() throws {
        let alarm = ApiTypeSchema.object(typeName: "Alarm", properties: [.time("rings_at")])
        let operation = ApiOperation.get(
            name: "next", path: .relative("/alarms"), security: .unsecured,
            parameters: [.query("after", .time)], response: alarm.asRef,
        )
        let package = ApiPackage(
            name: "Alarms", targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [ApiModule(name: "Clock", definitions: [ApiService(name: "Alarms", operations: [operation], references: [alarm])])],
            referencedModules: [], references: [], commonReferences: [], imports: [],
        )
        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents

        #expect(yaml.contains("""
                "rings_at":
                  type: "string"
                  format: "time-local"
        """))
        #expect(yaml.contains("""
                  name: "after"
                  in: "query"
                  required: true
                  schema:
                    type: "string"
                    format: "time-local"
        """))
        #expect(!yaml.contains(#"format: "time""#))
    }

    @Test func `generated yaml excludes runtime paths and includes multipart binary cookie and external references`() throws {
        let receipt = ApiTypeSchema.object(typeName: "Receipt", properties: [
            .string("state")
        ])
        let operation = ApiOperation.post(
            name: "upload",
            path: .relative("/uploads"),
            security: .optional,
            parameters: [
                .cookie("session_id", .string(), propertyName: "sessionId").optional
            ],
            requestType: .multiPart(["file", "metadata"]),
            responseType: .binary(mimeType: "application/zip"),
            acceptableStatuses: [200, 202],
            extraImports: [],
        )
        let runtime = ApiOperation.get(
            name: "follow",
            path: .runtime,
            security: .unsecured,
            response: .genericReference(typeName: "PagedResults", genericTypes: [receipt.asRef]),
        )
        let package = ApiPackage(
            name: "Runtime",
            targetDirUrl: URL(fileURLWithPath: "/tmp/openapi"),
            modules: [
                ApiModule(name: "Files", definitions: [
                    ApiService(name: "Uploads", operations: [operation, runtime], references: [receipt])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )

        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents

        #expect(!yaml.contains(#""/_runtime/{runtimeUrl}":"#))
        #expect(!yaml.contains("x-runtime-url: true"))
        #expect(yaml.contains("multipart/form-data:"))
        #expect(yaml.contains("\"file\":\n                  type: \"string\"\n                  format: \"binary\""))
        #expect(yaml.contains("\"application/zip\":"))
        #expect(yaml.contains("in: \"cookie\""))
        #expect(yaml.contains("- {}"))
    }

    @Test func `generated yaml declares image body only for 200 and Location only for bodyless 302`() throws {
        let operation = ApiOperation(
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
            name: "Receipts",
            targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [ApiModule(name: "Files", definitions: [ApiService(name: "Receipts", operations: [operation])])],
        )

        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents
        let response200 = try #require(yaml.components(separatedBy: "\"200\":").dropFirst().first?.components(separatedBy: "\"302\":").first)
        let response302 = try #require(yaml.components(separatedBy: "\"302\":").dropFirst().first)
        #expect(response200.contains("image/png"))
        #expect(!response302.contains("image/png"))
        #expect(!response302.contains("content:"))
        #expect(response302.contains("headers:"))
        #expect(response302.contains("\"Location\":"))
        #expect(response302.contains("required: true"))
    }

    @Test func `generated yaml does not declare redirected client storage response`() throws {
        let operation = ApiOperation(
            name: "image",
            method: .get,
            path: .relative("/images/{id}"),
            security: .unsecured,
            parameters: [.path("id", .int())],
            request: .none,
            response: .binary(mimeType: "image/jpeg"),
            acceptableStatuses: [302],
            extraImports: [],
        )
        .withSuccessResponse(status: 302, response: .none, requiredHeaders: ["Location"])
        .withClientOnlyAcceptableStatuses([200])
        let package = ApiPackage(
            name: "Images",
            targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [ApiModule(name: "Files", definitions: [ApiService(name: "Images", operations: [operation])])],
        )

        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents
        #expect(yaml.contains("\"302\":"))
        #expect(yaml.contains("\"Location\":"))
        #expect(!yaml.contains("\"200\":"))
    }

    @Test func `generated yaml declares repeatable receipts while leaving single multipart parts binary`() throws {
        let operation = ApiOperation.postMultipart(
            name: "upload",
            path: .relative("/receipts"),
            security: .unsecured,
            multiParts: ["receipts", "metadata"],
        ).withRepeatedMultipartParts(["receipts"])
        let package = ApiPackage(
            name: "Receipts",
            targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [ApiModule(name: "Files", definitions: [ApiService(name: "Receipts", operations: [operation])])],
        )

        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents
        let receipts = try #require(yaml.components(separatedBy: "\"receipts\":\n").dropFirst().first?.components(separatedBy: "\"metadata\":\n").first)
        #expect(receipts.contains("type: \"array\""))
        #expect(receipts.contains("items:"))
        #expect(receipts.contains("format: \"binary\""))
        let metadata = try #require(yaml.components(separatedBy: "\"metadata\":\n").dropFirst().first)
        #expect(metadata.contains("type: \"string\""))
    }

    @Test func `generated yaml leaves optional repeated files out of required multipart parts`() throws {
        let operation = ApiOperation.postMultipart(
            name: "feedback",
            path: .relative("/feedback"),
            security: .unsecured,
            multiParts: ["answers", "files"],
        ).withRepeatedMultipartParts(["files"])
            .withOptionalMultipartParts(["files"])
            .withTextMultipartParts(["answers"])
            .withMaxMultipartParts(["files": 5])
        let package = ApiPackage(
            name: "Feedback",
            targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [ApiModule(name: "Feedback", definitions: [ApiService(name: "Feedback", operations: [operation])])],
        )

        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents
        let required = try #require(yaml.components(separatedBy: "required:\n").dropFirst().first?.components(separatedBy: "responses:").first)
        #expect(required.contains("- \"answers\""))
        #expect(!required.contains("- \"files\""))
        let files = try #require(yaml.components(separatedBy: "\"files\":\n").dropFirst().first?.components(separatedBy: "required:\n").first)
        #expect(files.contains("type: \"array\""))
        #expect(files.contains("maxItems: 5"))
        let answers = try #require(yaml.components(separatedBy: "\"answers\":\n").dropFirst().first?.components(separatedBy: "\"files\":\n").first)
        #expect(answers.contains("type: \"string\""))
        #expect(!answers.contains("format: \"binary\""))
    }

    @Test func `generated yaml documents declared public errors and excludes client only paths`() throws {
        let success = ApiTypeSchema.object(typeName: "Success", properties: [.string("value")])
        let failure = ApiTypeSchema.object(typeName: "Failure", properties: [.string("code")])
        let operation = ApiOperation.get(
            name: "read",
            path: .relative("/records"),
            security: .unsecured,
            response: success.asRef,
            publicErrors: [.init(status: 409, response: .json(failure.asRef))],
        )
        let clientOnly = ApiOperation.get(
            name: "receipt",
            path: .absolute("https://example.com/receipt"),
            security: .unsecured,
            response: success.asRef,
        )
        let package = ApiPackage(
            name: "Errors",
            targetDirUrl: URL(fileURLWithPath: "/tmp/openapi"),
            modules: [ApiModule(name: "Records", definitions: [ApiService(name: "Records", operations: [operation, clientOnly], references: [success, failure])])],
        )

        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents

        #expect(yaml.contains(#""409":"#))
        #expect(yaml.contains("#/components/schemas/Failure"))
        #expect(!yaml.contains("example.com/receipt"))
        #expect(!yaml.contains("/_runtime/"))
    }

    @Test func `generated yaml preserves boolean literal constraints`() throws {
        let failure = ApiTypeSchema.object(typeName: "Failure", properties: [.boolLiteral("success", value: false)])
        let operation = ApiOperation.get(
            name: "read",
            path: .relative("/records"),
            security: .unsecured,
            response: nil,
            publicErrors: [.init(status: 409, response: .json(failure.asRef))],
        )
        let package = ApiPackage(
            name: "Errors",
            targetDirUrl: URL(fileURLWithPath: "/tmp/openapi"),
            modules: [ApiModule(name: "Records", definitions: [ApiService(name: "Records", operations: [operation], references: [failure])])],
        )

        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents

        #expect(yaml.contains("enum:\n            - false"))
    }

    private func package(operations: [ApiOperation], references: [ApiTypeSchema] = []) -> ApiPackage {
        ApiPackage(name: "Records", targetDirUrl: URL(fileURLWithPath: "/tmp/openapi"), modules: [
            ApiModule(name: "Records", definitions: [ApiService(name: "Records", operations: operations, references: references)])
        ])
    }

    private func package(schemasByModule: [ApiTypeSchema]) -> ApiPackage {
        ApiPackage(
            name: "Duplicate",
            targetDirUrl: URL(fileURLWithPath: "/tmp/openapi"),
            modules: schemasByModule.enumerated().map { index, schema in
                ApiModule(name: "Module\(index)", definitions: [
                    ApiService(name: "Records", operations: [
                        .get(name: "get", path: .relative("/records/\(index)"), security: .unsecured, response: schema.asRef)
                    ], references: [schema])
                ])
            },
        )
    }

    @Test func `different types with the same name are rejected`() {
        let first = ApiTypeSchema.object(typeName: "Item", properties: [.string("name")])
        let second = ApiTypeSchema.object(typeName: "Item", properties: [.int("count")])

        let error = #expect(throws: OpenApiYamlPackageGeneratorError.self) {
            _ = try OpenApiYamlPackageGenerator(package: package(schemasByModule: [first, second])).generatedFile()
        }
        #expect(error == .duplicateSchemaName("Item", first: "Item", second: "Item"))
        #expect(error?.localizedDescription == "Two different types named Item would both be the OpenAPI component Item; rename one")
    }

    @Test func `the same type declared twice is one schema`() throws {
        let declarations = (0 ..< 2).map { _ in ApiTypeSchema.object(typeName: "Item", properties: [.string("name")]) }

        let yaml = try OpenApiYamlPackageGenerator(package: package(schemasByModule: declarations)).generatedFile().contents

        #expect(yaml.components(separatedBy: "\n    \"Item\":\n").count == 2)
    }

    @Test func `a type referenced before its declaration keeps its properties`() throws {
        let external = ApiTypeSchema.object(typeName: "Holder", properties: [
            ApiModelProperty(rawName: "item", propertyName: "item", dataType: .reference(typeName: "Item"))
        ])
        let item = ApiTypeSchema.object(typeName: "Item", properties: [.string("name")])

        let yaml = try OpenApiYamlPackageGenerator(package: package(schemasByModule: [external, item])).generatedFile().contents

        #expect(yaml.contains("    \"Item\":\n      type: \"object\"\n      properties:\n        \"name\":"))
    }

    @Test func `a message channel and another operation with the same path are rejected`() {
        let package = package(operations: [
            .get(name: "list", path: .relative("/records"), security: .unsecured),
            .webSocket(name: "watch", path: .relative("/records"), clientMessages: [ApiChannelMessage("ping")], serverMessages: [ApiChannelMessage("pong")])
        ])

        let error = #expect(throws: OpenApiYamlPackageGeneratorError.duplicateMethodAndPath("GET /records")) {
            try OpenApiYamlPackageGenerator(package: package).generatedFile()
        }
        #expect(error?.localizedDescription.contains("GET /records") == true)
    }

    @Test func `paths that only name their placeholders differently share one path item`() throws {
        let yaml = try OpenApiYamlPackageGenerator(package: package(operations: [
            .get(name: "get", path: .relative("/records/{id}/parts/{part}"), security: .unsecured, parameters: [
                .path("id", .string()), .path("part", .int64())
            ]),
            .delete(name: "delete", path: .relative("/records/{part}/parts/{id}"), security: .unsecured, parameters: [
                .path("part", .string()), .path("id", .int64()), .query("id", .string(), propertyName: "queryId")
            ])
        ])).generatedFile().contents

        #expect(yaml.components(separatedBy: "/records/").count == 2)
        let delete = try #require(yaml.components(separatedBy: "    delete:").last?.components(separatedBy: "    get:").first)
        let parameters = delete.components(separatedBy: "\n        -\n").dropFirst().map { $0.split(separator: "\n").prefix(2).map { $0.trimmingCharacters(in: .whitespaces) } }
        #expect(parameters == [
            ["name: \"id\"", "in: \"path\""],
            ["name: \"part\"", "in: \"path\""],
            ["name: \"id\"", "in: \"query\""]
        ])
    }

    @Test func `write refuses to overwrite user owned file`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let fileURL = root.appendingPathComponent("openapi.yaml")
        try "user file\n".write(to: fileURL, atomically: true, encoding: .utf8)

        let file = try OpenApiYamlPackageGenerator(package: testPackage(targetDirUrl: root)).generatedFile()

        #expect(throws: OpenApiYamlGeneratedTextFileError.refusingToOverwriteUserFile("openapi.yaml")) {
            try file.write(to: root)
        }
    }

    private func testPackage(targetDirUrl: URL = URL(fileURLWithPath: "/tmp/openapi")) -> ApiPackage {
        let user = ApiTypeSchema.object(typeName: "User", properties: [
            .int64("id"),
            .string("display_name", propertyName: "displayName"),
            .string("internal_note").unpublished
        ])
        let get = ApiOperation.get(
            name: "getUser",
            path: .relative("/users/{id}"),
            security: .secured,
            parameters: [
                .path("id", .int64())
            ],
            response: user.asRef,
        )
        let create = ApiOperation.post(
            name: "createUser",
            path: .relative("/users"),
            security: .unsecured,
            request: user.asRef,
            response: user.asRef,
            acceptableStatuses: [201],
        )
        return ApiPackage(
            name: "Test",
            targetDirUrl: targetDirUrl,
            modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Users", operations: [get, create], references: [user])
                ])
            ],
            referencedModules: [],
            references: [],
            commonReferences: [],
            imports: [],
        )
    }
}

extension OpenApiYamlGeneratorTests {
    private func yaml(modules: [ApiModule]) throws -> String {
        let package = ApiPackage(name: "Shop", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: modules)
        return try OpenApiYamlPackageGenerator(package: package).generatedFile().contents
    }

    private func yaml(_ types: [ApiTypeSchema]) throws -> String {
        try yaml(modules: [ApiModule(name: "Shop", definitions: [ApiService(name: "Items", operations: types.enumerated().map { index, type in
            .get(name: "get\(index)", path: .relative("/\(index)"), security: .unsecured, response: type.asRef)
        }, references: types.filter { $0.uuid != nil })])])
    }

    @Test func `names of the contract are quoted`() throws {
        let names = ["1.0", "1e3", "0x1F", "Null", "True", "yes", "no", "on", "~", "2024-01-01", "name", "a: b #c"]
        let odd = ApiTypeSchema.object(typeName: "Null", properties: names.enumerated().map { index, name in
            ApiModelProperty(rawName: name, propertyName: "name\(index)", dataType: .string())
        })
        let yaml = try yaml([odd])

        #expect(yaml.contains("\n    \"Null\":\n"))
        for name in names {
            #expect(yaml.contains("\n        \"\(name)\":\n"))
        }
    }

    @Test func `operation ids only change where two operations would share one`() throws {
        let yaml = try yaml(modules: [ApiModule(name: "Shop", definitions: [
            ApiService(name: "Order", operations: [
                .get(name: "itemList", path: .relative("/a"), security: .unsecured),
                .get(name: "count", path: .relative("/b"), security: .unsecured)
            ]),
            ApiService(name: "OrderItem", operations: [.get(name: "list", path: .relative("/c"), security: .unsecured)])
        ])])

        let ids = yaml.split(separator: "\n").filter { $0.contains("operationId:") }.map { $0.split(separator: "\"")[1] }
        #expect(ids == ["Shop_Order_ItemList", "ShopOrderCount", "Shop_OrderItem_List"])
    }

    @Test func `channels whose operation ids clash have their own components`() throws {
        func chat(_ name: String, _ path: String) -> ApiOperation {
            .webSocket(name: name, path: .relative(path), clientMessages: [ApiChannelMessage("leave")], serverMessages: [ApiChannelMessage("done")])
        }
        let yaml = try yaml(modules: [ApiModule(name: "Shop", definitions: [
            ApiService(name: "Order", operations: [chat("itemChat", "/a")]),
            ApiService(name: "OrderItem", operations: [chat("chat", "/b")])
        ])])

        #expect(yaml.contains("\"Shop_Order_ItemChatClientLeaveMessage\":"))
        #expect(yaml.contains("\"Shop_OrderItem_ChatClientLeaveMessage\":"))
    }

    @Test func `operations that cannot get different ids are refused by name`() {
        let error = #expect(throws: OpenApiYamlPackageGeneratorError.self) {
            try yaml(modules: [("A", "_B", "/a"), ("A_", "B", "/b")].map { module, service, path in
                ApiModule(name: module, definitions: [ApiService(name: service, operations: [.get(name: "get", path: .relative(path), security: .unsecured)])])
            })
        }
        #expect(error == .duplicateOperationId("A_B_Get", first: "A._B.Get", second: "A_.B.Get"))
        #expect(error?.localizedDescription.contains("A._B.Get and A_.B.Get") == true)
    }

    @Test func `a package with nothing to document has empty paths`() throws {
        let probe = ApiOperation.get(name: "probe", path: .relative("/probe"), security: .unsecured).internal()

        #expect(try yaml(modules: [ApiModule(name: "Probes", definitions: [ApiService(name: "Health", operations: [probe])])]).contains("\npaths: {}\n"))
    }

    @Test func `component names are ASCII`() throws {
        let types = ["Café", "日本", "Straße"].map { ApiTypeSchema.object(typeName: $0, properties: [.string("name")]) }
        let yaml = try yaml(types)

        for name in ["Cafe", "U65E5U672C", "StraU00DFe"] {
            #expect(yaml.contains("\n    \"\(name)\":\n"))
            #expect(yaml.contains("$ref: \"#/components/schemas/\(name)\""))
        }
    }

    @Test(arguments: [
        (ApiTypeSchema.object(typeName: "Café", properties: [.string("name")]), ApiTypeSchema.object(typeName: "Cafe", properties: [.int("id")]), "Café", "Cafe"),
        (.object(typeName: "Café", properties: [.string("name")]), .reference(typeName: "Cafe", strict: false), "Café", "Cafe"),
        (.object(typeName: "PagedResultsString", properties: [.int("id")]), .genericReference(typeName: "PagedResults", genericTypes: [.string()]), "PagedResultsString", "PagedResults<String>"),
        (.object(typeName: "PageString", properties: [.int("id")]), .genericReference(typeName: "Page", genericTypes: [.string()]), "PageString", "Page<String>")
    ]) func `types that share a component name are refused by name`(first: ApiTypeSchema, second: ApiTypeSchema, firstName: String, secondName: String) {
        for (types, names) in [([first, second], (firstName, secondName)), ([second, first], (secondName, firstName))] {
            let error = #expect(throws: OpenApiYamlPackageGeneratorError.self) {
                try yaml(modules: [ApiModule(name: "Shop", definitions: [ApiService(name: "Items", operations: types.enumerated().map { index, type in
                    .get(name: "get\(index)", path: .relative("/\(index)"), security: .unsecured, response: type)
                })])])
            }
            guard case let .duplicateSchemaName(_, first, second) = error else {
                Issue.record("Unexpected error \(String(describing: error))")
                continue
            }
            #expect(first == names.0)
            #expect(second == names.1)
            #expect(error?.localizedDescription.contains("\(first) and \(second)") == true)
        }
    }

    @Test func `backend audience remains documented`() throws {
        let secret = ApiTypeSchema.object(typeName: "SecretPayload", properties: [.string("value")])
        let operation = ApiOperation.get(name: "hidden", path: .relative("/hidden"), security: .unsecured, response: secret.asRef).backendOnly()
        let package = ApiPackage(name: "Audience", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Records", definitions: [ApiService(name: "Records", operations: [operation], references: [secret])])
        ])
        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents
        #expect(yaml.contains("\"/hidden\":"))
        #expect(yaml.contains("\"SecretPayload\":"))
    }
}
