import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import http from "node:http";
import net from "node:net";
import { setTimeout as sleep } from "node:timers/promises";
import { setFlagsFromString } from "node:v8";
import { runInNewContext } from "node:vm";
import express from "express";
import WebSocketClient from "ws";
import { attachGeneratedWebSockets, registerGeneratedRoutes } from "./dist/index.js";
import { createGeneratedEventStreamAbortController, parseDouble, parseJsonBody, sendGeneratedEventStream } from "./dist/generated/runtime.js";
import { chatProbe, createApp, integration, notificationStreamProbe, patchHandlerCalls } from "./dist/server.js";

const app = createApp(undefined, { maxMessageBytes: 1024 });
const server = app.listen(0);
await new Promise((resolve) => server.once("listening", resolve));
attachGeneratedWebSockets(server, app);

/** Reads a whole response with node:http, which reports whether the server ended it or aborted the connection. */
function rawGet(url, headers = {}) {
    return new Promise((resolve, reject) => {
        http.get(url, { headers }, (response) => {
            let text = "";
            response.setEncoding("utf8");
            response.on("data", (chunk) => { text += chunk; });
            response.on("error", () => undefined);
            response.on("close", () => resolve({ status: response.statusCode, headers: response.headers, text, complete: response.complete }));
        }).on("error", reject);
    });
}

/** Reads a response body as the server framed it, until the server closes the connection. */
function framedBody(port, path, headers = {}) {
    return new Promise((resolve, reject) => {
        const socket = net.connect(port, "127.0.0.1", () => {
            socket.write([`GET ${path} HTTP/1.1`, "Host: localhost", "Connection: close", ...Object.entries(headers).map(([name, value]) => `${name}: ${value}`), "", ""].join("\r\n"));
        });
        let text = "";
        socket.setEncoding("utf8");
        socket.on("data", (chunk) => { text += chunk; });
        socket.once("error", reject);
        socket.once("close", () => resolve(text.slice(text.indexOf("\r\n\r\n") + 4)));
    });
}

/** Waits as long as it takes; a condition that never holds fails the test after a minute. */
async function waitFor(condition) {
    const deadline = Date.now() + 60_000;
    while (!condition()) {
        assert.ok(Date.now() < deadline, `Never happened: ${condition}`);
        await sleep(10);
    }
}

/** A `roundtrip.header.<name>.<value>` subprotocol entry, which carries a header the way browsers must. */
function headerProtocol(name, value) {
    return `roundtrip.header.${Buffer.from(name).toString("base64url")}.${Buffer.from(value).toString("base64url")}`;
}

/** Opens a channel whose server only pings when the test calls `ping`, so that the speed of the machine makes no difference. */
async function connectWithPings(url, options) {
    const { setInterval } = globalThis;
    let ping;
    globalThis.setInterval = (callback, milliseconds, ...values) => {
        if (milliseconds !== 15_000) {
            return setInterval(callback, milliseconds, ...values);
        }
        ping = callback;
        return undefined;
    };
    try {
        const channel = await connect(url, options);
        return { ...channel, ping };
    } finally {
        globalThis.setInterval = setInterval;
    }
}

/**
 * Opens a channel with the `ws` client, which can send real headers, binary frames and skip pongs.
 * Rejects with the status and body of a refused handshake.
 */
function connect(url, { protocols = [], headers = {}, autoPong = true } = {}) {
    return new Promise((resolve, reject) => {
        const socket = new WebSocketClient(url, protocols, { headers, autoPong });
        const received = [];
        let pings = 0;
        socket.on("ping", () => { pings += 1; });
        socket.on("message", (data) => received.push(data.toString()));
        const closed = new Promise((resolveClose) => socket.once("close", (code, reason) => resolveClose({ code, reason: reason.toString() })));
        socket.once("open", () => resolve({ socket, received, closed, pings: () => pings }));
        socket.once("unexpected-response", (_request, response) => {
            let body = "";
            response.setEncoding("utf8");
            response.on("data", (chunk) => { body += chunk; });
            response.on("end", () => reject({ status: response.statusCode, body }));
        });
        socket.once("error", reject);
    });
}

/** Sends a raw upgrade request and reads whatever the server writes until it closes the socket. */
function rawUpgrade(port, path) {
    return new Promise((resolve, reject) => {
        const request = http.get({ port, path, headers: { Connection: "Upgrade", Upgrade: "websocket", "Sec-WebSocket-Version": "13", "Sec-WebSocket-Key": "dGhlIHNhbXBsZSBub25jZQ==" } });
        request.on("response", (response) => {
            let body = "";
            response.setEncoding("utf8");
            response.on("data", (chunk) => { body += chunk; });
            response.on("end", () => response.socket.once("close", () => resolve({ status: response.statusCode, body })));
        });
        request.on("upgrade", () => reject(new Error("Unexpected upgrade")));
        request.on("error", reject);
    });
}

/** Streams `count` events and measures how much the heap grows, in bytes, while the stream is still open. */
async function heapGrowthOfOpenStream(count) {
    setFlagsFromString("--expose-gc");
    const collectGarbage = runInNewContext("gc");
    const usedHeap = () => {
        collectGarbage();
        return process.memoryUsage().heapUsed;
    };
    let growth;
    async function* events() {
        yield 0;
        const before = usedHeap();
        for (let index = 1; index < count; index += 1) {
            yield index;
        }
        await sleep(10);
        growth = usedHeap() - before;
    }
    const streams = http.createServer((_request, response) => {
        const controller = createGeneratedEventStreamAbortController(response);
        void sendGeneratedEventStream(response, { status: 200, headers: {}, value: events() }, controller, 15_000, (index) => ({ event: "tick", data: `${index}` }));
    }).listen(0);
    await new Promise((resolve) => streams.once("listening", resolve));
    await new Promise((resolve, reject) => {
        http.get(`http://127.0.0.1:${streams.address().port}`, (response) => response.resume().once("end", resolve)).once("error", reject);
    });
    streams.close();
    return growth;
}

try {
    for (const [json, double] of [["1.5", 1.5], ["2", 2], ["1e16", 1e16], ["9007199254740993", 9007199254740992], ["-12345678901234567890", -12345678901234567000]]) {
        assert.equal(parseDouble(parseJsonBody(json)), double, json);
    }
    assert.throws(() => parseDouble(parseJsonBody("1e400")), /outside the supported range/);
    assert.throws(() => parseDouble(parseJsonBody(`1${"0".repeat(400)}`)), /outside the supported range/);

    // A leak of one promise reaction per event is about 5 MB here.
    const growth = await heapGrowthOfOpenStream(20_000);
    assert.ok(growth < 2_000_000, `an open event stream must not use memory for the events it already sent, but grew by ${growth} bytes`);

    const address = server.address();
    const base = `http://127.0.0.1:${address.port}`;
    const profileId = "550E8400-E29B-41D4-A716-446655440000";
    const authorization = { authorization: "Bearer future-user" };

    const unauthorized = await fetch(`${base}/profiles/${profileId}`);
    assert.equal(unauthorized.status, 401);
    assert.deepEqual(await unauthorized.json(), { code: "AUTH_REQUIRED" });

    const profile = await fetch(`${base}/profiles/${profileId}?fields=biography`, { headers: authorization });
    assert.equal(profile.status, 200);
    assert.equal(profile.headers.get("x-profile-owner"), "future-user");
    assert.equal(
        await profile.text(),
        `{"id":"${profileId}","first_name":"Ada","biography":null,"created_at":"2026-09-21T12:34:56.000Z"}`
    );

    const omitted = await fetch(`${base}/profiles/${profileId}?fields=omit-biography`, { headers: authorization });
    assert.equal(omitted.status, 200);
    assert.equal(
        await omitted.text(),
        `{"id":"${profileId}","first_name":"Ada","created_at":"2026-09-21T12:34:56.000Z"}`
    );

    const invalidUUID = await fetch(`${base}/profiles/not-a-uuid`, { headers: authorization });
    assert.equal(invalidUUID.status, 400);
    assert.deepEqual(await invalidUUID.json(), { code: "GENERATED_INPUT" });

    const invalidRule = await fetch(`${base}/profiles/${profileId}?fields=private-payment`, { headers: authorization });
    assert.equal(invalidRule.status, 400);
    assert.deepEqual(await invalidRule.json(), { code: "GENERATED_INPUT" });

    const missing = await fetch(`${base}/profiles/${profileId}?fields=missing`, { headers: authorization });
    assert.equal(missing.status, 404);
    assert.deepEqual(await missing.json(), { code: "PROFILE_NOT_FOUND" });

    const invalidOutput = await fetch(`${base}/profiles/${profileId}?fields=invalid-output`, { headers: authorization });
    assert.equal(invalidOutput.status, 500);
    assert.equal(invalidOutput.headers.get("x-profile-owner"), null);
    assert.deepEqual(await invalidOutput.json(), { code: "GENERATED_OUTPUT" });

    const patchRequest = (headers) => fetch(`${base}/profiles/${profileId}`, {
        method: "PATCH",
        headers: { ...authorization, "content-type": "application/json", ...headers },
        body: '{"first_name":"Grace","biography":null}'
    });
    const patch = await patchRequest({ "idempotency-key": "patch-1" });
    assert.equal(patch.status, 200);
    assert.equal(patch.headers.get("x-idempotency-key"), "patch-1");
    assert.equal(await patch.text(), '{"first_name":"Grace","biography":null}');

    // A retry carries the same key, which the handler sees again to recognize the repeated request.
    const retriedPatch = await patchRequest({ "idempotency-key": "patch-1" });
    assert.equal(retriedPatch.status, 200);
    assert.equal(retriedPatch.headers.get("x-idempotency-key"), "patch-1");

    const patchCountBeforeMissingKey = patchHandlerCalls.count;
    const missingKey = await patchRequest({});
    assert.equal(missingKey.status, 400);
    assert.deepEqual(await missingKey.json(), { code: "GENERATED_INPUT" });
    assert.equal(patchHandlerCalls.count, patchCountBeforeMissingKey);

    const ledgerBody = `{"entries":[{"entry_name":"charge","amount":9223372036854775807,"captured_at":"2026-09-21T12:34:56Z","evidence":"AQID"}],"totals":{"gross":18446744073709551615}}`;
    const ledger = await fetch(`${base}/profiles/${profileId}/ledger`, {
        method: "POST",
        headers: { ...authorization, "content-type": "application/json" },
        body: ledgerBody
    });
    assert.equal(ledger.status, 200, await ledger.clone().text());
    assert.equal(
        await ledger.text(),
        '{"entries":[{"entry_name":"charge","amount":9223372036854775807,"captured_at":"2026-09-21T12:34:56.000Z","evidence":"AQID"}],"totals":{"gross":18446744073709551615}}'
    );

    const photo = new FormData();
    photo.append("file", new Blob([new Uint8Array([0, 255, 1])], { type: "image/png" }), "profile.png");
    photo.append("metadata", new Blob(["profile"], { type: "application/json" }));
    const uploaded = await fetch(`${base}/profiles/${profileId}/photo`, {
        method: "POST",
        headers: authorization,
        body: photo
    });
    assert.equal(uploaded.status, 201);
    assert.equal(uploaded.headers.get("x-profile-owner"), "future-user");
    assert.equal(uploaded.headers.get("x-middleware-order"), "auth,context,upload,handler");
    assert.deepEqual(await uploaded.json(), { profile_id: profileId, byte_count: 3 });

    const incompletePhoto = new FormData();
    incompletePhoto.append("file", new Blob([new Uint8Array([1])], { type: "image/png" }), "profile.png");
    const incompleteUpload = await fetch(`${base}/profiles/${profileId}/photo`, {
        method: "POST",
        headers: authorization,
        body: incompletePhoto
    });
    assert.equal(incompleteUpload.status, 400);
    assert.deepEqual(await incompleteUpload.json(), { code: "GENERATED_INPUT" });

    const invalidPhoto = new FormData();
    invalidPhoto.append("file", new Blob(["not-an-image"], { type: "text/plain" }), "profile.txt");
    invalidPhoto.append("metadata", "profile");
    const rejectedUpload = await fetch(`${base}/profiles/${profileId}/photo`, {
        method: "POST",
        headers: authorization,
        body: invalidPhoto
    });
    assert.equal(rejectedUpload.status, 415);
    assert.deepEqual(await rejectedUpload.json(), { code: "UPLOAD_REJECTED" });

    const boundary = "future-receipt-boundary";
    const receiptText = `--${boundary}\r\nContent-Disposition: form-data; name="receipt"\r\n\r\nfirst\r\n--${boundary}\r\nContent-Disposition: form-data; name="receipt"\r\n\r\nsecond\r\n--${boundary}--\r\n`;
    const receiptBytes = new TextEncoder().encode(receiptText);
    const receipts = await fetch(`${base}/receipts/raw`, {
        method: "POST",
        headers: { "content-type": `multipart/form-data; boundary=${boundary}` },
        body: receiptBytes
    });
    assert.equal(receipts.status, 200);
    assert.deepEqual(new Uint8Array(await receipts.arrayBuffer()), receiptBytes);

    const notifications = await rawGet(`${base}/showcase/events/notifications`, { "last-event-id": "41" });
    assert.equal(notifications.status, 200);
    assert.equal(notifications.complete, true);
    assert.equal(notifications.headers["content-type"], "text/event-stream");
    assert.equal(notifications.headers["cache-control"], "no-cache");
    assert.equal(notifications.headers["x-accel-buffering"], "no");
    assert.equal(notifications.text, [
        "event: notification",
        "id: 42",
        'data: {"channel":"email","payload":{"id":"550e8400-e29b-41d4-a716-446655440000","subject":"Welcome","body":"Hello","recipients":["ada@example.com"]},"visibility":"public","sent_at":"2026-09-21T12:34:56.000Z"}',
        "",
        "event: heartbeat",
        "id: 43",
        "data:",
        "",
        ""
    ].join("\n"));

    // Only this server sends comments while the test runs. They come first, because its interval is shorter than the handler's delay.
    const keepAliveServer = createApp(20).listen(0);
    await new Promise((resolve) => keepAliveServer.once("listening", resolve));
    const keepAlive = await rawGet(`http://127.0.0.1:${keepAliveServer.address().port}/showcase/events/notifications?channel=slow`);
    keepAliveServer.close();
    assert.match(keepAlive.text, /^: keep-alive\n\n(: keep-alive\n\n)*event: heartbeat\nid: 1\ndata:\n\n$/);

    const invalidNotification = await rawGet(`${base}/showcase/events/notifications?channel=invalid`, { "last-event-id": "7" });
    assert.equal(invalidNotification.status, 200);
    assert.equal(invalidNotification.text, "event: heartbeat\nid: 8\ndata:\n\n");
    assert.equal(invalidNotification.complete, false);
    await waitFor(() => notificationStreamProbe.finished);

    // `URLSession` takes a connection that closes between two chunks for the end of the response, so an aborted
    // stream closes it inside a chunk, after the events already written.
    assert.equal(await framedBody(address.port, "/showcase/events/notifications?channel=invalid", { "Last-Event-ID": "7" }), "1e\r\nevent: heartbeat\nid: 8\ndata:\n\n\r\n1\r\n");
    assert.match(await framedBody(address.port, "/showcase/events/notifications"), /\n\n\r\n0\r\n\r\n$/);

    const liveClient = new AbortController();
    const live = await fetch(`${base}/showcase/events/notifications?channel=live`, { signal: liveClient.signal });
    const liveReader = live.body.getReader();
    let liveText = "";
    while (!liveText.endsWith("\n\n")) {
        liveText += new TextDecoder().decode((await liveReader.read()).value);
    }
    assert.equal(liveText, "event: heartbeat\nid: 1\ndata:\n\n");
    liveClient.abort();
    await waitFor(() => notificationStreamProbe.cancelled && notificationStreamProbe.finished);

    const reportUnauthorized = await fetch(`${base}/showcase/events/reports`, {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: '{"query":"sales"}'
    });
    assert.equal(reportUnauthorized.status, 401);
    assert.deepEqual(await reportUnauthorized.json(), { code: "AUTH_REQUIRED" });

    const reportForbidden = await fetch(`${base}/showcase/events/reports`, {
        method: "POST",
        headers: { ...authorization, "content-type": "application/json" },
        body: '{"query":"forbidden"}'
    });
    assert.equal(reportForbidden.status, 403);
    assert.deepEqual(await reportForbidden.json(), { code: "FORBIDDEN" });

    const report = await fetch(`${base}/showcase/events/reports`, {
        method: "POST",
        headers: { ...authorization, "content-type": "application/json" },
        body: '{"query":"sales","row_limit":2}'
    });
    assert.equal(report.status, 200);
    assert.equal(await report.text(), [
        "event: progress",
        'data: {"percent":0.5}',
        "",
        "event: row_ready",
        'data: {"index":9223372036854775806,"value":"sales-0"}',
        "",
        "event: row_ready",
        'data: {"index":9223372036854775807,"value":"sales-1"}',
        "",
        "event: completed",
        'data: {"row_count":2,"completed_at":"2026-09-21T12:34:56.000Z"}',
        "",
        ""
    ].join("\n"));

    const failedReport = await fetch(`${base}/showcase/events/reports`, {
        method: "POST",
        headers: { ...authorization, "content-type": "application/json" },
        body: '{"query":"unavailable"}'
    });
    assert.equal(failedReport.status, 200);
    assert.equal(await failedReport.text(), [
        "event: progress",
        'data: {"percent":0.5}',
        "",
        "event: failed",
        'data: {"code":"SOURCE_UNAVAILABLE","message":"The report source is unavailable"}',
        "",
        ""
    ].join("\n"));

    // Message channels. A browser carries every header, Authorization included, in subprotocol entries after `roundtrip`.
    const chatUrl = `ws://127.0.0.1:${address.port}/showcase/rooms/lobby/chat`;
    const browserProtocols = ["roundtrip", headerProtocol("Authorization", "Bearer future-user"), headerProtocol("X-Client-Version", "2.1.0")];
    const browser = new WebSocket(`${chatUrl}?nickname=ada`, browserProtocols);
    const browserMessages = [];
    browser.addEventListener("message", (event) => browserMessages.push(JSON.parse(event.data)));
    const browserClosed = new Promise((resolve) => browser.addEventListener("close", (event) => resolve({ code: event.code, reason: event.reason })));
    await new Promise((resolve, reject) => {
        browser.addEventListener("open", resolve, { once: true });
        browser.addEventListener("error", reject, { once: true });
    });
    assert.equal(browser.protocol, "roundtrip");
    assert.equal(chatProbe.clientVersion, "2.1.0");
    assert.equal(chatProbe.order, "auth,context,handler");

    browser.send(JSON.stringify({ type: "say", data: { request_id: "r1", text: "hello" } }));
    await waitFor(() => browserMessages.length === 2);
    assert.deepEqual(browserMessages[0], { type: "accepted", data: { request_id: "r1", message_id: "message-1" } });
    assert.equal(browserMessages[1].type, "message");
    assert.deepEqual({ ...browserMessages[1].data, sent_at: undefined }, { message_id: "message-1", author: "ada", text: "hello", sent_at: undefined });
    assert.ok(!Number.isNaN(Date.parse(browserMessages[1].data.sent_at)));

    // An undeclared type is skipped; a data-less message carries no `data`.
    browser.send(JSON.stringify({ type: "wave", data: 1 }));
    browser.send(JSON.stringify({ type: "typing" }));
    browser.send(JSON.stringify({ type: "say", data: { request_id: "r2", text: "  " } }));
    await waitFor(() => browserMessages.length === 4);
    assert.deepEqual(browserMessages[2], { type: "member_typing", data: { nickname: "ada" } });
    assert.deepEqual(browserMessages[3], { type: "rejected", data: { request_id: "r2", reason: "Message text is blank" } });

    browser.send(JSON.stringify({ type: "say", data: { request_id: "r3", text: "/close" } }));
    assert.deepEqual(await browserClosed, { code: 1000, reason: "" });
    assert.deepEqual(browserMessages[4], { type: "room_closing" });
    await waitFor(() => chatProbe.finished);

    // A header the request really carries wins over a subprotocol entry; a native client may offer no subprotocol.
    const overridden = await connect(chatUrl, {
        protocols: ["roundtrip", headerProtocol("Authorization", "Bearer intruder"), headerProtocol("X-Client-Version", "entry")],
        headers: { Authorization: "Bearer future-user", "X-Client-Version": "header" }
    });
    assert.equal(overridden.socket.protocol, "roundtrip");
    assert.equal(chatProbe.clientVersion, "header");
    overridden.socket.close(1000);
    await overridden.closed;
    // A page cannot forge the headers that browsers and proxies set.
    await new Promise((resolve, reject) => {
        const upgradeServer = http.createServer();
        attachGeneratedWebSockets(upgradeServer, (request, response) => {
            const forged = Object.entries(request.headers).filter(([, value]) => value === "forged").map(([name]) => name);
            response.end();
            upgradeServer.close();
            try {
                assert.deepEqual(forged, ["x-tenant-id"]);
                resolve();
            } catch (error) {
                reject(error);
            }
        });
        upgradeServer.listen(0, () => {
            const names = ["Cookie", "Origin", "Forwarded", "X-Forwarded-For", "x-real-ip", "Sec-Fetch-Site", "Proxy-Authorization", "X-Tenant-Id"];
            const protocols = ["roundtrip", ...names.map((name) => headerProtocol(name, "forged"))];
            connect(`ws://127.0.0.1:${upgradeServer.address().port}/`, { protocols }).catch(() => undefined);
        });
    });
    const native = await connectWithPings(chatUrl, { headers: { Authorization: "Bearer future-user" } });
    assert.equal(native.socket.protocol, "");
    assert.equal(chatProbe.clientVersion, undefined);
    native.socket.send(JSON.stringify({ type: "typing" }));
    await waitFor(() => native.received.length === 1);
    assert.equal(native.received[0], '{"type":"member_typing","data":{"nickname":"anonymous"}}');
    // A client that answers each ping stays connected. It answers before it sends its next message, so the reply shows that
    // the server has the answer.
    for (const count of [1, 2, 3]) {
        native.ping();
        await waitFor(() => native.pings() === count);
        native.socket.send(JSON.stringify({ type: "typing" }));
        await waitFor(() => native.received.length === 1 + count);
    }
    native.socket.close(1000);
    assert.equal((await native.closed).code, 1000);
    await waitFor(() => chatProbe.cancelled && chatProbe.finished);

    // Before the upgrade, a channel route answers like any other route.
    await assert.rejects(connect(chatUrl, { protocols: ["roundtrip"] }), { status: 401, body: '{"code":"AUTH_REQUIRED"}' });
    await assert.rejects(connect(chatUrl, { protocols: ["roundtrip", headerProtocol("Authorization", "Bearer intruder")] }), { status: 401 });
    const unknownUpgrade = await rawUpgrade(address.port, "/showcase/rooms/lobby/unknown");
    assert.equal(unknownUpgrade.status, 404);
    const notUpgraded = await fetch(`${base}/showcase/rooms/lobby/chat`, { headers: authorization });
    assert.equal(notUpgraded.status, 426);
    assert.equal(notUpgraded.headers.get("upgrade"), "websocket");

    // Java's HttpClient offers `h2c` with every request. Servers ignore the offer and answer the request, on the same connection.
    const agent = new http.Agent({ keepAlive: true, maxSockets: 1 });
    for (const reused of [false, true, true]) {
        const offered = await new Promise((resolve, reject) => {
            const request = http.request(`${base}/profiles/${profileId}/ledger`, {
                method: "POST",
                agent,
                headers: {
                    ...authorization,
                    "content-type": "application/json",
                    connection: "Upgrade, HTTP2-Settings, keep-alive",
                    upgrade: "h2c",
                    "http2-settings": "AAEAAEAAAAIAAAABAAMAAABkAAQBAAAAAAUAAEAA"
                }
            }, (response) => {
                let body = "";
                response.setEncoding("utf8");
                response.on("data", (chunk) => { body += chunk; });
                response.on("end", () => resolve({ status: response.statusCode, body, reused: request.reusedSocket }));
            });
            request.on("error", reject);
            // Whitespace makes the body larger than one read of the socket.
            request.end(" ".repeat(90_000) + ledgerBody);
        });
        assert.deepEqual(offered, { status: 200, body: ledgerBody.replace("56Z", "56.000Z"), reused });
    }
    agent.destroy();

    // Invalid frames close the channel and cancel the handler's sequence.
    const authorized = { protocols: ["roundtrip", headerProtocol("Authorization", "Bearer future-user")] };
    for (const [frame, code] of [
        [Buffer.from("{}"), 1003],
        ["not json", 1007],
        ["[1]", 1007],
        ['{"data":{}}', 1007],
        ['{"type":"say","data":{"request_id":"r1","text":1}}', 1007],
        ['{"type":"say"}', 1007],
        [JSON.stringify({ type: "say", data: { request_id: "r1", text: "x".repeat(1024) } }), 1009]
    ]) {
        const channel = await connect(chatUrl, authorized);
        channel.socket.send(frame, { binary: Buffer.isBuffer(frame) });
        assert.equal((await channel.closed).code, code, String(frame));
        await waitFor(() => chatProbe.cancelled && chatProbe.finished);
    }

    // A client that disconnects or stops answering pings ends the channel.
    const dropped = await connect(chatUrl, authorized);
    dropped.socket.terminate();
    await waitFor(() => chatProbe.cancelled && chatProbe.finished);
    const silent = await connectWithPings(chatUrl, { ...authorized, autoPong: false });
    silent.ping();
    await waitFor(() => silent.pings() === 1);
    silent.ping();
    assert.equal((await silent.closed).code, 1006);
    await waitFor(() => chatProbe.cancelled && chatProbe.finished);

    // Limits, handler failures and invalid server messages, with handlers of the test's own.
    const probe = { finalized: false };
    const custom = express();
    registerGeneratedRoutes(custom, {
        showcaseWebSocketsChat: async (input, _context, incoming, signal) => {
            switch (input.roomId) {
                case "forbidden":
                    throw new Error("Forbidden room");
                case "not-iterable":
                    return { not: "iterable" };
                case "idle":
                    return (async function* () {
                        await new Promise((resolve) => signal.addEventListener("abort", resolve, { once: true }));
                    })();
                default:
                    return (async function* () {
                        try {
                            for await (const message of incoming) {
                                if (input.roomId === "throws") throw new Error("boom");
                                yield message.type === "typing" ? { type: "memberTyping", data: { nickname: 7 } } : message;
                            }
                        } finally {
                            probe.finalized = true;
                        }
                    })();
            }
        }
    }, undefined, { integration, messageChannels: { bufferSize: 2 } });
    custom.use((error, _request, response, _next) => {
        response.status(error.message === "Forbidden room" ? 403 : 500).json({ code: error.name });
    });
    const customServer = custom.listen(0);
    await new Promise((resolve) => customServer.once("listening", resolve));
    attachGeneratedWebSockets(customServer, custom);
    try {
        const customUrl = (room) => `ws://127.0.0.1:${customServer.address().port}/showcase/rooms/${room}/chat`;
        await assert.rejects(connect(customUrl("forbidden"), authorized), { status: 403, body: '{"code":"Error"}' });
        await assert.rejects(connect(customUrl("not-iterable"), authorized), { status: 500, body: '{"code":"GeneratedValidationError"}' });

        const idle = await connect(customUrl("idle"), authorized);
        for (let index = 0; index < 3; index += 1) {
            idle.socket.send('{"type":"typing"}');
        }
        assert.deepEqual(await idle.closed, { code: 1008, reason: "Too many buffered messages" });

        for (const [room, code] of [["invalid-output", 1011], ["throws", 1011]]) {
            probe.finalized = false;
            const channel = await connect(customUrl(room), authorized);
            channel.socket.send('{"type":"typing"}');
            assert.equal((await channel.closed).code, code, room);
            await waitFor(() => probe.finalized);
        }
    } finally {
        customServer.closeAllConnections();
        await new Promise((resolve, reject) => customServer.close((error) => error ? reject(error) : resolve()));
    }

    // Every generated server reads these requests the same way.
    const parameterCases = JSON.parse(await readFile(new URL("../parameter-cases.json", import.meta.url), "utf8"));
    const failedCases = [];
    for (const { name, target, headers = [], status, expected = {} } of parameterCases) {
        const lines = {};
        for (const [header, value] of headers) {
            (lines[header] ??= []).push(value);
        }
        const response = await rawGet(`http://127.0.0.1:${server.address().port}${target}`, lines);
        const body = response.status === 200 ? JSON.parse(response.text) : {};
        const received = Object.fromEntries(Object.keys(expected).map((key) => [key, body[key] ?? null]));
        try {
            assert.deepEqual({ status: response.status, ...received }, { status, ...expected });
        } catch (error) {
            failedCases.push(`${name}: ${error.message}`);
        }
    }
    assert.deepEqual(failedCases, []);

    // Operations may name the same placeholder differently, or have a fixed segment where another has a placeholder.
    for (const [method, path, expected] of [
        ["GET", "/showcase/routes/users/a", { operation: "getUser", values: ["a"] }],
        ["DELETE", "/showcase/routes/users/a", { operation: "deleteUser", values: ["a"] }],
        ["GET", "/showcase/routes/users/a/posts", { operation: "listPosts", values: ["a"] }],
        ["GET", "/showcase/routes/users/a/posts/b", { operation: "getPost", values: ["a", "b"] }],
        ["GET", "/showcase/routes/users/me", { operation: "getMe", values: [] }],
        ["GET", "/showcase/routes/users/me/posts", { operation: "listPosts", values: ["me"] }],
        ["GET", "/showcase/routes/users/me/posts/b", { operation: "getPost", values: ["me", "b"] }],
        ["GET", "/showcase/routes/teams/my%20team/photos", { operation: "getMyTeamSection", values: ["photos"] }],
        ["GET", "/showcase/routes/teams/my%20team/photos/1", { operation: "getTeamEntry", values: ["my team", "photos", "1"] }],
        ["GET", "/showcase/routes/teams/a/photos/1", { operation: "getTeamEntry", values: ["a", "photos", "1"] }]
    ]) {
        const response = await fetch(`http://127.0.0.1:${server.address().port}${path}`, { method });
        assert.deepEqual(await response.json(), expected);
    }

    // One server serves every API major, each with its own Product.
    for (const [path, expected] of [
        ["/api/v1/products/p1", { id: "p1", name: "Lamp", price_cents: 1999 }],
        ["/api/v2/products/p1", { id: "p1", title: "Lamp", price: { amount: "19.99", currency: "CAD" } }],
        ["/api/v1/categories", [{ id: "c1", name: "Lighting" }]],
        ["/api/v2/categories", [{ id: "c1", name: "Lighting" }]]
    ]) {
        const response = await fetch(`http://127.0.0.1:${server.address().port}${path}`);
        assert.equal(response.status, 200);
        assert.deepEqual(await response.json(), expected);
    }

    // A patch only takes the values that the contract allows.
    for (const [body, status] of [
        [{ accepted: true, nickname: "Ada", comment: null }, 200],
        [{ email: null }, 200],
        [{}, 200],
        [{ accepted: false }, 400],
        [{ accepted: null }, 400],
        [{ nickname: null }, 400]
    ]) {
        const response = await fetch(`http://127.0.0.1:${server.address().port}/consent/key`, {
            method: "PATCH",
            headers: { "content-type": "application/json" },
            body: JSON.stringify(body)
        });
        assert.equal(response.status, status, JSON.stringify(body));
    }

    // A property with a fixed boolean value takes only that value, wherever its model is in the body.
    const agreementCases = JSON.parse(await readFile(new URL("../agreement-cases.json", import.meta.url), "utf8"));
    for (const { body: agreement, status } of agreementCases) {
        for (const [method, body] of [["POST", agreement], ["PUT", [agreement]]]) {
            const response = await fetch(`http://127.0.0.1:${server.address().port}/showcase/agreements`, {
                method,
                headers: { "content-type": "application/json" },
                body: JSON.stringify(body)
            });
            assert.equal(response.status, status, `${method} ${JSON.stringify(body)}`);
        }
    }

    // Every generated server matches the text of a path exactly.
    const pathCases = JSON.parse(await readFile(new URL("../path-cases.json", import.meta.url), "utf8"));
    const failedPaths = [];
    for (const { operation, target, values } of pathCases) {
        const response = await rawGet(`http://127.0.0.1:${server.address().port}${target}`, {});
        try {
            assert.deepEqual(JSON.parse(response.text), { operation, values });
        } catch (error) {
            failedPaths.push(`${operation}: ${error.message}`);
        }
    }
    assert.deepEqual(failedPaths, []);
    for (const target of ["/showcase/paths/Case", "/showcase/paths/items/a/b:cancel", "/showcase/paths/x/y"]) {
        assert.equal((await rawGet(`http://127.0.0.1:${server.address().port}${target}`, {})).status, 404, target);
    }
    for (const [target, operation] of [["/showcase/paths/caf%c3%a9%20noir", "encoded"], ["/showcase/paths/fn%28x)+;", "punctuationEncoded"]]) {
        assert.equal(JSON.parse((await rawGet(`http://127.0.0.1:${server.address().port}${target}`, {})).text).operation, operation);
    }
} finally {
    server.closeAllConnections();
    await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
}
