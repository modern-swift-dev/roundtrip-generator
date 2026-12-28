// The generated TypeScript client sends parameters to the generated Express backend.
// Neither package depends on the other: this script imports both builds, so run it after building both samples.
import assert from "node:assert/strict";
import test from "node:test";
import { createApp } from "../typescript-backend/dist/server.js";
import { ApiClient } from "../typescript/dist/generated/runtime.js";
import { ShowcaseParametersApiService } from "../typescript/dist/generated/operations.js";

/** Sends the parameters and returns the ones the backend's handler received. */
async function echo(parameters) {
    const server = createApp().listen(0, "127.0.0.1");
    await new Promise((resolve) => server.once("listening", resolve));
    try {
        const api = new ShowcaseParametersApiService(new ApiClient({ baseUrl: `http://127.0.0.1:${server.address().port}` }));
        const { value } = await api.echoValues({ pathNumbers: [1], count: 1, ...parameters });
        return Object.fromEntries(Object.entries(value).filter(([, item]) => item !== undefined && item !== null));
    } finally {
        server.closeAllConnections();
        await new Promise((resolve) => server.close(resolve));
    }
}

test("the backend receives empty arrays", async () => {
    // Node's fetch sends the Cookie header, which browsers refuse.
    const parameters = { numbers: [], unsignedNumbers: [], texts: [], defaulted: [], headerNumbers: [], headerTexts: [], cookieNumbers: [] };
    assert.deepEqual(await echo(parameters), { pathNumbers: [1], count: 1, ...parameters });
});

test("the backend receives values unchanged", async () => {
    const parameters = {
        text: "a+b, c&d=%25é",
        filterName: "bob",
        whole: 5_000_000_000,
        texts: ["a b", "é"],
        defaulted: ["c"],
        headerText: "a, \"b\"",
        headerNumbers: [4, 5],
        headerTexts: ["c d", "e"],
        cookieNumbers: [6, 7]
    };
    assert.deepEqual(await echo(parameters), { pathNumbers: [1], count: 1, ...parameters });
});
