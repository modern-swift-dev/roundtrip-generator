import Foundation
import GeneratorModels
import Testing
import TypeScriptApiGenerator

struct TypeScriptBodyShapeTests {
    private static let item = ApiTypeSchema.object("Item") {
        ApiModelProperty.string("zip_code")
        ApiModelProperty.date("made_at")
    }

    private static let strict = ApiTypeSchema.dynamicObject(
        typeName: "Strict",
        objectTypePropertyName: "kind",
        objectDataPropertyName: "data",
        objectTypes: [(objectTypeName: "item", objectTypeRawName: "item", objectType: item.asRef)],
        supportGarbage: false,
    )

    private static let shapes: [(name: String, type: ApiTypeSchema)] = [
        ("text", .string()), ("count", .int()), ("flag", .bool()), ("date", .date()), ("url", .url()), ("binary", .binary), ("item", item.asRef),
        ("page", .genericReference(typeName: "PagedResults", genericTypes: [item.asRef])),
        ("datePage", .genericReference(typeName: "PagedResults", genericTypes: [.date()])),
        ("localized", .genericReference(typeName: "LocalizedData", genericTypes: [item.asRef]))
    ].flatMap { name, type in
        [(name, type), ("\(name)List", .array(type)), ("\(name)Map", .keyedByString(type)), ("\(name)ListMap", .keyedByString(.array(type)))]
    } + [("strict", strict.asRef)]

    private var package: ApiPackage {
        ApiPackage(name: "Shapes", targetDirUrl: URL(fileURLWithPath: "/unused")) {
            ApiModule(name: "Shop") {
                ApiService(name: "Values", references: [Self.item, Self.strict]) {
                    for (name, type) in Self.shapes {
                        ApiOperation.post(
                            name: name, path: .relative("/\(name)"), security: .unsecured, request: type, response: type, acceptableStatuses: [200],
                        )
                    }
                    ApiOperation.get(name: "watch", path: .relative("/events"), security: .unsecured, events: .eventStream {
                        for (name, type) in Self.shapes {
                            ApiStreamEvent(name, type)
                        }
                    })
                    ApiOperation.webSocket(
                        name: "sync",
                        path: .relative("/sync"),
                        security: .unsecured,
                        clientMessages: Self.shapes.map { ApiChannelMessage($0.name, $0.type) },
                        serverMessages: Self.shapes.map { ApiChannelMessage($0.name, $0.type) },
                    )
                }
            }
        }
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_TYPESCRIPT_RUNTIME_TEST"] != nil))
    func `every body shape has the values of its type in every direction`() throws {
        try runTypeScriptClient(of: package, script: """
        import assert from "node:assert/strict";
        import { ApiClient, ShopValuesApiService, decodeStrict } from "./dist/generated/index.js";

        const instant = "2026-01-02T03:04:05.000Z";
        const wireItem = { zip_code: "H2X", made_at: instant };
        const item = { zipCode: "H2X", madeAt: new Date(instant) };
        const single = {
            text: ["a", "a"],
            count: [7, 7],
            flag: [true, true],
            date: [instant, new Date(instant)],
            url: ["https://example.com/a", new URL("https://example.com/a")],
            binary: ["AQID", new Uint8Array([1, 2, 3]).buffer],
            item: [wireItem, item],
            page: [{ results: [wireItem], next: "n", count: 1 }, { results: [item], next: "n", count: 1 }],
            datePage: [{ results: [instant], next: null, count: null }, { results: [new Date(instant)], next: null, count: null }],
            localized: [{ values: { en: wireItem } }, { values: { en: item } }]
        };
        const shapes = { strict: [{ kind: "item", data: wireItem }, { objectType: "item", payload: item }] };
        for (const [name, [wire, value]] of Object.entries(single)) {
            shapes[name] = [wire, value];
            shapes[`${name}List`] = [[wire, wire], [value, value]];
            shapes[`${name}Map`] = [{ a: wire }, { a: value }];
            shapes[`${name}ListMap`] = [{ a: [wire] }, { a: [value] }];
        }

        let sent;
        globalThis.fetch = async (url, options) => {
            if (String(url).endsWith("/events")) {
                const events = Object.entries(shapes).map(([name, [wire]]) => `event: ${name}\\ndata: ${JSON.stringify(wire)}\\n\\n`).join("");
                return new Response(events, { status: 200, headers: { "Content-Type": "text/event-stream" } });
            }
            sent = options.body;
            return new Response(sent, { status: 200, headers: { "Content-Type": "application/json" } });
        };
        const api = new ShopValuesApiService(new ApiClient({ baseUrl: "https://example.com" }));
        for (const [name, [wire, value]] of Object.entries(shapes)) {
            const { value: received } = await api[name]({ body: value });
            assert.deepEqual(JSON.parse(sent), wire, `request ${name}`);
            assert.deepEqual(received, value, `response ${name}`);
        }

        const events = await Array.fromAsync(await api.watch({}));
        assert.deepEqual(events, Object.entries(shapes).map(([type, [, data]]) => ({ type, data })));

        // The service gives the client the codecs of the channel's messages.
        const codecs = await new ShopValuesApiService({ openMessageChannel: async (_request, encode, decode) => ({ encode, decode }) }).sync({});
        for (const [type, [wire, data]] of Object.entries(shapes)) {
            assert.deepEqual(JSON.parse(JSON.stringify(codecs.encode({ type, data }))), { type, data: wire }, `client message ${type}`);
            assert.deepEqual(codecs.decode({ type, data: wire }), { type, data }, `server message ${type}`);
        }

        assert.throws(() => decodeStrict({ kind: "other", data: {} }), /Unknown Strict discriminator: other/);
        assert.throws(() => codecs.decode({ type: "localized", data: { values: { en: {} } } }), TypeError);
        """)
    }
}
