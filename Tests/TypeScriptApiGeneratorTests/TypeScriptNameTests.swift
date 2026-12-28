import Foundation
import GeneratorModels
import Testing
@testable import TypeScriptApiGenerator

struct TypeScriptNameTests {
    private let note = ApiTypeSchema.object("Note") {
        ApiModelProperty.string("class")
        ApiModelProperty.string("default").optional
    }

    private func package(references: [ApiTypeSchema], @ApiCollectionBuilder<ApiOperation> operations: () -> [ApiOperation]) -> ApiPackage {
        ApiPackage(name: "Names", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Shop", definitions: [ApiService(name: "Orders", operations: operations(), references: references)])
        ])
    }

    @Test func `built-in types are qualified only where a model hides them`() throws {
        let date = ApiTypeSchema.object("Date") { ApiModelProperty.date("at") }
        let event = ApiTypeSchema.object("Event") { ApiModelProperty.url("link") }
        let models = try #require(TypeScriptApiPackageGenerator(package: package(references: [date, event]) {
            ApiOperation.get(name: "get", path: .relative("/date"), response: date.asRef)
        }).generatedFiles().first { $0.relativePath.hasSuffix("models.ts") }?.contents)

        #expect(models.contains("at: globalThis.Date;"))
        #expect(models.contains("link: URL;"))
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_TYPESCRIPT_RUNTIME_TEST"] != nil))
    func `names of keywords, members and special characters keep their values`() throws {
        let envelope = ApiTypeSchema.dynamicObject(
            typeName: "Envelope",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "data",
            objectTypes: [(objectTypeName: "note", objectTypeRawName: "note", objectType: note.asRef)],
            extraProperties: [.string("payload"), .string("object_type", propertyName: "objectType")],
        )
        let special = "\u{0}1\"\\\u{2028}\r\n"
        let odd = ApiTypeSchema.object(typeName: "Odd", properties: [.init(rawName: special, propertyName: "text", dataType: .string())])
        try runTypeScriptClient(of: package(references: [note, envelope, odd]) {
            ApiOperation.get(name: "client", path: .relative("/client"), security: .unsecured, parameters: [.query("in", .string())], response: note.asRef)
        }, script: """
        import assert from "node:assert/strict";
        import { ApiClient, ShopOrdersApiService, decodeEnvelope, encodeEnvelope, decodeOdd, encodeOdd } from "./dist/generated/index.js";

        let requested;
        globalThis.fetch = async (url) => {
            requested = String(url);
            return new Response('{"class":"a","default":"b"}', { status: 200, headers: { "Content-Type": "application/json" } });
        };
        const client = new ApiClient({ baseUrl: "https://example.com" });
        const result = await new ShopOrdersApiService(client).client({ in: "here" });
        assert.equal(requested, "https://example.com/client?in=here");
        assert.deepEqual(result.value, { class: "a", default: "b" });

        const wire = { kind: "note", payload: "extra", object_type: "other", data: { class: "a", default: "b" } };
        const envelope = decodeEnvelope(wire);
        assert.deepEqual(envelope, { objectType: "note", payload: { class: "a", default: "b" }, payload_: "extra", objectType_: "other" });
        assert.deepEqual(encodeEnvelope(envelope), wire);

        const name = "\\u00001\\"\\\\\\u2028\\r\\n";
        assert.deepEqual(decodeOdd({ [name]: "x" }), { text: "x" });
        assert.deepEqual(encodeOdd({ text: "x" }), { [name]: "x" });
        """)
    }
}
