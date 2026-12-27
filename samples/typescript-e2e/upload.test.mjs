// The generated TypeScript client uploads files to the generated Express backend.
// Neither package depends on the other: this script imports both builds, so run it after building both samples.
import assert from "node:assert/strict";
import http from "node:http";
import test from "node:test";
import { createApp, uploadProbe } from "../typescript-backend/dist/server.js";
import { ApiClient } from "../typescript/dist/generated/runtime.js";
import { ShowcaseTransportApiService } from "../typescript/dist/generated/operations.js";

const content = '{"a": 1}\u00ff';

async function withBackend(run) {
    const server = createApp().listen(0, "127.0.0.1");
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
