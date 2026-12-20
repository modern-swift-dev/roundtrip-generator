// The generated TypeScript client talks to the generated Express backend over the showcase chat channel.
// Neither package depends on the other: this script imports both builds, so run it after building both samples.
import assert from "node:assert/strict";
import test from "node:test";
import { attachGeneratedWebSockets } from "../typescript-backend/dist/index.js";
import { chatProbe, createApp } from "../typescript-backend/dist/server.js";
import { ApiClient, ApiError, MessageChannelClosedError } from "../typescript/dist/generated/runtime.js";
import { ShowcaseWebSocketsApiService } from "../typescript/dist/generated/operations.js";

async function withBackend(run) {
    const app = createApp();
    const server = app.listen(0, "127.0.0.1");
    await new Promise((resolve) => server.once("listening", resolve));
    attachGeneratedWebSockets(server, app);
    const api = (apiKey, options = {}) => new ShowcaseWebSocketsApiService(
        new ApiClient({ baseUrl: `http://127.0.0.1:${server.address().port}`, apiKey, ...options })
    );
    try {
        await run(api);
    } finally {
        server.closeAllConnections();
        await new Promise((resolve) => server.close(resolve));
    }
}

async function waitFor(condition) {
    for (let attempt = 0; attempt < 200 && !condition(); attempt += 1) {
        await new Promise((resolve) => setTimeout(resolve, 5));
    }
    assert.ok(condition());
}

test("the client chats with the backend through subprotocol headers until the room closes", async () => {
    await withBackend(async (api) => {
        const channel = await api("Bearer future-user").chat({ roomId: "lobby", nickname: "ada", clientVersion: "2.1.0" });
        assert.equal(chatProbe.clientVersion, "2.1.0");
        assert.equal(chatProbe.order, "auth,context,handler");

        const iterator = channel[Symbol.asyncIterator]();
        const next = async () => (await iterator.next()).value;
        channel.send({ type: "say", data: { requestId: "r1", text: "hello" } });
        assert.deepEqual(await next(), { type: "accepted", data: { requestId: "r1", messageId: "message-1" } });
        const message = await next();
        assert.equal(message.type, "message");
        assert.deepEqual({ ...message.data, sentAt: undefined }, { messageId: "message-1", author: "ada", text: "hello", sentAt: undefined });
        assert.ok(message.data.sentAt instanceof Date && !Number.isNaN(message.data.sentAt.getTime()));

        channel.send({ type: "typing" });
        assert.deepEqual(await next(), { type: "memberTyping", data: { nickname: "ada" } });
        channel.send({ type: "say", data: { requestId: "r2", text: " " } });
        assert.deepEqual(await next(), { type: "rejected", data: { requestId: "r2", reason: "Message text is blank" } });

        channel.send({ type: "say", data: { requestId: "r3", text: "/close" } });
        assert.deepEqual(await next(), { type: "roomClosing" });
        assert.deepEqual(await iterator.next(), { value: undefined, done: true });
        assert.throws(() => channel.send({ type: "typing" }), ApiError);
        await waitFor(() => chatProbe.finished);
    });
});

test("the backend refuses a handshake without valid credentials", async () => {
    await withBackend(async (api) => {
        await assert.rejects(api("Bearer intruder").chat({ roomId: "lobby" }), (error) => error instanceof ApiError && error.message === "Message channel connection failed");
    });
});

test("closing the client channel cancels the backend handler", async () => {
    await withBackend(async (api) => {
        const channel = await api("Bearer future-user").chat({ roomId: "lobby" });
        channel.close();
        await waitFor(() => chatProbe.cancelled && chatProbe.finished);
    });
});

test("a server message over the client's limit fails the client with 1009 and cancels the backend handler", async () => {
    await withBackend(async (api) => {
        const channel = await api("Bearer future-user", { messageChannels: { maxMessageBytes: 100 } }).chat({ roomId: "lobby" });
        channel.send({ type: "say", data: { requestId: "r1", text: "a message whose echo is longer than one hundred bytes" } });
        const received = [];
        await assert.rejects((async () => {
            for await (const message of channel) {
                received.push(message.type);
            }
        })(), (error) => error instanceof MessageChannelClosedError && error.code === 1009);
        assert.deepEqual(received, ["accepted"]);
        await waitFor(() => chatProbe.cancelled && chatProbe.finished);
    });
});
