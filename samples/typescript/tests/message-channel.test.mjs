import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { getEventListeners } from "node:events";
import http from "node:http";
import test from "node:test";
import { ApiClient, ApiError, MessageChannelClosedError } from "../dist/generated/runtime.js";
import { ShowcaseWebSocketsApiService } from "../dist/generated/operations.js";

/** One accepted WebSocket connection of the stub server, speaking RFC 6455 directly so the test needs no dependency. */
class Peer {
    constructor(request, socket) {
        this.request = request;
        this.socket = socket;
        this.protocols = (request.headers["sec-websocket-protocol"] ?? "").split(",").map((value) => value.trim()).filter(Boolean);
        this.received = [];
        this.buffer = Buffer.alloc(0);
        this.closed = new Promise((resolve) => { this.resolveClosed = resolve; });
        socket.on("data", (chunk) => this.read(chunk));
        socket.on("close", () => this.resolveClosed({ code: 1006 }));
        socket.on("error", () => undefined);
    }

    send(text) {
        this.write(0x1, Buffer.from(text));
    }

    sendBinary(bytes) {
        this.write(0x2, Buffer.from(bytes));
    }

    close(code, reason = "") {
        const payload = Buffer.alloc(2 + Buffer.byteLength(reason));
        payload.writeUInt16BE(code);
        payload.write(reason, 2);
        this.write(0x8, payload);
    }

    write(opcode, payload) {
        const length = payload.length;
        const header = length < 126
            ? Buffer.from([0x80 | opcode, length])
            : length < 65_536
                ? Buffer.from([0x80 | opcode, 126, length >> 8, length & 0xff])
                : Buffer.concat([Buffer.from([0x80 | opcode, 127]), (() => { const size = Buffer.alloc(8); size.writeBigUInt64BE(BigInt(length)); return size; })()]);
        this.socket.write(Buffer.concat([header, payload]));
    }

    read(chunk) {
        this.buffer = Buffer.concat([this.buffer, chunk]);
        while (this.buffer.length >= 2) {
            const opcode = this.buffer[0] & 0x0f;
            let length = this.buffer[1] & 0x7f;
            let offset = 2;
            if (length === 126) {
                length = this.buffer.readUInt16BE(2);
                offset = 4;
            } else if (length === 127) {
                length = Number(this.buffer.readBigUInt64BE(2));
                offset = 10;
            }
            if (this.buffer.length < offset + 4 + length) {
                return;
            }
            const mask = this.buffer.subarray(offset, offset + 4);
            const payload = Buffer.from(this.buffer.subarray(offset + 4, offset + 4 + length).map((byte, index) => byte ^ mask[index % 4]));
            this.buffer = this.buffer.subarray(offset + 4 + length);
            if (opcode === 0x1) {
                this.received.push(payload.toString());
            } else if (opcode === 0x8) {
                this.resolveClosed({ code: payload.length >= 2 ? payload.readUInt16BE(0) : 1005, reason: payload.subarray(2).toString() });
                if (!this.closing) {
                    this.closing = true;
                    this.write(0x8, payload.subarray(0, 2));
                }
                this.socket.end();
            }
        }
    }
}

/** Serves WebSocket handshakes: `onConnection` receives each accepted peer, and `refuse` answers with an HTTP status instead. */
async function withChannelServer({ onConnection = () => undefined, refuse, clientOptions = {} }, run) {
    const server = http.createServer();
    const peers = [];
    server.on("upgrade", (request, socket) => {
        if (refuse) {
            socket.end(`HTTP/1.1 ${refuse} Refused\r\nContent-Length: 0\r\nConnection: close\r\n\r\n`);
            return;
        }
        const accept = createHash("sha1").update(`${request.headers["sec-websocket-key"]}258EAFA5-E914-47DA-95CA-C5AB0DC85B11`).digest("base64");
        const offered = (request.headers["sec-websocket-protocol"] ?? "").split(",").map((value) => value.trim());
        const protocol = offered.includes("roundtrip") ? "Sec-WebSocket-Protocol: roundtrip\r\n" : "";
        socket.write(`HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: ${accept}\r\n${protocol}\r\n`);
        const peer = new Peer(request, socket);
        peers.push(peer);
        onConnection(peer);
    });
    await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
    const client = new ApiClient({ baseUrl: `http://127.0.0.1:${server.address().port}/`, apiKey: "Bearer secret", ...clientOptions });
    try {
        return await run(new ShowcaseWebSocketsApiService(client), peers);
    } finally {
        server.closeAllConnections();
        for (const peer of peers) {
            peer.socket.destroy();
        }
        await new Promise((resolve) => server.close(resolve));
    }
}

function headerProtocol(name, value) {
    return `roundtrip.header.${Buffer.from(name).toString("base64url")}.${Buffer.from(value).toString("base64url")}`;
}

async function waitFor(condition) {
    for (let attempt = 0; attempt < 200 && !condition(); attempt += 1) {
        await new Promise((resolve) => setTimeout(resolve, 5));
    }
    assert.ok(condition());
}

async function collect(channel) {
    const messages = [];
    for await (const message of channel) {
        messages.push(message);
    }
    return messages;
}

/** Iterates until the channel fails, returning the messages received and the error. */
async function collectFailure(channel) {
    const messages = [];
    try {
        for await (const message of channel) {
            messages.push(message);
        }
    } catch (error) {
        return { messages, error };
    }
    assert.fail("Iteration should have failed");
}

test("a channel sends client messages and yields the server message union", async () => {
    await withChannelServer({
        onConnection: (peer) => {
            peer.send('{"type":"accepted","data":{"request_id":"r1","message_id":"m1"}}');
            peer.send('{"type":"message","data":{"message_id":"m1","author":"ada","text":"hi","sent_at":"2026-12-20T10:00:00.000Z","extra":true}}');
            peer.send('{"type":"wave","data":1}');
            peer.send('{"type":"member_typing","data":{"nickname":"ada"}}');
            peer.send('{"type":"rejected","data":{"request_id":"r2","reason":"blank"}}');
            peer.send('{"type":"room_closing"}');
            peer.close(1000);
        }
    }, async (api, peers) => {
        const channel = await api.chat({ roomId: "lobby/1", nickname: "ada", clientVersion: "2.1.0" });
        channel.send({ type: "say", data: { requestId: "r1", text: "hi" } });
        channel.send({ type: "typing" });
        const messages = await collect(channel);

        assert.equal(peers[0].request.url, "/showcase/rooms/lobby%2F1/chat?nickname=ada");
        assert.deepEqual(peers[0].protocols, [
            "roundtrip",
            headerProtocol("authorization", "Bearer secret"),
            headerProtocol("x-client-version", "2.1.0")
        ]);
        assert.deepEqual(peers[0].received, ['{"type":"say","data":{"request_id":"r1","text":"hi"}}', '{"type":"typing"}']);
        assert.deepEqual(messages, [
            { type: "accepted", data: { requestId: "r1", messageId: "m1" } },
            { type: "message", data: { messageId: "m1", author: "ada", text: "hi", sentAt: new Date("2026-12-20T10:00:00.000Z") } },
            { type: "memberTyping", data: { nickname: "ada" } },
            { type: "rejected", data: { requestId: "r2", reason: "blank" } },
            { type: "roomClosing" }
        ]);
    });
});

test("default headers travel as entries and header parameters without a value are left out", async () => {
    await withChannelServer({ clientOptions: { defaultHeaders: { "X-Trace": "t-1" } } }, async (api, peers) => {
        const channel = await api.chat({ roomId: "lobby" });
        assert.deepEqual(peers[0].protocols, ["roundtrip", headerProtocol("authorization", "Bearer secret"), headerProtocol("x-trace", "t-1")]);
        assert.equal(peers[0].request.url, "/showcase/rooms/lobby/chat");
        channel.close();
    });
});

test("concurrent sends go out in the order they were made", async () => {
    await withChannelServer({}, async (api, peers) => {
        const channel = await api.chat({ roomId: "lobby" });
        const texts = Array.from({ length: 20 }, (_, index) => `message ${index}`);
        for (const text of texts) {
            channel.send({ type: "say", data: { requestId: text, text } });
        }
        await waitFor(() => peers[0].received.length === texts.length);
        assert.deepEqual(peers[0].received.map((frame) => JSON.parse(frame).data.text), texts);
        channel.close();
    });
});

test("a refused handshake rejects with a connection error", async () => {
    await withChannelServer({ refuse: 401 }, async (api) => {
        await assert.rejects(api.chat({ roomId: "lobby" }), (error) => error instanceof ApiError && error.message === "Message channel connection failed");
    });
});

test("close() sends 1000, ends iteration normally and makes sending throw", async () => {
    await withChannelServer({}, async (api, peers) => {
        const channel = await api.chat({ roomId: "lobby" });
        const iteration = collect(channel);
        channel.close();
        assert.deepEqual(await iteration, []);
        assert.equal((await peers[0].closed).code, 1000);
        assert.throws(() => channel.send({ type: "typing" }), (error) => error instanceof ApiError && error.message === "Message channel is closed");
    });
});

test("aborting the signal closes the channel, and an aborted signal rejects the call", async () => {
    await withChannelServer({}, async (api, peers) => {
        const controller = new AbortController();
        const channel = await api.chat({ roomId: "lobby" }, controller.signal);
        const iteration = collect(channel);
        controller.abort();
        assert.deepEqual(await iteration, []);
        assert.equal((await peers[0].closed).code, 1000);
        await assert.rejects(api.chat({ roomId: "lobby" }, AbortSignal.abort()), { name: "AbortError" });
    });
});

test("a closed channel leaves no listener on its signal", async () => {
    const endings = {
        "closed by the client": async (channel) => channel.close(),
        "left early": async (channel, peer) => {
            peer.send('{"type":"room_closing"}');
            for await (const _ of channel) break;
        },
        "closed by the server": async (channel, peer) => {
            peer.close(1000);
            await collect(channel);
        },
        "dropped": async (channel, peer) => {
            peer.socket.destroy();
            await collectFailure(channel);
        },
        "failed by an invalid message": async (channel, peer) => {
            peer.send("not json");
            await collectFailure(channel);
        }
    };
    for (const [name, end] of Object.entries(endings)) {
        await withChannelServer({}, async (api, peers) => {
            const { signal } = new AbortController();
            const channel = await api.chat({ roomId: "lobby" }, signal);
            assert.equal(getEventListeners(signal, "abort").length, 1, name);
            await end(channel, peers[0]);
            assert.equal(getEventListeners(signal, "abort").length, 0, name);
        });
    }
});

test("leaving iteration early closes the channel with 1000", async () => {
    await withChannelServer({ onConnection: (peer) => peer.send('{"type":"room_closing"}') }, async (api, peers) => {
        const channel = await api.chat({ roomId: "lobby" });
        for await (const message of channel) {
            assert.deepEqual(message, { type: "roomClosing" });
            break;
        }
        assert.equal((await peers[0].closed).code, 1000);
    });
});

test("a close other than 1000 ends iteration with its code and reason", async () => {
    await withChannelServer({
        onConnection: (peer) => {
            peer.send('{"type":"room_closing"}');
            peer.close(1011, "boom");
        }
    }, async (api) => {
        const { messages, error } = await collectFailure(await api.chat({ roomId: "lobby" }));
        assert.deepEqual(messages, [{ type: "roomClosing" }]);
        assert.ok(error instanceof MessageChannelClosedError);
        assert.equal(error.code, 1011);
        assert.equal(error.reason, "boom");
    });
});

test("invalid server frames close the WebSocket without a code and fail iteration with the ADR code", async () => {
    for (const [send, code] of [
        [(peer) => peer.send('{"type":"accepted","data":{"request_id":1,"message_id":"m1"}}'), 1007],
        [(peer) => peer.send('{"type":"accepted"}'), 1007],
        [(peer) => peer.send("not json"), 1007],
        [(peer) => peer.send('{"data":{}}'), 1007],
        [(peer) => peer.send("[1]"), 1007],
        [(peer) => peer.sendBinary([1, 2, 3]), 1003]
    ]) {
        await withChannelServer({ onConnection: send }, async (api, peers) => {
            const { error } = await collectFailure(await api.chat({ roomId: "lobby" }));
            assert.ok(error instanceof MessageChannelClosedError, String(error));
            assert.equal(error.code, code);
            assert.equal((await peers[0].closed).code, 1005);
        });
    }
});

test("a message larger than the limit fails with 1009", async () => {
    const text = "x".repeat(100);
    await withChannelServer({
        clientOptions: { messageChannels: { maxMessageBytes: 100 } },
        onConnection: (peer) => {
            peer.send(`{"type":"member_typing","data":{"nickname":"${"y".repeat(40)}"}}`);
            peer.send(`{"type":"member_typing","data":{"nickname":"${text}"}}`);
        }
    }, async (api, peers) => {
        const { messages, error } = await collectFailure(await api.chat({ roomId: "lobby" }));
        assert.equal(messages.length, 1);
        assert.equal(error.code, 1009);
        assert.equal((await peers[0].closed).code, 1005);
    });
});

test("the default limit accepts a 1 MiB message and rejects a larger one", async () => {
    const envelope = '{"type":"member_typing","data":{"nickname":""}}';
    const fits = 1_048_576 - envelope.length;
    await withChannelServer({
        onConnection: (peer) => {
            peer.send(`{"type":"member_typing","data":{"nickname":"${"é".repeat(fits / 2)}"}}`);
            peer.send(`{"type":"member_typing","data":{"nickname":"${"z".repeat(fits + 1)}"}}`);
        }
    }, async (api) => {
        const { messages, error } = await collectFailure(await api.chat({ roomId: "lobby" }));
        assert.equal(messages.length, 1);
        assert.equal(error.code, 1009);
    });
});

test("a buffer overflow fails with 1008 after the buffered messages", async () => {
    await withChannelServer({
        clientOptions: { messageChannels: { bufferSize: 2 } },
        onConnection: (peer) => {
            for (let index = 0; index < 3; index += 1) {
                peer.send('{"type":"room_closing"}');
            }
        }
    }, async (api, peers) => {
        const channel = await api.chat({ roomId: "lobby" });
        await waitFor(() => peers.length === 1);
        assert.equal((await peers[0].closed).code, 1005);
        const { messages, error } = await collectFailure(channel);
        assert.deepEqual(messages, [{ type: "roomClosing" }, { type: "roomClosing" }]);
        assert.equal(error.code, 1008);
    });
});

test("invalid message channel limits are rejected", () => {
    assert.throws(() => new ApiClient({ messageChannels: { bufferSize: 0 } }), /buffer size/);
    assert.throws(() => new ApiClient({ messageChannels: { maxMessageBytes: 1.5 } }), /maximum message size/);
});
