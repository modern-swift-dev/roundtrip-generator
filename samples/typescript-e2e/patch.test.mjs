// The generated TypeScript client patches a user of the generated Express backend.
// Neither package depends on the other: this script imports both builds, so run it after building both samples.
import assert from "node:assert/strict";
import test from "node:test";
import { createApp, userPatchProbe } from "../typescript-backend/dist/server.js";
import { ApiClient } from "../typescript/dist/generated/runtime.js";
import { AdminUserApiService } from "../typescript/dist/generated/operations.js";

const unmodified = { state: "unmodified" };
const modified = (value) => ({ state: "modified", value });
const unchangedUser = {
    firstName: unmodified,
    lastName: unmodified,
    username: unmodified,
    email: unmodified,
    phone: unmodified,
    hireDate: unmodified,
    birthDate: unmodified,
    picture: unmodified
};

/** Patches a user and returns the fields the backend's handler received. */
async function receivedPatch(patch) {
    const server = createApp().listen(0, "127.0.0.1");
    await new Promise((resolve) => server.once("listening", resolve));
    try {
        const users = new AdminUserApiService(new ApiClient({ baseUrl: `http://127.0.0.1:${server.address().port}` }));
        const result = await users.patch({ userId: 7, body: { ...unchangedUser, ...patch } });
        assert.deepEqual(result.value, { id: 7 });
        return Object.fromEntries(Object.entries(userPatchProbe.body).filter(([, field]) => field !== undefined));
    } finally {
        server.closeAllConnections();
        await new Promise((resolve) => server.close(resolve));
    }
}

test("the backend receives the modified and deleted fields of a patch", async () => {
    const patch = {
        firstName: modified("Ada"),
        email: modified(null),
        hireDate: modified(new Date("2026-09-21T12:34:56.000Z")),
        picture: modified(new URL("https://example.com/ada.png"))
    };
    assert.deepEqual(await receivedPatch(patch), patch);
});

test("the backend accepts a patch that changes nothing", async () => {
    assert.deepEqual(await receivedPatch({}), {});
});
