// The generated TypeScript client uploads files to the generated Express backend.
// Neither package depends on the other: this script imports both builds, so run it after building both samples.
import assert from "node:assert/strict";
import http from "node:http";
import test from "node:test";
import { createApp, uploadProbe } from "../typescript-backend/dist/server.js";
import { ApiClient } from "../typescript/dist/generated/runtime.js";
import { ShowcaseTransportApiService } from "../typescript/dist/generated/operations.js";

const content = '{"a": 1}\u00ff';

async function withBackend(run, bodyLimits) {
    const server = createApp(undefined, undefined, bodyLimits).listen(0, "127.0.0.1");
    await new Promise((resolve) => server.once("listening", resolve));
    const baseUrl = `http://127.0.0.1:${server.address().port}`;
    try {
        await run(new ShowcaseTransportApiService(new ApiClient({ baseUrl, apiKey: "Bearer future-user" })), baseUrl);
    } finally {
        server.closeAllConnections();
        await new Promise((resolve) => server.close(resolve));
    }
}

test("the backend receives typed, untyped and empty files unchanged", () => withBackend(async (api) => {
    for (const file of [
        new File([content], "a.png", { type: "image/png" }),
        new File([content], "a.json", { type: "application/json" }),
        new File([content], "a.txt", { type: "text/plain; charset=utf-8" }),
        new File([content], "form", { type: "application/x-www-form-urlencoded" }),
        new Blob([content]),
        new Blob([])
    ]) {
        uploadProbe.body = undefined;
        const result = await api.uploadFile({ body: file });
        assert.equal(result.value.bytes, file.size, file.type);
        assert.deepEqual(uploadProbe.body, Buffer.from(await file.arrayBuffer()), file.type);
    }
}));

test("the backend accepts a file without a content type", () => withBackend(async (_, baseUrl) => {
    uploadProbe.body = undefined;
    const status = await new Promise((resolve, reject) => {
        http.request(`${baseUrl}/showcase/uploads/file`, { method: "POST", headers: { Authorization: "Bearer future-user" } }, (response) => {
            response.resume().once("end", () => resolve(response.statusCode));
        }).once("error", reject).end(content);
    });
    assert.equal(status, 200);
    assert.deepEqual(uploadProbe.body, Buffer.from(content));
}));

test("the backend accepts the types that a wildcard covers", () => withBackend(async (api) => {
    const body = Uint8Array.of(1, 2, 255).buffer;
    await api.uploadImage({ contentType: "image/png", body });
    assert.deepEqual(uploadProbe.body, Buffer.from(body));
    await assert.rejects(api.uploadImage({ contentType: "text/plain", body }));
}));

const megabyte = 1024 * 1024;

/** The status of an upload, or of a JSON request, with a body of `size` bytes. */
async function status(baseUrl, path, size, contentType = "application/octet-stream") {
    let body = new Uint8Array(size);
    if (contentType === "application/json") {
        body = `{"query":"${"x".repeat(size - 26)}","row_limit":0}`;
        assert.equal(body.length, size);
    }
    const response = await fetch(`${baseUrl}${path}`, {
        method: "POST", headers: { Authorization: "Bearer future-user", "Content-Type": contentType }, body
    });
    await response.arrayBuffer();
    return response.status;
}

test("the backend accepts a photo by default and refuses larger bodies", () => withBackend(async (_, baseUrl) => {
    assert.equal(await status(baseUrl, "/showcase/uploads/file", 20 * megabyte), 200);
    assert.equal(await status(baseUrl, "/showcase/uploads/image", 20 * megabyte, "image/jpeg"), 200);
    assert.equal(await status(baseUrl, "/showcase/uploads/file", 20 * megabyte + 1), 413);
    assert.equal(await status(baseUrl, "/showcase/events/reports", megabyte, "application/json"), 200);
    assert.equal(await status(baseUrl, "/showcase/events/reports", megabyte + 1, "application/json"), 413);
}));

test("the application sets the limits", () => withBackend(async (_, baseUrl) => {
    assert.equal(await status(baseUrl, "/showcase/uploads/file", 1000), 200);
    assert.equal(await status(baseUrl, "/showcase/uploads/file", 1001), 413);
    assert.equal(await status(baseUrl, "/showcase/events/reports", 50, "application/json"), 200);
    assert.equal(await status(baseUrl, "/showcase/events/reports", 51, "application/json"), 413);

    const photo = (size) => {
        const form = new FormData();
        form.append("metadata", "profile");
        form.append("file", new Blob([new Uint8Array(size)], { type: "image/png" }));
        return form;
    };
    const profile = `${baseUrl}/profiles/550E8400-E29B-41D4-A716-446655440000/photo`;
    const upload = (body) => fetch(profile, { method: "POST", headers: { Authorization: "Bearer future-user" }, body });
    assert.equal((await upload(photo(1))).status, 201);
    assert.equal((await upload(photo(2000))).status, 413);

    // Without a `Content-Length` the adapter applies the limit.
    const streamed = new Response(photo(2000));
    const response = await fetch(profile, {
        method: "POST", duplex: "half", body: streamed.body,
        headers: { Authorization: "Bearer future-user", "Content-Type": streamed.headers.get("Content-Type") }
    });
    assert.equal(response.status, 413);
}, { json: 50, upload: 1000 }));
