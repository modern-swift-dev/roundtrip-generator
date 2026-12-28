import GeneratorModels

extension TypeScriptBackendRuntimeEmitter {
    var messageChannelImports: String {
        """
        import { ServerResponse, validateHeaderName, validateHeaderValue, type IncomingMessage, type Server } from "node:http";
        import type { Socket } from "node:net";
        import type { Duplex } from "node:stream";
        import { TLSSocket } from "node:tls";
        import { WebSocketServer, type RawData, type WebSocket } from "ws";
        """
    }

    /// Serves message channels: the upgrade hand-off to the Express app, subprotocol headers, framing, limits, keep-alive and cancellation.
    var messageChannelRuntime: String {
        let reservedHeaders = ApiMessageChannel.reservedSubprotocolHeaders.map(\.backendStringLiteral).joined(separator: ", ")
        let reservedPrefixes = ApiMessageChannel.reservedSubprotocolHeaderPrefixes.map(\.backendStringLiteral).joined(separator: ", ")
        return #"""
        /** A channel message as one text frame carries it: its wire name and, for a message with data, its JSON data. */
        export interface GeneratedChannelMessageEnvelope {
            readonly type: string;
            readonly data?: unknown;
        }

        /** Ends the incoming client messages of a message channel that closed with any code other than `1000`. */
        export class GeneratedMessageChannelClosedError extends Error {
            readonly code: number;
            readonly reason: string;

            constructor(code: number, reason: string) {
                super(`Message channel closed with code ${code}${reason ? `: ${reason}` : ""}`);
                this.name = "GeneratedMessageChannelClosedError";
                this.code = code;
                this.reason = reason;
            }
        }

        /** Runtime limits of message channels. */
        export interface GeneratedMessageChannelOptions {
            /** Milliseconds between pings. A connection that has not answered the previous ping is terminated. Defaults to 15 000. */
            readonly pingIntervalMs?: number;
            /** The largest client message, in bytes. A larger message closes the channel with `1009`. Defaults to 1 MiB. */
            readonly maxMessageBytes?: number;
            /** How many client messages wait for the handler. One more closes the channel with `1008`. Defaults to 64. */
            readonly bufferSize?: number;
        }

        /** The `ws` server that completes the upgrades of generated routes, with the limits it applies. */
        export interface GeneratedMessageChannelServer {
            readonly webSocketServer: WebSocketServer;
            readonly pingIntervalMs: number;
            readonly bufferSize: number;
        }

        export function createGeneratedMessageChannelServer(options: GeneratedMessageChannelOptions = {}): GeneratedMessageChannelServer {
            const pingIntervalMs = options.pingIntervalMs ?? 15_000;
            const maxMessageBytes = options.maxMessageBytes ?? 1_048_576;
            const bufferSize = options.bufferSize ?? 64;
            if (!Number.isFinite(pingIntervalMs) || pingIntervalMs <= 0) {
                throw new Error("Message channel ping interval must be a positive number of milliseconds");
            }
            if (!Number.isSafeInteger(maxMessageBytes) || maxMessageBytes <= 0) {
                throw new Error("Message channel maximum message size must be a positive number of bytes");
            }
            if (!Number.isSafeInteger(bufferSize) || bufferSize <= 0) {
                throw new Error("Message channel buffer size must be a positive number of messages");
            }
            const webSocketServer = new WebSocketServer({
                noServer: true,
                clientTracking: false,
                perMessageDeflate: false,
                maxPayload: maxMessageBytes,
                handleProtocols: (protocols) => protocols.has("roundtrip") ? "roundtrip" : false
            });
            return { webSocketServer, pingIntervalMs, bufferSize };
        }

        /** An `upgrade` request that `attachGeneratedWebSockets` handed to the Express app. */
        export interface GeneratedUpgrade {
            readonly request: IncomingMessage;
            readonly socket: Duplex;
            readonly head: Buffer;
            readonly response: ServerResponse;
            /** Stops watching for the client leaving, so another reader can take the socket. */
            readonly release: () => void;
        }

        // Shared symbols, so that generated backends with a runtime of their own can serve channels on one server.
        const generatedUpgrade: unique symbol = Symbol.for("roundtrip.generated-upgrade");
        const generatedUpgradeApp: unique symbol = Symbol.for("roundtrip.generated-upgrade-app");
        type GeneratedUpgradeRequest = IncomingMessage & { [generatedUpgrade]?: GeneratedUpgrade };

        const generatedHeaderSubprotocolPrefix = "roundtrip.header.";
        /** Headers that browsers and proxies set and servers trust, which a page must not choose through a subprotocol entry. */
        const generatedReservedSubprotocolHeaders: ReadonlySet<string> = new Set([\#(reservedHeaders)]);
        const generatedReservedSubprotocolHeaderPrefixes: readonly string[] = [\#(reservedPrefixes)];

        /**
         * Serves the generated message channels of `app` on `server`. Call it once, after `listen()`, also when `app` has the
         * routes of several generated backends. It refuses a second app.
         *
         * Each `upgrade` request goes through `app` with a response bound to its socket, so the routes' middleware
         * run as for any request. A generated channel route completes the upgrade; any other response is written
         * to the socket, which then closes. A request that offers another upgrade, such as `h2c`, stays an ordinary request.
         */
        export function attachGeneratedWebSockets(server: Server, app: (request: IncomingMessage, response: ServerResponse) => void): void {
            const attached: Server & { [generatedUpgradeApp]?: unknown } = server;
            if (attached[generatedUpgradeApp] === app) {
                return;
            }
            if (attached[generatedUpgradeApp] !== undefined) {
                throw new Error("The server already serves the message channels of another app; attach one app that has the routes of both");
            }
            attached[generatedUpgradeApp] = app;
            // Node 22.21 and 24.9 or later ask the server which requests are upgrades. Older versions treat every offer as one.
            if ("shouldUpgradeCallback" in server) {
                server.shouldUpgradeCallback = offersWebSocket;
            }
            server.on("upgrade", (request: IncomingMessage, socket: Duplex, head: Buffer) => {
                if (!offersWebSocket(request)) {
                    serveWithoutUpgrade(server, request, socket, head);
                    return;
                }
                socket.on("error", () => socket.destroy());
                applyGeneratedHeaderSubprotocols(request);
                const response = new ServerResponse(request);
                response.shouldKeepAlive = false;
                response.assignSocket(socket as Socket);
                response.once("finish", () => socket.end());
                (request as GeneratedUpgradeRequest)[generatedUpgrade] = { request, socket, head, response, release: destroyWhenClientLeaves(socket) };
                app(request, response);
            });
        }

        function offersWebSocket(request: IncomingMessage): boolean {
            return request.headers.upgrade?.toLowerCase() === "websocket";
        }

        /** Gives the request back to its server without the `Upgrade` header, so that it is read again, now with its body. */
        function serveWithoutUpgrade(server: Server, request: IncomingMessage, socket: Duplex, head: Buffer): void {
            const lines = [`${request.method} ${request.url} HTTP/${request.httpVersion}`];
            for (let index = 0; index < request.rawHeaders.length; index += 2) {
                const name = request.rawHeaders[index] ?? "";
                if (name.toLowerCase() !== "upgrade") {
                    lines.push(`${name}: ${request.rawHeaders[index + 1]}`);
                }
            }
            socket.unshift(Buffer.concat([Buffer.from(`${lines.join("\r\n")}\r\n\r\n`, "latin1"), head]));
            server.emit(socket instanceof TLSSocket ? "secureConnection" : "connection", socket);
        }

        /**
         * Destroys the socket of an `upgrade` request when the client leaves. Node no longer reads that socket, so nothing else
         * would notice. Bytes the client already sent stay in the socket for its next reader.
         */
        function destroyWhenClientLeaves(socket: Duplex): () => void {
            const readEnd = () => {
                if (socket.readableLength === 0) {
                    socket.read();
                }
            };
            const destroy = () => socket.destroy();
            socket.on("readable", readEnd);
            socket.once("end", destroy);
            return () => {
                socket.off("readable", readEnd);
                socket.off("end", destroy);
            };
        }

        /** Whether `request` is the handshake of a message channel, which `attachGeneratedWebSockets` received. */
        export function isGeneratedHandshake(request: IncomingMessage): boolean {
            return request.method === "GET" && generatedUpgrade in request;
        }

        /** The WebSocket upgrade of `request`, if `attachGeneratedWebSockets` received it. Each upgrade is taken once. */
        export function takeGeneratedUpgrade(request: GeneratedUpgradeRequest): GeneratedUpgrade | undefined {
            const upgrade = request[generatedUpgrade];
            delete request[generatedUpgrade];
            return upgrade;
        }

        /** Copies each `roundtrip.header.<name>.<value>` subprotocol into the request headers, unless the request carries that header or it is reserved. */
        function applyGeneratedHeaderSubprotocols(request: IncomingMessage): void {
            const offered = request.headers["sec-websocket-protocol"];
            if (typeof offered !== "string") {
                return;
            }
            for (const protocol of offered.split(",")) {
                const entry = protocol.trim();
                if (!entry.startsWith(generatedHeaderSubprotocolPrefix)) {
                    continue;
                }
                const [encodedName, encodedValue, ...others] = entry.slice(generatedHeaderSubprotocolPrefix.length).split(".");
                if (encodedName === undefined || encodedValue === undefined || others.length > 0) {
                    continue;
                }
                const name = decodeGeneratedBase64Url(encodedName);
                const value = decodeGeneratedBase64Url(encodedValue);
                if (name === undefined || value === undefined || !/^[!#$%&'*+.^_`|~0-9A-Za-z-]+$/.test(name) || /[\r\n\0]/.test(value)) {
                    continue;
                }
                const key = name.toLowerCase();
                if (generatedReservedSubprotocolHeaders.has(key) || generatedReservedSubprotocolHeaderPrefixes.some((prefix) => key.startsWith(prefix))) {
                    continue;
                }
                if (request.headers[key] === undefined) {
                    request.headers[key] = value;
                }
            }
        }

        function decodeGeneratedBase64Url(text: string): string | undefined {
            if (!/^[A-Za-z0-9_-]*$/.test(text) || text.length % 4 === 1) {
                return undefined;
            }
            try {
                return new TextDecoder("utf-8", { fatal: true }).decode(Buffer.from(text, "base64url"));
            } catch {
                return undefined;
            }
        }

        /** The client messages a handler consumes: buffered up to a capacity, then ended normally or with an error. */
        class GeneratedIncomingChannelMessages<Message> implements AsyncIterable<Message> {
            private readonly buffered: Message[] = [];
            private readonly waiting: { resolve(result: IteratorResult<Message>): void; reject(error: unknown): void }[] = [];
            private ending: { readonly error?: unknown } | undefined;
            private stopped = false;

            private readonly capacity: number;

            constructor(capacity: number) {
                this.capacity = capacity;
            }

            /** Returns `false` when the buffer is full. */
            push(message: Message): boolean {
                if (this.ending || this.stopped) {
                    return true;
                }
                const waiter = this.waiting.shift();
                if (waiter) {
                    waiter.resolve({ value: message, done: false });
                    return true;
                }
                if (this.buffered.length >= this.capacity) {
                    return false;
                }
                this.buffered.push(message);
                return true;
            }

            finish(error?: unknown): void {
                if (this.ending) {
                    return;
                }
                this.ending = { error };
                for (const waiter of this.waiting.splice(0)) {
                    if (error === undefined) {
                        waiter.resolve({ value: undefined, done: true });
                    } else {
                        waiter.reject(error);
                    }
                }
            }

            [Symbol.asyncIterator](): AsyncIterator<Message> {
                return {
                    next: () => {
                        const message = this.buffered.shift();
                        if (message !== undefined) {
                            return Promise.resolve({ value: message, done: false });
                        }
                        if (this.stopped || (this.ending && this.ending.error === undefined)) {
                            return Promise.resolve({ value: undefined, done: true });
                        }
                        if (this.ending) {
                            return Promise.reject(this.ending.error);
                        }
                        return new Promise((resolve, reject) => this.waiting.push({ resolve, reject }));
                    },
                    return: () => {
                        this.stopped = true;
                        this.buffered.length = 0;
                        return Promise.resolve({ value: undefined, done: true });
                    }
                };
            }
        }

        function isGeneratedChannelMessageEnvelope(value: unknown): value is GeneratedChannelMessageEnvelope {
            return typeof value === "object"
                && value !== null
                && !Array.isArray(value)
                && typeof (value as { type?: unknown }).type === "string";
        }

        /**
         * Runs a message-channel handler and, once it returns its server messages, completes the WebSocket upgrade.
         * The handler is not called for a client that already left, and its signal aborts when the client leaves.
         *
         * It rejects before the upgrade, with the handler's error or when the handler does not return an `AsyncIterable`,
         * so the route answers with an ordinary HTTP error. After the upgrade it resolves, and the channel runs on its own:
         * see `runGeneratedMessageChannel`.
         */
        export async function serveGeneratedMessageChannel<Client, Server>(
            channels: GeneratedMessageChannelServer,
            upgrade: GeneratedUpgrade,
            operationId: string,
            handle: (incoming: AsyncIterable<Client>, signal: AbortSignal) => unknown,
            decode: (message: GeneratedChannelMessageEnvelope) => Client | undefined,
            encode: (message: Server) => string
        ): Promise<void> {
            const { request, socket, head, response, release } = upgrade;
            if (socket.destroyed) {
                return;
            }
            const incoming = new GeneratedIncomingChannelMessages<Client>(channels.bufferSize);
            const controller = new AbortController();
            const abort = () => controller.abort();
            socket.once("close", abort);
            const outgoing = await handle(incoming, controller.signal);
            if (!isAsyncIterable(outgoing)) {
                throw new GeneratedValidationError(operationId, "output", new Error("Message channel handler must return an AsyncIterable"));
            }
            const iterator = (outgoing as AsyncIterable<Server>)[Symbol.asyncIterator]();
            const cancel = () => {
                controller.abort();
                incoming.finish(new GeneratedMessageChannelClosedError(1006, ""));
                void Promise.resolve().then(() => iterator.return?.()).catch(() => undefined);
            };
            socket.off("close", abort);
            response.detachSocket(socket as Socket);
            if (socket.destroyed) {
                cancel();
                return;
            }
            release();
            // `ws` destroys the socket without calling back when the handshake fails or the client already left.
            socket.once("close", cancel);
            channels.webSocketServer.handleUpgrade(request, socket, head, (webSocket) => {
                socket.off("close", cancel);
                runGeneratedMessageChannel(webSocket, channels.pingIntervalMs, incoming, controller, iterator, decode, encode);
            });
        }

        /**
         * Exchanges channel messages until either side closes.
         *
         * Received text frames are decoded into `incoming`: unknown types are skipped, binary frames close with `1003`,
         * malformed frames and undecodable data with `1007`, and a full buffer with `1008` (`ws` closes oversized
         * messages with `1009`). Server messages are encoded and sent in order: the sequence finishing closes with
         * `1000`, and throwing or an invalid message closes with `1011`. Any close ends `incoming` (normally on `1000`)
         * and cancels the server messages through the signal and `iterator.return()`. A connection that has not
         * answered the previous ping is terminated.
         */
        function runGeneratedMessageChannel<Client, Server>(
            webSocket: WebSocket,
            pingIntervalMs: number,
            incoming: GeneratedIncomingChannelMessages<Client>,
            controller: AbortController,
            iterator: AsyncIterator<Server>,
            decode: (message: GeneratedChannelMessageEnvelope) => Client | undefined,
            encode: (message: Server) => string
        ): void {
            let finished = false;
            let answeredPing = true;
            const ping = setInterval(() => {
                if (!answeredPing) {
                    webSocket.terminate();
                    return;
                }
                answeredPing = false;
                webSocket.ping();
            }, pingIntervalMs);
            const finish = (code: number, reason: string) => {
                if (finished) {
                    return;
                }
                finished = true;
                clearInterval(ping);
                controller.abort();
                incoming.finish(code === 1000 ? undefined : new GeneratedMessageChannelClosedError(code, reason));
                void Promise.resolve().then(() => iterator.return?.()).catch(() => undefined);
            };
            const close = (code: number, reason: string) => {
                if (webSocket.readyState === webSocket.OPEN) {
                    webSocket.close(code, reason);
                }
                finish(code, reason);
            };

            webSocket.on("pong", () => {
                answeredPing = true;
            });
            // `ws` closes the connection itself after an error, such as `1009` for an oversized message.
            webSocket.on("error", () => undefined);
            webSocket.on("close", (code: number, reason: Buffer) => finish(code, reason.toString()));
            webSocket.on("message", (data: RawData, isBinary: boolean) => {
                if (finished) {
                    return;
                }
                if (isBinary) {
                    close(1003, "Binary messages are not supported");
                    return;
                }
                let message: Client | undefined;
                try {
                    const envelope = parseJsonBody(Buffer.isBuffer(data) ? data.toString("utf8") : "");
                    if (!isGeneratedChannelMessageEnvelope(envelope)) {
                        throw new Error("Invalid channel message");
                    }
                    message = decode(envelope);
                } catch {
                    close(1007, "Invalid message");
                    return;
                }
                if (message !== undefined && !incoming.push(message)) {
                    close(1008, "Too many buffered messages");
                }
            });

            void (async () => {
                try {
                    while (!finished) {
                        const result = await untilAborted(iterator.next(), controller.signal);
                        if (result === "aborted") {
                            return;
                        }
                        if (result.done) {
                            close(1000, "");
                            return;
                        }
                        let text: string;
                        try {
                            text = encode(result.value);
                        } catch {
                            close(1011, "Invalid server message");
                            return;
                        }
                        await new Promise<void>((resolve) => webSocket.send(text, () => resolve()));
                    }
                } catch {
                    close(1011, "Server error");
                }
            })();
        }
        """#
    }
}
