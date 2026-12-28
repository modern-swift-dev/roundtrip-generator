extension TypeScriptRuntimeEmitter {
    /// Message channels over the global `WebSocket`: header subprotocols, framing, limits and the channel object.
    var messageChannelRuntime: String {
        #"""
        /** A channel message as one text frame carries it: its wire name and, for a message with data, its JSON data. */
        export interface ChannelMessageEnvelope {
            type: string;
            data?: unknown;
        }

        export interface MessageChannelOptions {
            /** The largest server message, in bytes. A larger one fails the channel with code `1009`. Defaults to 1 MiB. */
            maxMessageBytes?: number;
            /** How many server messages wait for iteration. One more fails the channel with code `1008`. Defaults to 64. */
            bufferSize?: number;
        }

        type MessageChannelLimits = Required<MessageChannelOptions>;

        function messageChannelLimits(options: MessageChannelOptions = {}): MessageChannelLimits {
            const limits = { maxMessageBytes: options.maxMessageBytes ?? 1_048_576, bufferSize: options.bufferSize ?? 64 };
            if (!Number.isSafeInteger(limits.maxMessageBytes) || limits.maxMessageBytes <= 0) {
                throw new RangeError("Message channel maximum message size must be a positive number of bytes");
            }
            if (!Number.isSafeInteger(limits.bufferSize) || limits.bufferSize <= 0) {
                throw new RangeError("Message channel buffer size must be a positive number of messages");
            }
            return limits;
        }

        /**
         * An open message channel: send client messages, iterate server messages, and close.
         *
         * Iteration skips undeclared server messages, ends normally when either side closes with `1000`, and otherwise
         * fails with a `MessageChannelClosedError`. Iterate the channel once.
         */
        export interface MessageChannel<ClientMessage, ServerMessage> extends AsyncIterable<ServerMessage> {
            /** Sends a client message; sends go out in the order they were made. Throws once the channel is closed. */
            send(message: ClientMessage): void;
            /** Closes the channel with `1000`, which ends iteration normally. */
            close(): void;
        }

        /**
         * Ends iteration of a message channel that closed with any code other than `1000`.
         *
         * A server message the client rejects fails the channel with the code ADR-0004 assigns (`1003` for a binary
         * message, `1007` for an undecodable one, `1008` for a buffer overflow, `1009` for a message that is too large).
         * The standard `WebSocket` cannot send those codes, so the client then closes the connection without a code.
         */
        export class MessageChannelClosedError extends ApiError {
            readonly code: number;
            readonly reason: string;

            constructor(code: number, reason: string) {
                super(`Message channel closed with code ${code}${reason ? `: ${reason}` : ""}`);
                this.name = "MessageChannelClosedError";
                this.code = code;
                this.reason = reason;
            }
        }

        /** Checks a server message's data, so data that does not match its schema fails the channel. */
        export function checkChannelMessageData(message: ChannelMessageEnvelope, check: JsonCheck): unknown {
            check(message.data, message.type);
            return message.data;
        }

        function headerSubprotocol(name: string, value: string): string {
            return `roundtrip.header.${base64UrlEncode(name)}.${base64UrlEncode(value)}`;
        }

        function base64UrlEncode(text: string): string {
            return arrayBufferToBase64(new TextEncoder().encode(text).buffer).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
        }

        function exceedsByteLength(text: string, maximum: number): boolean {
            // A UTF-16 code unit takes one to three UTF-8 bytes.
            if (text.length > maximum) {
                return true;
            }
            return text.length * 3 > maximum && new TextEncoder().encode(text).byteLength > maximum;
        }

        function connectMessageChannel<ClientMessage, ServerMessage>(
            url: string,
            headers: Headers,
            encode: (message: ClientMessage) => ChannelMessageEnvelope,
            decode: (message: ChannelMessageEnvelope) => ServerMessage | undefined,
            limits: MessageChannelLimits,
            signal?: AbortSignal
        ): Promise<MessageChannel<ClientMessage, ServerMessage>> {
            const protocols = ["roundtrip", ...[...headers].map(([name, value]) => headerSubprotocol(name, value))];
            return new Promise((resolve, reject) => {
                if (signal?.aborted) {
                    reject(signal.reason);
                    return;
                }
                const socket = new WebSocket(url, protocols);
                socket.binaryType = "arraybuffer";
                const settle = () => {
                    socket.removeEventListener("open", opened);
                    socket.removeEventListener("error", failed);
                    socket.removeEventListener("close", failed);
                    signal?.removeEventListener("abort", aborted);
                };
                const opened = () => {
                    settle();
                    resolve(new WebSocketMessageChannel(socket, encode, decode, limits, signal));
                };
                const failed = () => {
                    settle();
                    reject(ApiError.connectionFailed());
                };
                const aborted = () => {
                    settle();
                    socket.close();
                    reject(signal?.reason);
                };
                socket.addEventListener("open", opened);
                socket.addEventListener("error", failed);
                socket.addEventListener("close", failed);
                signal?.addEventListener("abort", aborted);
            });
        }

        class WebSocketMessageChannel<ClientMessage, ServerMessage> implements MessageChannel<ClientMessage, ServerMessage> {
            private readonly buffered: ServerMessage[] = [];
            private readonly waiting: { resolve(result: IteratorResult<ServerMessage>): void; reject(error: unknown): void }[] = [];
            private ending: { readonly error?: unknown } | undefined;
            private readonly abort = (): void => this.close();
            private readonly socket: WebSocket;
            private readonly encode: (message: ClientMessage) => ChannelMessageEnvelope;
            private readonly decode: (message: ChannelMessageEnvelope) => ServerMessage | undefined;
            private readonly limits: MessageChannelLimits;
            private readonly signal: AbortSignal | undefined;

            constructor(
                socket: WebSocket,
                encode: (message: ClientMessage) => ChannelMessageEnvelope,
                decode: (message: ChannelMessageEnvelope) => ServerMessage | undefined,
                limits: MessageChannelLimits,
                signal?: AbortSignal
            ) {
                this.socket = socket;
                this.encode = encode;
                this.decode = decode;
                this.limits = limits;
                this.signal = signal;
                socket.addEventListener("message", (event) => this.receive(event.data));
                socket.addEventListener("close", (event) => {
                    this.finish(event.code === 1000 ? undefined : new MessageChannelClosedError(event.code, event.reason));
                });
                signal?.addEventListener("abort", this.abort);
            }

            send(message: ClientMessage): void {
                if (this.ending || this.socket.readyState !== WebSocket.OPEN) {
                    throw ApiError.channelClosed();
                }
                this.socket.send(JSON.stringify(encodeJsonValue(this.encode(message))));
            }

            close(): void {
                this.finish(undefined);
                if (this.socket.readyState === WebSocket.OPEN) {
                    this.socket.close(1000);
                }
            }

            [Symbol.asyncIterator](): AsyncIterator<ServerMessage> {
                return {
                    next: () => {
                        const message = this.buffered.shift();
                        if (message !== undefined) {
                            return Promise.resolve({ value: message, done: false });
                        }
                        if (this.ending) {
                            return this.ending.error === undefined
                                ? Promise.resolve({ value: undefined, done: true })
                                : Promise.reject(this.ending.error);
                        }
                        return new Promise((resolve, reject) => this.waiting.push({ resolve, reject }));
                    },
                    return: () => {
                        this.close();
                        this.buffered.length = 0;
                        return Promise.resolve({ value: undefined, done: true });
                    }
                };
            }

            private receive(data: unknown): void {
                if (this.ending) {
                    return;
                }
                if (typeof data !== "string") {
                    this.fail(1003, "Binary messages are not supported");
                    return;
                }
                if (exceedsByteLength(data, this.limits.maxMessageBytes)) {
                    this.fail(1009, "Message too large");
                    return;
                }
                let message: ServerMessage | undefined;
                try {
                    const envelope: unknown = JSON.parse(data);
                    if (typeof envelope !== "object" || envelope === null || Array.isArray(envelope) || typeof (envelope as { type?: unknown }).type !== "string") {
                        throw new TypeError("A channel message must be a JSON object with a string type");
                    }
                    message = this.decode(envelope as ChannelMessageEnvelope);
                } catch {
                    this.fail(1007, "Invalid message");
                    return;
                }
                if (message === undefined) {
                    return;
                }
                const waiter = this.waiting.shift();
                if (waiter) {
                    waiter.resolve({ value: message, done: false });
                } else if (this.buffered.length < this.limits.bufferSize) {
                    this.buffered.push(message);
                } else {
                    this.fail(1008, "Too many buffered messages");
                }
            }

            /** Fails iteration with the ADR-0004 code and closes without a code, because `WebSocket.close()` cannot send it. */
            private fail(code: number, reason: string): void {
                this.finish(new MessageChannelClosedError(code, reason));
                this.socket.close();
            }

            /** Ends iteration once the buffered messages are consumed: normally without `error`, otherwise with it. */
            private finish(error?: unknown): void {
                if (this.ending) {
                    return;
                }
                this.ending = { error };
                // The signal may live much longer, and would keep the channel in memory.
                this.signal?.removeEventListener("abort", this.abort);
                for (const waiter of this.waiting.splice(0)) {
                    if (error === undefined) {
                        waiter.resolve({ value: undefined, done: true });
                    } else {
                        waiter.reject(error);
                    }
                }
            }
        }
        """#
    }
}
