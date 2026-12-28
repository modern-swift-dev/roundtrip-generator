import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import test from "node:test";
import { decodeNotificationEnvelope, decodeNotePair, decodePatchedProject, encodeNotePair, encodeNotificationEnvelope, encodePatchedProject } from "../dist/generated/models.js";
import { arrayBufferToBase64, base64ToArrayBuffer } from "../dist/generated/runtime.js";

test("base64 encoding preserves padding and bytes across chunk boundaries", () => {
    for (const length of [0, 1, 2, 3, 255, 24_575, 24_576, 24_577, 49_153, 1_048_576]) {
        const bytes = Uint8Array.from({ length }, (_, index) => index % 256);
        const encoded = arrayBufferToBase64(bytes.buffer);
        assert.equal(encoded, Buffer.from(bytes).toString("base64"), `length ${length}`);
        assert.deepEqual(new Uint8Array(base64ToArrayBuffer(encoded)), bytes);
    }
});

const { decodeStructureType, decodeSampleVisibility, decodeSampleScore, decodeUploadState, decodeProject } = await import("../dist/generated/models.js");

test("enum decoding preserves coercion, unknown fallback, and rejection", () => {
    for (const value of ["plant", "production_line", "workstation", "equipment"]) {
        assert.equal(decodeStructureType(value), value);
    }
    assert.equal(decodeStructureType({ toString: () => "plant" }), "plant");
    assert.equal(decodeStructureType("unknown"), "__garbage__");
    assert.equal(decodeUploadState("stored"), "stored");
    assert.throws(() => decodeUploadState("unknown"), /Unknown UploadState value/);
    for (const value of ["public", "internal", "private"]) {
        assert.equal(decodeSampleVisibility(value), value);
    }
    assert.equal(decodeSampleVisibility("unknown"), "__garbage__");
    for (const value of [10, 50, 100]) {
        assert.equal(decodeSampleScore(value), value);
        assert.equal(decodeSampleScore(String(value)), value);
    }
    for (const value of [0, 42, Number.NaN, null, undefined]) {
        assert.throws(() => decodeSampleScore(value), /Unknown SampleScore value/);
    }
});

const http = await import("node:http");
const { ApiClient, ApiError } = await import("../dist/generated/runtime.js");
const { ShowcaseEventStreamsApiService, ShowcaseTransportApiService, ShowcaseWebSocketsApiService } = await import("../dist/generated/operations.js");

test("every client sends the same paths", async () => {
    const { ShowcasePartialPathsApiService, ShowcasePathsApiService } = await import("../dist/generated/operations.js");
    const cases = JSON.parse(await readFile(new URL("../../path-cases.json", import.meta.url), "utf8"));
    const parameters = { hyphen: ["userId"], symbols: ["groupId"], item: ["id"], itemCancel: ["id"], file: ["name"], price: ["amount"], range: ["low", "high"] };
    const requested = [];
    const server = http.createServer((request, response) => {
        requested.push(request.url);
        response.writeHead(200, { "Content-Type": "application/json" }).end('{"operation":"","values":[]}');
    });
    await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
    const client = new ApiClient({ baseUrl: `http://127.0.0.1:${server.address().port}/api/v1` });
    const services = [new ShowcasePathsApiService(client), new ShowcasePartialPathsApiService(client)];
    try {
        for (const { operation, values } of cases) {
            const request = Object.fromEntries(values.map((value, index) => [parameters[operation][index], value]));
            await services.find((service) => operation in service)[operation](request);
        }
    } finally {
        server.closeAllConnections();
        await new Promise((resolve) => server.close(resolve));
    }
    assert.deepEqual(requested, cases.map(({ target }) => `/api/v1${target}`));
});

test("relative paths are appended to the base URL's path", async () => {
    const requested = [];
    const server = http.createServer((request, response) => {
        requested.push(request.url);
        response.writeHead(204).end();
    });
    await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
    const origin = `http://127.0.0.1:${server.address().port}`;
    try {
        for (const baseUrl of [origin, `${origin}/`, `${origin}/api/v1`, `${origin}/api/v1/`, new URL(`${origin}/api/v1?ignored=1`)]) {
            for (const path of ["/items/a%2Fb", "items/a%2Fb"]) {
                await new ApiClient({ baseUrl }).execute({ path: { kind: "relative", path }, method: "GET", queryParameters: { page: "1" } }, [204]);
            }
        }
    } finally {
        server.closeAllConnections();
        await new Promise((resolve) => server.close(resolve));
    }

    const expected = ["/items/a%2Fb?page=1", "/items/a%2Fb?page=1", "/api/v1/items/a%2Fb?page=1", "/api/v1/items/a%2Fb?page=1", "/api/v1/items/a%2Fb?page=1"];
    assert.deepEqual(requested, expected.flatMap((url) => [url, url]));
});

test("path values that change the endpoint are refused before anything is sent", async () => {
    const requested = [];
    const server = http.createServer((request, response) => {
        requested.push(request.url);
        response.writeHead(404).end();
    });
    await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
    try {
        const api = new CatalogProductsApiService(new ApiClient({ baseUrl: `http://127.0.0.1:${server.address().port}/base` }));
        for (const productId of ["..", ".", ""]) {
            await assert.rejects(api.get_({ productId }), (error) => error instanceof ApiError && error.message === "Invalid URL");
        }
        assert.deepEqual(requested, []);

        for (const productId of ["...", ".a", "%2e%2e", "../x"]) {
            await assert.rejects(api.get_({ productId }));
        }
    } finally {
        server.closeAllConnections();
        await new Promise((resolve) => server.close(resolve));
    }
    assert.deepEqual(requested, ["...", ".a", "%252e%252e", "..%2Fx"].map((value) => `/base/api/v2/products/${value}`));
});

test("aborting the signal cancels ordinary and binary requests", async () => {
    let requests = 0;
    const closed = [];
    const controllers = [];
    const server = http.createServer((request, response) => {
        closed.push(new Promise((resolve) => response.on("close", () => resolve(response.writableFinished))));
        controllers[requests++].abort();
    });
    await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
    try {
        const client = new ApiClient({ baseUrl: `http://127.0.0.1:${server.address().port}`, apiKey: "secret-key" });
        const api = new ShowcaseTransportApiService(client);
        for (const call of [
            (signal) => api.uploadMultipart({ body: {} }, signal),
            (signal) => client.executeBinary({ path: { kind: "relative", path: "/file" }, method: "GET" }, [200], signal),
            (signal) => client.execute({ path: { kind: "relative", path: "/empty" }, method: "GET" }, [204], undefined, signal)
        ]) {
            const controller = new AbortController();
            controllers.push(controller);
            await assert.rejects(call(controller.signal), { name: "AbortError" });
        }
        assert.deepEqual(await Promise.all(closed), [false, false, false]);
        await assert.rejects(api.uploadMultipart({ body: {} }, AbortSignal.abort()), { name: "AbortError" });
        assert.equal(requests, 3);
    } finally {
        server.closeAllConnections();
        await new Promise((resolve) => server.close(resolve));
    }
});

/** Sends requests with a client and returns the ones that a server received. Message channels are refused. */
async function receivedRequests(options, send) {
    const received = [];
    const record = (request) => received.push({ url: request.url, headers: request.headers });
    const server = http.createServer((request, response) => {
        record(request);
        response.writeHead(200, { "Content-Type": "application/json" }).end('{"upload_id":"u1","bytes":1,"state":"stored"}');
    });
    server.on("upgrade", (request, socket) => {
        record(request);
        socket.end("HTTP/1.1 403 Forbidden\r\nContent-Length: 0\r\n\r\n");
    });
    await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
    const origin = `http://127.0.0.1:${server.address().port}`;
    try {
        await send(new ApiClient({ baseUrl: origin, apiKey: "secret-key", ...options }), origin);
        return received;
    } finally {
        server.closeAllConnections();
        await new Promise((resolve) => server.close(resolve));
    }
}

test("a request header replaces a default one whatever the case", async () => {
    const defaultHeaders = { authorization: "default", "last-event-id": "default", "x-client-version": "default", ACCEPT: "text/default", "X-Default": "default" };
    const [operation, eventStream, messageChannel] = await receivedRequests({ defaultHeaders }, async (client) => {
        await new ShowcaseTransportApiService(client).uploadMultipart({ body: { metadata: "a" } });
        await new ShowcaseEventStreamsApiService(client).watchNotifications({ lastEventId: "7" });
        await assert.rejects(new ShowcaseWebSocketsApiService(client).chat({ roomId: "lobby", clientVersion: "2.1.0" }), ApiError);
    });

    assert.equal(operation.headers.authorization, "secret-key");
    assert.equal(operation.headers.accept, "text/default");
    assert.equal(operation.headers["x-default"], "default");
    assert.equal(eventStream.headers["last-event-id"], "7");

    const decode = (text) => Buffer.from(text, "base64url").toString();
    const channelHeaders = messageChannel.headers["sec-websocket-protocol"].split(/, ?/).slice(1).map((entry) => {
        const [, , name, value] = entry.split(".");
        return [decode(name).toLowerCase(), decode(value)];
    });
    assert.deepEqual(channelHeaders.sort(), [
        ["accept", "text/default"], ["authorization", "secret-key"], ["last-event-id", "default"], ["x-client-version", "2.1.0"], ["x-default", "default"]
    ]);
});

test("a default Content-Type never replaces the one of a body", async () => {
    const received = await receivedRequests({ defaultHeaders: { "content-type": "text/default" } }, async (client) => {
        const api = new ShowcaseTransportApiService(client);
        await api.uploadMultipart({ body: { metadata: "a" } });
        await api.uploadImage({ contentType: "image/png", body: new ArrayBuffer(1) });
        await api.deleteWithBody({ body: { uploadIds: ["u1"], reason: "old" } });
        await client.execute({ path: { kind: "relative", path: "/blob" }, method: "POST", body: new Blob(["a"], { type: "text/csv" }) }, [200]);
    });

    const [multipart, ...others] = received.map(({ headers }) => headers["content-type"]);
    assert.match(multipart, /^multipart\/form-data; boundary=/);
    assert.deepEqual(others, ["image/png", "application/json", "text/csv"]);
});

test("a base URL with extra slashes reaches its own host", async () => {
    const received = await receivedRequests({}, async (_, origin) => {
        for (const baseUrl of [`${origin}//api`, `${origin}//api//`, `${origin}//`, `${origin}/api//v1?ignored=/x/#ignored/`]) {
            await new ApiClient({ baseUrl }).execute({ path: { kind: "relative", path: "/items" }, method: "GET" }, [200]);
        }
    });

    assert.deepEqual(received.map(({ url }) => url), ["//api/items", "//api/items", "/items", "/api//v1/items"]);
});

test("the query of an absolute or runtime URL is sent unchanged", async () => {
    const query = "b=%2f&sig=a%2Bb+c%20d&a=1&b=2&flag&x=~*()";
    const received = await receivedRequests({}, async (client, origin) => {
        const url = `${origin}/signed?${query}`;
        for (const path of [{ kind: "absolute", url }, { kind: "runtime", requestUrl: url }, { kind: "runtime", requestUrl: new URL(url) }]) {
            await client.execute({ path, method: "GET" }, [200]);
            await client.execute({ path, method: "GET", queryParameters: { b: "a b", page: "é" } }, [200]);
        }
        await client.execute({ path: { kind: "runtime", requestUrl: `${origin}/plain#part` }, method: "GET", queryParameters: { page: "1" } }, [200]);
    });

    const signed = [`/signed?${query}`, `/signed?${query}&b=a+b&page=%C3%A9`];
    assert.deepEqual(received.map(({ url }) => url), [...signed, ...signed, ...signed, "/plain?page=1"]);
});

test("an array sends one multipart part per element", async () => {
    let received;
    const server = http.createServer(async (request, response) => {
        const chunks = [];
        for await (const chunk of request) chunks.push(chunk);
        received = await new Response(Buffer.concat(chunks), { headers: { "Content-Type": request.headers["content-type"] } }).formData();
        response.writeHead(200, { "Content-Type": "application/json" }).end(JSON.stringify({ upload_id: "u1", bytes: 6, state: "stored" }));
    });
    await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
    try {
        const client = new ApiClient({ baseUrl: `http://127.0.0.1:${server.address().port}`, apiKey: "secret-key" });
        await new ShowcaseTransportApiService(client).uploadMultipart({
            compress: false,
            body: { metadata: "a note", attachments: [new Blob(["one"]), { blob: new Blob(["two"]), fileName: "two.txt" }] }
        });
    } finally {
        server.closeAllConnections();
        await new Promise((resolve) => server.close(resolve));
    }

    assert.equal(received.get("metadata"), "a note");
    const attachments = received.getAll("attachments");
    assert.deepEqual(await Promise.all(attachments.map((file) => file.text())), ["one", "two"]);
    assert.equal(attachments[1].name, "two.txt");
});

/** Sends one request with the client and returns the body and content type that the server received. */
async function receivedUpload(send) {
    let received;
    const server = http.createServer(async (request, response) => {
        const chunks = [];
        for await (const chunk of request) chunks.push(chunk);
        received = { contentType: request.headers["content-type"], body: Buffer.concat(chunks) };
        response.writeHead(200, { "Content-Type": "application/json" }).end(JSON.stringify({ upload_id: "u1", bytes: 6, state: "stored" }));
    });
    await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
    try {
        const client = new ApiClient({ baseUrl: `http://127.0.0.1:${server.address().port}`, apiKey: "secret-key" });
        await send(new ShowcaseTransportApiService(client), client);
        return received;
    } finally {
        server.closeAllConnections();
        await new Promise((resolve) => server.close(resolve));
    }
}

test("a file is sent with its own type", async () => {
    for (const [type, expected] of [["image/png", "image/png"], ["application/json", "application/json"], ["", "application/octet-stream"]]) {
        const { contentType, body } = await receivedUpload((api) => api.uploadFile({ body: new File(['{"a":1}'], "a", { type }) }));
        assert.equal(contentType, expected);
        assert.equal(body.toString(), '{"a":1}');
    }
});

test("binary bodies are sent unchanged with a concrete type", async () => {
    const bytes = Uint8Array.of(0x7b, 0x7d, 0xff).buffer;
    const image = await receivedUpload((api) => api.uploadImage({ contentType: "image/png", body: bytes }));
    assert.deepEqual(image, { contentType: "image/png", body: Buffer.from(bytes) });

    const json = await receivedUpload((_, client) => client.execute({
        method: "POST", path: { kind: "relative", path: "/" }, body: bytes, contentType: "application/json"
    }, [200]));
    assert.deepEqual(json, { contentType: "application/json", body: Buffer.from(bytes) });
});

test("ApiFileContent sets the type and name of a multipart part", async () => {
    const png = new File(["a"], "a.png", { type: "image/png" });
    const { contentType, body } = await receivedUpload((api) => api.uploadMultipart({
        body: { file: png, attachments: [{ blob: png }, { blob: png, contentType: "image/webp" }, { blob: new Blob(["b"]), contentType: "text/csv", fileName: "b.csv" }] }
    }));
    const form = await new Response(body, { headers: { "Content-Type": contentType } }).formData();
    assert.deepEqual([...form.values()].map(({ name, type }) => [name, type]), [
        ["a.png", "image/png"], ["a.png", "image/png"], ["a.png", "image/webp"], ["b.csv", "text/csv"]
    ]);
});

async function withStubServer(handler, run) {
    const server = http.createServer(handler);
    await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
    const client = new ApiClient({ baseUrl: `http://127.0.0.1:${server.address().port}`, apiKey: "secret-key" });
    try {
        return await run(new ShowcaseEventStreamsApiService(client));
    } finally {
        server.closeAllConnections();
        await new Promise((resolve) => server.close(resolve));
    }
}

function openStream(response) {
    response.writeHead(200, { "Content-Type": "text/event-stream", "Cache-Control": "no-cache" });
    response.flushHeaders();
}

/** Resolves with whether the response was still open when its connection closed. */
function clientDisconnected(response) {
    return new Promise((resolve) => response.on("close", () => resolve(!response.writableEnded)));
}

async function collect(stream) {
    const events = [];
    for await (const event of stream) {
        events.push(event);
    }
    return events;
}

function deferred() {
    let resolve;
    const promise = new Promise((done) => {
        resolve = done;
    });
    return { promise, resolve };
}

function readBody(request) {
    return new Promise((resolve) => {
        let body = "";
        request.on("data", (chunk) => {
            body += chunk;
        });
        request.on("end", () => resolve(body));
    });
}

test("event streams decode every declared event into the event union", async () => {
    let received;
    await withStubServer(async (request, response) => {
        received = { method: request.method, url: request.url, headers: request.headers, body: await readBody(request) };
        openStream(response);
        response.write('event: progress\ndata: {"percent":40}\n\n');
        response.write('event: row_ready\ndata: {"index":1,"value":"alpha"}\n\n');
        response.write('event: failed\ndata: {"code":"partial","message":"one row skipped"}\n\n');
        response.end('event: completed\ndata: {"row_count":1,"completed_at":"2026-01-02T03:04:05.000Z"}\n\n');
    }, async (api) => {
        const events = await collect(await api.generateReport({ body: { query: "sales", rowLimit: 10 } }));
        assert.deepEqual(events, [
            { type: "progress", data: { percent: 40 } },
            { type: "rowReady", data: { index: 1, value: "alpha" } },
            { type: "failed", data: { code: "partial", message: "one row skipped" } },
            { type: "completed", data: { rowCount: 1, completedAt: new Date("2026-01-02T03:04:05.000Z") } }
        ]);
    });
    assert.equal(received.method, "POST");
    assert.equal(received.url, "/showcase/events/reports");
    assert.equal(received.headers.authorization, "secret-key");
    assert.equal(received.headers.accept, "text/event-stream");
    assert.deepEqual(JSON.parse(received.body), { query: "sales", row_limit: 10 });
});

test("header values that are not printable ASCII are refused before a request is sent", async () => {
    let requests = 0;
    await withStubServer((_request, response) => {
        requests += 1;
        openStream(response);
        response.end();
    }, async (api) => {
        for (const lastEventId of ["é", "日本", "a\r\nX-Other: b", "\u007f"]) {
            await assert.rejects(api.watchNotifications({ lastEventId }), { name: "ApiError", message: "The value of the header Last-Event-ID is not printable ASCII" });
        }
    });
    assert.equal(requests, 0);
});

test("resumable streams resolve on headers and yield data-less events with carried-forward ids", async () => {
    const release = deferred();
    let received;
    await withStubServer(async (request, response) => {
        received = request;
        openStream(response);
        await release.promise;
        response.write(": keep-alive\n\n");
        response.write("event: heartbeat\ndata:\n\n");
        response.write("id: 7\nevent: notification\n");
        response.write('data: {"channel":"email","payload":{"id":"n1","subject":"Hi","body":"Hello","recipients":["a@example.com"]},"visibility":"public"}\n\n');
        response.write("event: heartbeat\ndata:\n\n");
        response.write("id\nevent: heartbeat\ndata:\n\n");
        response.end();
    }, async (api) => {
        // Resolving before any event is written proves the call returns once success headers arrive.
        const stream = await api.watchNotifications({ channel: "news" });
        release.resolve();
        assert.deepEqual(await collect(stream), [
            { event: { type: "heartbeat" }, id: null },
            {
                event: {
                    type: "notification",
                    data: {
                        objectType: "email",
                        payload: { id: "n1", subject: "Hi", body: "Hello", recipients: ["a@example.com"] },
                        visibility: "public",
                        sentAt: null
                    }
                },
                id: "7"
            },
            { event: { type: "heartbeat" }, id: "7" },
            { event: { type: "heartbeat" }, id: null }
        ]);
    });
    assert.equal(received.url, "/showcase/events/notifications?channel=news");
    assert.equal(received.headers["last-event-id"], undefined);
});

test("resumable streams send lastEventId as Last-Event-ID", async () => {
    const lastEventIds = [];
    await withStubServer((request, response) => {
        lastEventIds.push(request.headers["last-event-id"]);
        openStream(response);
        response.end();
    }, async (api) => {
        await collect(await api.watchNotifications({ lastEventId: "41" }));
        await collect(await api.watchNotifications({ lastEventId: "" }));
    });
    assert.deepEqual(lastEventIds, ["41", undefined]);
});

test("pre-stream non-success statuses reject with ApiError", async () => {
    await withStubServer((request, response) => {
        response.writeHead(401, { "Content-Type": "application/json" });
        response.end('{"error":"unauthorized"}');
    }, async (api) => {
        await assert.rejects(api.generateReport({ body: { query: "sales" } }), (error) => {
            assert.ok(error instanceof ApiError);
            assert.equal(error.response.statusCode, 401);
            assert.equal(new TextDecoder().decode(error.response.body), '{"error":"unauthorized"}');
            return true;
        });
    });
});

test("undeclared event names are skipped and retry is ignored", async () => {
    await withStubServer((request, response) => {
        openStream(response);
        response.write("retry: 10\n\n");
        response.write('event: unknown_future_event\ndata: {"anything":true}\n\n');
        response.write('data: {"percent":1}\n\n');
        response.end('event: progress\ndata: {"percent":2}\n\n');
    }, async (api) => {
        assert.deepEqual(await collect(await api.generateReport({ body: { query: "sales" } })), [
            { type: "progress", data: { percent: 2 } }
        ]);
    });
});

test("a declared event that fails to decode ends the stream with an error", async () => {
    let disconnected;
    await withStubServer((request, response) => {
        disconnected = clientDisconnected(response);
        openStream(response);
        response.write('event: progress\ndata: {"percent":3}\n\n');
        response.write("event: progress\ndata: {not json\n\n");
    }, async (api) => {
        const events = [];
        await assert.rejects(async () => {
            for await (const event of await api.generateReport({ body: { query: "sales" } })) {
                events.push(event);
            }
        }, SyntaxError);
        assert.deepEqual(events, [{ type: "progress", data: { percent: 3 } }]);
        assert.equal(await disconnected, true);
    });
});

/** Collects events until the stream ends with an error, which it returns along with the events. */
async function collectUntilError(stream) {
    const events = [];
    try {
        for await (const event of stream) {
            events.push(event);
        }
    } catch (error) {
        return { events, error };
    }
    assert.fail("the stream ended without an error");
}

test("a declared event missing a required field ends the stream with a TypeError", async () => {
    await withStubServer((request, response) => {
        openStream(response);
        response.write('event: row_ready\ndata: {"index":1,"value":"alpha"}\n\n');
        response.write('event: row_ready\ndata: {"index":2}\n\n');
        response.end('event: progress\ndata: {"percent":99}\n\n');
    }, async (api) => {
        const { events, error } = await collectUntilError(await api.generateReport({ body: { query: "sales" } }));
        assert.deepEqual(events, [{ type: "rowReady", data: { index: 1, value: "alpha" } }]);
        assert.ok(error instanceof TypeError);
        assert.equal(error.message, "row_ready.value is missing");
    });
});

test("a declared event with a wrongly typed field ends the stream with a TypeError", async () => {
    await withStubServer((request, response) => {
        openStream(response);
        response.end('event: completed\ndata: {"row_count":"1","completed_at":"2026-01-02T03:04:05.000Z"}\n\n');
    }, async (api) => {
        const { events, error } = await collectUntilError(await api.generateReport({ body: { query: "sales" } }));
        assert.deepEqual(events, []);
        assert.ok(error instanceof TypeError);
        assert.equal(error.message, "completed.row_count must be a number");
    });
    await withStubServer((request, response) => {
        openStream(response);
        response.end('event: notification\ndata: {"channel":"email","payload":{"id":"n1","subject":"Hi","body":"Hello","recipients":["a@example.com",2]},"visibility":"public"}\n\n');
    }, async (api) => {
        const { error } = await collectUntilError(await api.watchNotifications({}));
        assert.ok(error instanceof TypeError);
        assert.equal(error.message, "notification.payload.recipients[1] must be a string");
    });
    await withStubServer((request, response) => {
        openStream(response);
        response.end("event: progress\ndata: null\n\n");
    }, async (api) => {
        const { error } = await collectUntilError(await api.generateReport({ body: { query: "sales" } }));
        assert.ok(error instanceof TypeError);
        assert.equal(error.message, "progress must be an object");
    });
});

test("declared events accept unknown properties and absent or null optional fields", async () => {
    await withStubServer((request, response) => {
        openStream(response);
        response.end('event: row_ready\ndata: {"index":1,"value":"alpha","added_later":{"any":[1]}}\n\n');
    }, async (api) => {
        assert.deepEqual(await collect(await api.generateReport({ body: { query: "sales" } })), [
            { type: "rowReady", data: { index: 1, value: "alpha" } }
        ]);
    });
    await withStubServer((request, response) => {
        const email = '"payload":{"id":"n1","subject":"Hi","body":"Hello","recipients":[]},"visibility":"public"';
        openStream(response);
        response.write(`event: notification\ndata: {"channel":"email",${email}}\n\n`);
        response.write(`event: notification\ndata: {"channel":"email",${email},"sent_at":null}\n\n`);
        response.end('event: notification\ndata: {"channel":"future_channel","anything":1}\n\n');
    }, async (api) => {
        const messages = await collect(await api.watchNotifications({}));
        assert.deepEqual(messages.map(({ event }) => [event.data.objectType, event.data.sentAt]), [
            ["email", null],
            ["email", null],
            ["__garbage__", undefined]
        ]);
    });
});

test("a connection dropped mid-stream fails iteration", async () => {
    await withStubServer((request, response) => {
        openStream(response);
        response.write('event: progress\ndata: {"percent":5}\n\n', () => response.socket.destroy());
    }, async (api) => {
        const events = [];
        await assert.rejects(async () => {
            for await (const event of await api.generateReport({ body: { query: "sales" } })) {
                events.push(event);
            }
        });
        assert.deepEqual(events, [{ type: "progress", data: { percent: 5 } }]);
    });
});

test("breaking out of iteration closes the connection", async () => {
    let disconnected;
    await withStubServer((request, response) => {
        disconnected = clientDisconnected(response);
        openStream(response);
        response.write('event: progress\ndata: {"percent":6}\n\n');
    }, async (api) => {
        for await (const event of await api.generateReport({ body: { query: "sales" } })) {
            assert.deepEqual(event, { type: "progress", data: { percent: 6 } });
            break;
        }
        assert.equal(await disconnected, true);
    });
});

test("closing a stream before its first event is read closes the connection", async () => {
    let disconnected;
    await withStubServer((request, response) => {
        disconnected = clientDisconnected(response);
        openStream(response);
        response.write('event: progress\ndata: {"percent":6}\n\n');
    }, async (api) => {
        const iterator = (await api.generateReport({ body: { query: "sales" } }))[Symbol.asyncIterator]();
        assert.deepEqual(await iterator.return(), { done: true, value: undefined });
        assert.equal(await disconnected, true);
        assert.deepEqual(await iterator.next(), { done: true, value: undefined });
    });
});

test("closing a stream that waits for an event closes the connection", async () => {
    let disconnected;
    await withStubServer((request, response) => {
        disconnected = clientDisconnected(response);
        openStream(response);
    }, async (api) => {
        const iterator = (await api.generateReport({ body: { query: "sales" } }))[Symbol.asyncIterator]();
        const next = iterator.next();
        await iterator.return();
        assert.equal(await disconnected, true);
        assert.deepEqual(await next, { done: true, value: undefined });
    });
});

test("aborting the signal closes the connection and fails iteration", async () => {
    let disconnected;
    await withStubServer((request, response) => {
        disconnected = clientDisconnected(response);
        openStream(response);
        response.write('event: progress\ndata: {"percent":7}\n\n');
    }, async (api) => {
        const controller = new AbortController();
        const events = [];
        await assert.rejects(async () => {
            for await (const event of await api.generateReport({ body: { query: "sales" } }, controller.signal)) {
                events.push(event);
                controller.abort();
            }
        }, { name: "AbortError" });
        assert.deepEqual(events, [{ type: "progress", data: { percent: 7 } }]);
        assert.equal(await disconnected, true);
    });
});

test("aborting the signal before headers arrive rejects the call", async () => {
    await withStubServer(() => {}, async (api) => {
        const controller = new AbortController();
        const call = api.generateReport({ body: { query: "sales" } }, controller.signal);
        setTimeout(() => controller.abort(), 20);
        await assert.rejects(call, { name: "AbortError" });
    });
});

test("streams parse multi-line data, comments, CR, CRLF and chunk boundaries per WHATWG", async () => {
    await withStubServer(async (request, response) => {
        openStream(response);
        const chunks = [
            ": comment\r\n",
            "event: failed\r\ndata: {\"code\":\"multi\",\r\ndata:\"message\":\"line\"}\r\n\r\n",
            "event: failed\rdata:  {\"code\":\"cr\",\"message\":\"caf",
            Buffer.from("é", "utf8").subarray(0, 1),
            Buffer.from("é", "utf8").subarray(1),
            "\"}\r",
            "\n\r",
            "event: progress\r\ndata: {\"percent\":\r",
            "\ndata: 8}\r\n\r\n",
            "event: progress\n\n",
            "event:progress\ndata:{\"percent\":9}\n\n",
            "event: progress\ndata: {\"percent\":10}\n"
        ];
        for (const chunk of chunks) {
            response.write(chunk);
            await new Promise((resolve) => setTimeout(resolve, 5));
        }
        response.end();
    }, async (api) => {
        assert.deepEqual(await collect(await api.generateReport({ body: { query: "sales" } })), [
            { type: "failed", data: { code: "multi", message: "line" } },
            { type: "failed", data: { code: "cr", message: "café" } },
            { type: "progress", data: { percent: 8 } },
            { type: "progress", data: { percent: 9 } }
        ]);
    });
});

/** The shortest of a few times, in milliseconds, that a client takes to read one event with `size` characters of data. */
async function shortestReadingTime(size) {
    const chunk = new TextEncoder().encode("x".repeat(2048));
    const service = new ShowcaseEventStreamsApiService(new ApiClient({ baseUrl: "http://localhost", apiKey: "secret-key" }));
    const { fetch } = globalThis;
    let shortest = Infinity;
    try {
        for (let run = 0; run < 5; run += 1) {
            let remaining = size / chunk.length;
            globalThis.fetch = async () => new Response(new ReadableStream({
                start: (controller) => controller.enqueue(new TextEncoder().encode('event: row_ready\ndata: {"index":0,"value":"')),
                pull: (controller) => {
                    if (remaining > 0) {
                        remaining -= 1;
                        controller.enqueue(chunk);
                    } else {
                        controller.enqueue(new TextEncoder().encode('"}\n\n'));
                        controller.close();
                    }
                }
            }), { headers: { "Content-Type": "text/event-stream" } });
            const start = performance.now();
            const [event] = await collect(await service.generateReport({ body: { query: "sales" } }));
            shortest = Math.min(shortest, performance.now() - start);
            assert.equal(event.data.value.length, size);
        }
    } finally {
        globalThis.fetch = fetch;
    }
    return shortest;
}

test("the time to read an event grows in line with its size", async () => {
    await shortestReadingTime(1 << 18);
    const small = await shortestReadingTime(1 << 19);
    const large = await shortestReadingTime(1 << 22);
    // Eight times the size: about 8 times the time when it is in line with the size, about 64 when it is quadratic.
    assert.ok(large < small * 24, `8 times the size took ${(large / small).toFixed(1)} times the time (${small.toFixed(1)} ms, ${large.toFixed(1)} ms)`);
});

test("a CR that ends a chunk dispatches its event without waiting for the next chunk", async () => {
    let laterChunkSent = false;
    await withStubServer(async (request, response) => {
        openStream(response);
        response.write('event: progress\rdata: {"percent":40}\r\r');
        await new Promise((resolve) => setTimeout(resolve, 1000));
        laterChunkSent = true;
        response.end('event: progress\rdata: {"percent":41}\r\r');
    }, async (api) => {
        const events = [];
        for await (const event of await api.generateReport({ body: { query: "sales" } })) {
            events.push(event);
            // The server sends nothing more until the delay ends, so the event must already have arrived.
            assert.equal(laterChunkSent, false);
            break;
        }
        assert.deepEqual(events, [{ type: "progress", data: { percent: 40 } }]);
    });
});

test("objects with unknown fields and unknown enum values decode", () => {
    const project = decodeProject({ name: "Plant 1", status: "archived", owners: [], labels: {}, archived_by: "someone" });
    assert.equal(project.name, "Plant 1");
    assert.equal(project.status, "__garbage__");
    assert.equal("archived_by" in project, false);
});

test("an unknown variant keeps its full JSON and encodes back unchanged", () => {
    const json = { channel: "fax", payload: { list: [null, true, 1.5], snake_key: {} }, CamelKey: "a" };
    const envelope = decodeNotificationEnvelope(structuredClone(json));
    assert.equal(envelope.objectType, "__garbage__");
    assert.deepEqual(encodeNotificationEnvelope(envelope), json);
});

test("a dynamic object can have one name for its data", () => {
    const json = { extra: { kind: "text", extra: { text: "a" } }, same: { kind: "text", data: { text: "b" }, author: "c" } };
    const notes = decodeNotePair(structuredClone(json));
    assert.deepEqual([notes.extra.payload, notes.same.payload], [{ text: "a" }, { text: "b" }]);
    assert.deepEqual(encodeNotePair(notes), json);
});

test("a malformed variant is a decoding error", () => {
    const payload = { id: "e1", subject: "Hi", body: "Body", recipients: [] };
    assert.equal(decodeNotificationEnvelope({ channel: "email", visibility: "public", payload }).objectType, "email");
    for (const json of [
        { channel: "email", visibility: "public", payload: { ...payload, subject: 5 } },
        { channel: "email", visibility: "public", payload: {} },
        { channel: "email", visibility: "public" },
        { channel: "email", payload },
        { payload },
        { channel: 5 },
        [1],
        5,
        "email",
        null,
    ]) {
        assert.throws(() => decodeNotificationEnvelope(json), Error, JSON.stringify(json));
    }
});

const { TenantProjectApiService, ShowcaseSampleModelsApiService } = await import("../dist/generated/operations.js");

async function withRecordingServer(responseBody, run) {
    const receivedKeys = [];
    const server = http.createServer((request, response) => {
        receivedKeys.push(request.headers["idempotency-key"] ?? null);
        request.resume();
        request.on("end", () => {
            response.writeHead(200, { "Content-Type": "application/json" });
            response.end(responseBody);
        });
    });
    await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
    const client = new ApiClient({ baseUrl: `http://127.0.0.1:${server.address().port}`, apiKey: "secret-key" });
    try {
        await run(client);
        return receivedKeys;
    } finally {
        server.closeAllConnections();
        await new Promise((resolve) => server.close(resolve));
    }
}

test("idempotency key is sent and a retry sends the same key", async () => {
    const receivedKeys = await withRecordingServer('{"id":1}', async (client) => {
        const api = new TenantProjectApiService(client);
        const request = { tenantId: "t1", projectId: "p1", idempotencyKey: "intent-1" };
        await api.archive(request);
        await api.archive(request);
    });
    assert.deepEqual(receivedKeys, ["intent-1", "intent-1"]);
});

test("optional idempotency key is omitted when not given", async () => {
    const envelope = '{"channel":"email","visibility":"public","payload":{"id":"e1","subject":"Hi","body":"Body","recipients":[]}}';
    const receivedKeys = await withRecordingServer(envelope, async (client) => {
        const body = { objectType: "email", payload: { id: "e1", subject: "Hi", body: "Body", recipients: [] }, visibility: "public" };
        await new ShowcaseSampleModelsApiService(client).createNotification({ body });
    });
    assert.deepEqual(receivedKeys, [null]);
});

// The catalog's v1 client is generated next to the v2 client and shares its runtime, so one ApiClient serves both.
const { CatalogProductsApiService: CatalogProductsApiServiceV1 } = await import("../dist/generated/v1/operations.js");
const { CatalogProductsApiService, MetaInfoApiService } = await import("../dist/generated/operations.js");

/** Runs `run` against a server serving the catalog's `servedMajors` and the unversioned meta endpoint. */
async function withCatalogServer(servedMajors, run) {
    const routes = {
        "/api/meta": { majors: servedMajors },
        ...(servedMajors.includes(1) && {
            "/api/v1/products/p1": { id: "p1", name: "Lamp", price_cents: 1999 },
            "/api/v1/categories": [{ id: "c1", name: "Lighting" }],
        }),
        ...(servedMajors.includes(2) && {
            "/api/v2/products/p1": { id: "p1", title: "Lamp", price: { amount: "19.99", currency: "CAD" } },
            "/api/v2/categories": [{ id: "c1", name: "Lighting" }],
        }),
    };
    const server = http.createServer((request, response) => {
        const body = routes[request.url];
        response.writeHead(body ? 200 : 404, { "Content-Type": "application/json" });
        response.end(JSON.stringify(body ?? {}));
    });
    await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
    const baseUrl = `http://127.0.0.1:${server.address().port}`;
    try {
        const client = new ApiClient({ baseUrl });
        return await run({ v1: client, v2: client });
    } finally {
        server.closeAllConnections();
        await new Promise((resolve) => server.close(resolve));
    }
}

test("v1 and v2 clients read their own product shape side by side", async () => {
    await withCatalogServer([1, 2], async ({ v1, v2 }) => {
        const productV1 = (await new CatalogProductsApiServiceV1(v1).get_({ productId: "p1" })).value;
        const productV2 = (await new CatalogProductsApiService(v2).get_({ productId: "p1" })).value;

        assert.deepEqual(productV1, { id: "p1", name: "Lamp", priceCents: 1999 });
        assert.deepEqual(productV2, { id: "p1", title: "Lamp", price: { amount: "19.99", currency: "CAD" } });
    });
});

test("an operation shared by both majors is served under each", async () => {
    await withCatalogServer([1, 2], async ({ v1, v2 }) => {
        assert.deepEqual((await new CatalogProductsApiServiceV1(v1).listCategories({})).value, [{ id: "c1", name: "Lighting" }]);
        assert.deepEqual((await new CatalogProductsApiService(v2).listCategories({})).value, [{ id: "c1", name: "Lighting" }]);
    });
});

const { QueryClient } = await import("@tanstack/react-query");
const queriesV1 = await import("../dist/generated/v1/tanstack-query.js");
const queriesV2 = await import("../dist/generated/tanstack-query.js");

test("one QueryClient keeps the data of both majors apart", async () => {
    await withCatalogServer([1, 2], async ({ v1, v2 }) => {
        const queryClient = new QueryClient();
        const request = { productId: "p1" };

        const productV2 = await queryClient.fetchQuery(queriesV2.catalogProductsGetQueryOptions(new CatalogProductsApiService(v2), request));
        const productV1 = await queryClient.fetchQuery({
            ...queriesV1.catalogProductsGetQueryOptions(new CatalogProductsApiServiceV1(v1), request),
            staleTime: Infinity
        });

        assert.equal(productV2.value.title, "Lamp");
        assert.equal(productV1.value.name, "Lamp");
    });
});

test("an app's key prefix tells clients of one API apart", async () => {
    const queryClient = new QueryClient();
    const product = (title) => ({ get_: async () => ({ value: { id: "p1", title } }) });
    const title = async (api, keyPrefix) => (await queryClient.fetchQuery({
        ...queriesV2.catalogProductsGetQueryOptions(api, { productId: "p1" }, keyPrefix),
        staleTime: Infinity
    })).value.title;

    assert.equal(await title(product("Shop"), ["shop"]), "Shop");
    assert.equal(await title(product("Outlet"), ["outlet"]), "Outlet");
    assert.equal(await title(product("Changed"), ["shop"]), "Shop");

    await queryClient.invalidateQueries({ queryKey: ["shop"] });
    assert.equal(queryClient.getQueryState(queriesV2.catalogProductsGetKey({ productId: "p1" }, ["shop"])).isInvalidated, true);
    assert.equal(queryClient.getQueryState(queriesV2.catalogProductsGetKey({ productId: "p1" }, ["outlet"])).isInvalidated, false);

    const { mutationKey } = queriesV2.adminUserCreateMutationOptions({}, ["shop"]);
    assert.equal(mutationKey[0], "shop");
});

test("statuses that only clients accept are accepted, also by queries", async () => {
    const server = http.createServer((request, response) => {
        response.writeHead(request.url === "/missing" ? 404 : 410, { "Content-Type": "application/json" }).end('{"results":[],"count":0}');
    });
    await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
    const origin = `http://127.0.0.1:${server.address().port}`;
    try {
        const api = new ShowcaseSampleModelsApiService(new ApiClient());
        const query = (path) => new QueryClient().fetchQuery(queriesV2.showcaseSampleModelsFollowRuntimeUrlQueryOptions(api, { requestUrl: `${origin}${path}` }));

        const { value, response } = await api.followRuntimeUrl({ requestUrl: `${origin}/missing` });
        assert.deepEqual([value.count, response.statusCode], [0, 404]);
        assert.equal((await query("/missing")).response.statusCode, 404);
        await assert.rejects(api.followRuntimeUrl({ requestUrl: `${origin}/gone` }), (error) => error.response.statusCode === 410);
        await assert.rejects(query("/gone"), (error) => error.response.statusCode === 410);
    } finally {
        server.closeAllConnections();
        await new Promise((resolve) => server.close(resolve));
    }
});

test("the app picks the newest major the server reports", async () => {
    async function productName({ v1, v2 }) {
        const meta = (await new MetaInfoApiService(v2).get_({})).value;
        if (meta.majors.includes(2)) {
            return `${(await new CatalogProductsApiService(v2).get_({ productId: "p1" })).value.title} (v2)`;
        }
        return `${(await new CatalogProductsApiServiceV1(v1).get_({ productId: "p1" })).value.name} (v1)`;
    }

    assert.equal(await withCatalogServer([1], productName), "Lamp (v1)");
    assert.equal(await withCatalogServer([1, 2], productName), "Lamp (v2)");
});

test("patched fields convert nested objects, enums and dictionaries to their wire form and back", () => {
    const patch = {
        name: { state: "unmodified" },
        status: { state: "modified", value: "active" },
        owners: { state: "modified", value: [{ id: 1, name: "Ada" }] },
        labels: { state: "modified", value: { team: "core", old: null } }
    };
    const wire = { status: "active", owners: [{ id: 1, name: "Ada" }], labels: { team: "core", old: null } };
    assert.deepEqual(encodePatchedProject(patch), wire);
    assert.deepEqual(decodePatchedProject(wire), patch);
    const deletion = { ...patch, owners: { state: "modified", value: null } };
    assert.deepEqual(encodePatchedProject(deletion), { ...wire, owners: null });
    assert.deepEqual(decodePatchedProject({ ...wire, owners: null }), deletion);
});
