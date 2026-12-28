// Compares the OpenAPI documents with the traffic of the generated Express backend.
// Build samples/typescript-backend before running it.
import assert from "node:assert/strict";
import { readdirSync, readFileSync } from "node:fs";
import { after, before, test } from "node:test";
import Ajv from "ajv/dist/2020.js";
import { parse } from "yaml";
import { createApp } from "../typescript-backend/dist/server.js";

const directory = new URL("../openapi/", import.meta.url);
const texts = Object.fromEntries(readdirSync(directory).map((name) => [name, readFileSync(new URL(`${name}/openapi.yaml`, directory), "utf8")]));
const documents = Object.fromEntries(Object.entries(texts).map(([name, text]) => [name, parse(text)]));

const uuid = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i;
const day = "\\d{4}-\\d{2}-\\d{2}";
const time = "\\d{2}:\\d{2}:\\d{2}(\\.\\d+)?";
/** The formats of strings. Integers have their bounds in the schema, and Ajv does not know the integer formats. */
const formats = { uuid, date: new RegExp(`^${day}$`), "date-time": new RegExp(`^${day}T${time}(Z|[+-]\\d{2}:\\d{2})$`), "time-local": new RegExp(`^${time}$`), uri: URL.canParse };

const ajv = new Ajv({ strict: false, validateSchema: false, logger: false, formats });
Object.entries(documents).forEach(([name, document]) => ajv.addSchema(document, name));

/** The validator of the schema at a path of keys in a document. */
function validator(name, ...path) {
    return ajv.compile({ $ref: `${name}#/${path.map((key) => encodeURIComponent(key.replaceAll("~", "~0").replaceAll("/", "~1"))).join("/")}` });
}

function assertValid(validate, value) {
    assert.ok(validate(value), `${ajv.errorsText(validate.errors)} in ${JSON.stringify(value)}`);
}

/** Every object in a document, with its path. */
function* objects(value, path = []) {
    if (typeof value === "object" && value !== null) {
        yield [value, path];
        for (const [key, child] of Object.entries(value)) {
            yield* objects(child, [...path, key]);
        }
    }
}

let server;
before(async () => {
    server = createApp().listen(0, "127.0.0.1");
    await new Promise((resolve) => server.once("listening", resolve));
});
after(async () => {
    server.closeAllConnections();
    await new Promise((resolve) => server.close(resolve));
});

const id = "550e8400-e29b-41d4-a716-446655440000";
const matrix = {
    uuid: id, title: "t", count: -5, large_count: 5, medium_count: -2147483648, small_count: 32767, tiny_count: -128,
    unsigned_count: 5, unsigned_large_count: 5, unsigned_medium_count: 4294967295, unsigned_small_count: 65535, unsigned_tiny_count: 255,
    ratio: 0.5, enabled: true, created_at: "2026-09-21T12:34:56Z", business_date: "2026-09-21", business_time: "12:34:56",
    callback_url: null, payload: "AQID", metadata: { a: "b", c: null }, aliases: ["a"], steps: [1], visibility: "public", score: 10,
    audit: { created_by: id, created_at: "2026-09-21T12:34:56Z" }, related: [{ id: 1, name: "n" }], external_window: {}, archived: false
};
const oddNames = { "1.0": 1, "1e3": 2, "0x1F": 3, Null: 4, yes: 5, "2024-01-01": 6, "~": 7, "a: b #c": 8, "é": 9 };
const email = { id, subject: "s", body: "b", recipients: ["a@example.com"] };

/** Bodies the server accepts, and bodies it refuses. */
const bodies = {
    "/bodies/drawing": {
        accepted: [
            { shape: "circle", radius: 2.5, color: "red" },
            { shape: "polygon", sides: 5, name: null, color: "red", layer: -1 }
        ],
        refused: [
            { shape: "circle", __self__: { radius: 2 }, color: "red" },
            { shape: "circle", sides: 5, color: "red" },
            { shape: "polygon", sides: 256, color: "red" },
            { shape: "square", radius: 2, color: "red" },
            { shape: "circle", radius: 2 },
            { shape: "circle", radius: 2, color: "red", layer: null },
            { radius: 2, color: "red" }
        ]
    },
    "/showcase/notes": {
        accepted: [{ extra: { kind: "text", extra: { text: "a" } }, same: { kind: "text", data: { text: "b" }, author: "c" } }],
        refused: [
            { extra: { kind: "text" }, same: { kind: "text", data: { text: "b" }, author: "c" } },
            { extra: { kind: "text", extra: { text: "a" } }, same: { kind: "text", extra: { text: "b" }, author: "c" } }
        ]
    },
    "/bodies/matrix": {
        accepted: [matrix],
        refused: [
            ["medium_count", 2147483648], ["small_count", 32768], ["tiny_count", -129], ["unsigned_count", -1], ["unsigned_large_count", -1],
            ["unsigned_medium_count", 4294967296], ["unsigned_medium_count", -1], ["unsigned_small_count", 65536], ["unsigned_tiny_count", 256],
            ["count", 1.5], ["visibility", "Public"], ["score", 11], ["business_time", "12:34:56Z"], ["title", undefined]
        ].map(([key, value]) => ({ ...matrix, [key]: value }))
    },
    "/bodies/notification": {
        accepted: [{ channel: "email", payload: email, visibility: "public", sent_at: "2026-09-21T12:34:56Z" }],
        refused: [
            { channel: "push", payload: email, visibility: "public" },
            { channel: "sms", payload: email, visibility: "public" },
            { channel: "email", payload: email }
        ]
    },
    "/bodies/names": {
        accepted: [
            { results: [{ id: 1, name: { values: { en: "one", fr: "un" } } }], next: "page-2", count: 1 },
            { results: [], next: null, count: null },
            { results: [] }
        ],
        refused: [{}, { results: [{ name: { values: {} } }] }, { results: [], next: 2 }, { results: [], count: -1 }]
    },
    "/bodies/oddNames": {
        accepted: [oddNames],
        refused: Object.keys(oddNames).flatMap((name) => [{ ...oddNames, [name]: undefined }, { ...oddNames, [name]: "text" }])
    }
};

for (const [path, { accepted, refused }] of Object.entries(bodies)) {
    test(`the document and the server agree about ${path}`, async () => {
        const { requestBody, responses } = documents.backend.paths[path].post;
        assert.ok(requestBody && responses["200"]);
        const operation = ["backend", "paths", path, "post"];
        const media = ["content", "application/json", "schema"];
        const requestValidator = validator(...operation, "requestBody", ...media);
        const responseValidator = validator(...operation, "responses", "200", ...media);
        const send = (body) => fetch(`http://127.0.0.1:${server.address().port}${path}`, {
            method: "POST",
            headers: { "content-type": "application/json" },
            body: JSON.stringify(body)
        });
        for (const body of accepted) {
            const response = await send(body);
            assert.equal(response.status, 200, JSON.stringify(body));
            assertValid(requestValidator, body);
            assertValid(responseValidator, await response.json());
        }
        for (const body of refused) {
            assert.equal((await send(body)).status, 400, `the server accepts ${JSON.stringify(body)}`);
            assert.ok(!requestValidator(body), `the document accepts ${JSON.stringify(body)}`);
        }
    });
}

test("stream events match the document", async () => {
    const schema = ["backend", "paths", "/showcase/events/notifications", "get", "responses", "200", "content", "text/event-stream", "itemSchema"];
    const response = await fetch(`http://127.0.0.1:${server.address().port}/showcase/events/notifications`);
    const events = (await response.text()).trim().split("\n\n").map((event) => Object.fromEntries(event.split("\n").map((line) => {
        const [, field, value] = /^(\w+): ?(.*)$/.exec(line);
        return [field, value];
    })));
    assert.deepEqual(events.map(({ event }) => event), ["notification", "heartbeat"]);
    events.forEach((event) => assertValid(validator(...schema), event));
    assertValid(validator(...schema, "oneOf", "0", "properties", "data", "contentSchema"), JSON.parse(events[0].data));
});

for (const [name, document] of Object.entries(documents)) {
    test(`${name}: YAML 1.1 readers read the same document as YAML 1.2 readers`, () => {
        assert.deepEqual(parse(texts[name], { version: "1.1" }), document);
    });

    test(`${name}: every default is valid under its own schema`, () => {
        const schemas = [...objects(document)].filter(([value, path]) => "default" in value && path.at(-1) !== "properties");
        assert.ok(schemas.length > 0);
        for (const [schema, path] of schemas) {
            assertValid(validator(name, ...path), schema.default);
        }
    });

    test(`${name}: patches have no defaults`, () => {
        const patches = Object.values(document.paths).flatMap((item) => item.patch ?? []);
        assert.ok(patches.length > 0);
        const resolve = (schema) => schema.$ref ? resolve(document.components.schemas[schema.$ref.split("/").at(-1)]) : schema;
        for (const { requestBody } of patches) {
            for (const property of Object.values(resolve(requestBody.content["application/json"].schema).properties)) {
                assert.ok([property, ...(property.anyOf ?? [])].every((schema) => !("default" in resolve(schema))), JSON.stringify(property));
            }
        }
    });
}
