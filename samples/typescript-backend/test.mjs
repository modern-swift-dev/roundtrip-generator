import assert from "node:assert/strict";
import http from "node:http";
import { setTimeout as sleep } from "node:timers/promises";
import { createApp, notificationStreamProbe, patchHandlerCalls } from "./dist/server.js";

const server = createApp(20).listen(0);
await new Promise((resolve) => server.once("listening", resolve));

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

async function waitFor(condition) {
    for (let attempt = 0; attempt < 100 && !condition(); attempt += 1) {
        await sleep(10);
    }
    assert.ok(condition());
}

try {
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

    const keepAlive = await rawGet(`${base}/showcase/events/notifications?channel=slow`);
    assert.match(keepAlive.text, /^: keep-alive\n\n(: keep-alive\n\n)*event: heartbeat\nid: 1\ndata:\n\n$/);

    const invalidNotification = await rawGet(`${base}/showcase/events/notifications?channel=invalid`, { "last-event-id": "7" });
    assert.equal(invalidNotification.status, 200);
    assert.equal(invalidNotification.text, "event: heartbeat\nid: 8\ndata:\n\n");
    assert.equal(invalidNotification.complete, false);
    await waitFor(() => notificationStreamProbe.finished);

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
} finally {
    server.closeAllConnections();
    await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
}
