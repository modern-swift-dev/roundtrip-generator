// Generated code. Do not edit. Generator: TypeScriptBackendGenerator.

import { once } from "node:events";
import { ServerResponse, validateHeaderName, validateHeaderValue, type IncomingMessage, type Server } from "node:http";
import type { Socket } from "node:net";
import type { Duplex } from "node:stream";
import { TLSSocket } from "node:tls";
import { WebSocketServer, type RawData, type WebSocket } from "ws";
import type { RequestHandler } from "express";
import { parse, parseNumberAndBigInt, stringify } from "lossless-json";

export class GeneratedValidationError extends Error {
    readonly operationId: string;
    readonly phase: "input" | "output";
    override readonly cause: unknown;

    constructor(operationId: string, phase: "input" | "output", cause: unknown) {
        super(`Generated ${phase} validation failed for ${operationId}`);
        this.name = "GeneratedValidationError";
        this.operationId = operationId;
        this.phase = phase;
        this.cause = cause;
    }
}

/** Marks a `GeneratedResponse`. A symbol, so no JSON value can pass for one. */
export const generatedResponseBrand: unique symbol = Symbol.for("roundtrip.generated-response");

/** A handler's response with its status and headers, made by `generatedResponse`. */
export interface GeneratedResponse<T> {
    readonly [generatedResponseBrand]: true;
    readonly status: number;
    readonly headers: Record<string, string>;
    readonly value: T;
}

export interface GeneratedResponseOptions {
    status?: number;
    headers?: Record<string, string>;
}

export function generatedResponse<T>(value: T, options: GeneratedResponseOptions = {}): GeneratedResponse<T> {
    return {
        [generatedResponseBrand]: true,
        status: options.status ?? 200,
        headers: options.headers ?? {},
        value
    };
}

export function isGeneratedResponse(value: unknown): value is GeneratedResponse<unknown> {
    return typeof value === "object" && value !== null && generatedResponseBrand in value;
}

export function normalizeGeneratedResponse<T>(value: T | GeneratedResponse<T>, defaultStatus: number): GeneratedResponse<T> {
    return isGeneratedResponse(value) ? value as GeneratedResponse<T> : generatedResponse(value, { status: defaultStatus });
}

export function validateGeneratedResponseStatus(status: number, validStatuses: readonly number[]): void {
    if (!Number.isInteger(status) || !validStatuses.includes(status)) {
        throw new Error(`Unexpected response status: ${status}`);
    }
}

/** Sets the declared headers of a response, or none of them if one is invalid. */
export function setGeneratedResponseHeaders(response: ServerResponse, headers: Readonly<Record<string, string>>): void {
    const entries = Object.entries(headers);
    for (const [name, value] of entries) {
        validateHeaderName(name);
        validateHeaderValue(name, value);
    }
    for (const [name, value] of entries) {
        response.setHeader(name, value);
    }
}

export function generatedResponseHasBody(status: number): boolean {
    return !(status >= 100 && status < 200) && ![204, 205, 304].includes(status);
}

/** An event of a resumable stream with the SSE `id:` that clients send back as `Last-Event-ID`. */
export interface StreamMessage<Event> {
    readonly event: Event;
    readonly id?: string | undefined;
}

/** One validated server-sent event: its wire name, JSON data (absent for an event without data) and optional id. */
export interface GeneratedEventFrame {
    readonly event: string;
    readonly data?: string;
    readonly id?: string | undefined;
}

export function formatGeneratedEventFrame(frame: GeneratedEventFrame): string {
    const lines = [`event: ${frame.event}`];
    if (frame.id !== undefined) {
        if (typeof frame.id !== "string" || /[\r\n\0]/.test(frame.id)) {
            throw new Error("Invalid event id");
        }
        lines.push(`id: ${frame.id}`);
    }
    if (frame.data === undefined) {
        lines.push("data:");
    } else {
        for (const line of frame.data.split(/\r\n|\r|\n/)) {
            lines.push(`data: ${line}`);
        }
    }
    return `${lines.join("\n")}\n\n`;
}

/** The largest request bodies that generated routes accept, in bytes. A larger one is refused with `413`. */
export interface GeneratedBodyLimits {
    /** The limit of JSON bodies. Defaults to 1 MB. */
    json?: number;
    /** The limit of binary, file and multipart bodies. Defaults to 20 MB. */
    upload?: number;
}

export function generatedBodyLimits(limits: GeneratedBodyLimits | undefined): Required<GeneratedBodyLimits> {
    const { json = 1024 * 1024, upload = 20 * 1024 * 1024 } = limits ?? {};
    if (!(json > 0) || !(upload > 0)) {
        throw new Error("Body limits must be positive numbers of bytes");
    }
    return { json, upload };
}

/** Refuses an upload by its `Content-Length`, with the same error as Express's body parsers. */
export function generatedUploadLimit(limit: number): RequestHandler {
    return (request, _response, next) => {
        if (Number(request.headers["content-length"] ?? 0) > limit) {
            next(Object.assign(new Error("request entity too large"), { status: 413, statusCode: 413, type: "entity.too.large" }));
            return;
        }
        next();
    };
}

export function isGeneratedBodyTooLarge(error: unknown): boolean {
    return error instanceof Error && "type" in error && error.type === "entity.too.large";
}

export function generatedEventStreamKeepAliveInterval(milliseconds: number | undefined): number {
    if (milliseconds === undefined) {
        return 15_000;
    }
    if (!Number.isFinite(milliseconds) || milliseconds <= 0) {
        throw new Error("Event stream keep-alive interval must be a positive number of milliseconds");
    }
    return milliseconds;
}

function isAsyncIterable(value: unknown): value is AsyncIterable<unknown> {
    return typeof value === "object"
        && value !== null
        && typeof (value as Partial<AsyncIterable<unknown>>)[Symbol.asyncIterator] === "function";
}

/**
 * Waits for `operation`, or until `signal` aborts. Its abort listener only lives as long as the operation, while each
 * `Promise.race` against one promise for the whole stream would stay in memory until the stream ends.
 */
function untilAborted<Result>(operation: Result | PromiseLike<Result>, signal: AbortSignal): Promise<Result | "aborted"> {
    return new Promise((resolve, reject) => {
        const abort = () => resolve("aborted");
        if (signal.aborted) {
            abort();
        }
        signal.addEventListener("abort", abort, { once: true });
        Promise.resolve(operation).then(resolve, reject).finally(() => signal.removeEventListener("abort", abort));
    });
}

/**
 * Creates the signal controller for an event stream route. Closing the response before it ends aborts it, also when the
 * client already left.
 */
export function createGeneratedEventStreamAbortController(response: ServerResponse): AbortController {
    const controller = new AbortController();
    if (response.destroyed) {
        controller.abort();
    }
    response.once("close", () => {
        if (!response.writableEnded) {
            controller.abort();
        }
    });
    return controller;
}

/**
 * Streams the handler's events as server-sent events.
 *
 * It rejects only before the headers are sent, when the response value is not an `AsyncIterable`.
 * Afterwards, a handler error or an event that fails validation aborts the connection. A client
 * disconnect (which aborts `controller`) or an aborted stream also calls `return()` on the iterator.
 * When nobody can read the stream, because the client already left or the request is a `HEAD`, it does so
 * without reading any event.
 */
export async function sendGeneratedEventStream<Item>(
    response: ServerResponse,
    output: GeneratedResponse<unknown>,
    controller: AbortController,
    keepAliveIntervalMs: number,
    encode: (item: Item) => GeneratedEventFrame
): Promise<void> {
    if (!isAsyncIterable(output.value)) {
        throw new Error("Event stream response value must be an AsyncIterable");
    }
    const iterator = (output.value as AsyncIterable<Item>)[Symbol.asyncIterator]();
    const cancel = () => {
        controller.abort();
        void Promise.resolve().then(() => iterator.return?.()).catch(() => undefined);
    };
    if (controller.signal.aborted) {
        cancel();
        return;
    }
    setGeneratedResponseHeaders(response, output.headers);
    response.statusCode = output.status;
    response.setHeader("Content-Type", "text/event-stream");
    response.setHeader("Cache-Control", "no-cache");
    response.setHeader("X-Accel-Buffering", "no");
    if (response.req.method === "HEAD") {
        response.end();
        cancel();
        return;
    }
    response.flushHeaders();

    const closed = new Promise<void>((resolve) => response.once("close", () => resolve()));
    const keepAlive = setInterval(() => {
        if (!response.writableEnded && !response.destroyed) {
            response.write(": keep-alive\n\n");
        }
    }, keepAliveIntervalMs);
    let completed = false;
    let flushed: Promise<void> = Promise.resolve();
    try {
        while (!controller.signal.aborted) {
            const result = await untilAborted(iterator.next(), controller.signal);
            if (result === "aborted") {
                break;
            }
            if (result.done) {
                completed = true;
                break;
            }
            const frame = formatGeneratedEventFrame(encode(result.value));
            let accepted = true;
            flushed = new Promise<void>((resolve) => {
                accepted = response.write(frame, () => resolve());
            });
            if (!accepted) {
                await untilAborted(once(response, "drain"), controller.signal);
            }
        }
    } catch {
        // A handler error or an invalid event after the headers were sent aborts the connection.
    } finally {
        clearInterval(keepAlive);
    }
    if (completed) {
        response.end();
        return;
    }
    cancel();
    // Close the connection without ending the response once the events already written are flushed,
    // so clients receive them and then see a transport error.
    await Promise.race([flushed, closed]);
    const { socket } = response;
    if (response.chunkedEncoding && socket) {
        // `URLSession` takes a connection that closes between two chunks for the end of the response, so the
        // connection closes inside a chunk that never gets its content.
        await new Promise<void>((resolve) => socket.write("1\r\n", () => resolve()));
    }
    response.destroy();
}

export function parseJsonBody(value: unknown): unknown {
    if (typeof value !== "string" && !(value instanceof Uint8Array)) {
        return value;
    }
    const text = typeof value === "string" ? value : new TextDecoder("utf-8", { fatal: true }).decode(value);
    return parse(text, undefined, { parseNumber: parseNumberAndBigInt });
}

export function stringifyJsonResponse(value: unknown): string {
    const text = stringify(value);
    if (text === undefined) {
        throw new Error("Response cannot be represented as JSON");
    }
    return text;
}

export function lazySchema<Schema>(build: () => Schema): () => Schema {
    let schema: Schema | undefined;
    return () => schema ??= build();
}

export function isValidISODate(value: string): boolean {
    const format = /^\d{4}-\d{2}-\d{2}T(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|[+-](?:[01]\d|2[0-3]):[0-5]\d)$/;
    return format.test(value)
        && isValidCalendarDate(value.slice(0, 10))
        && Number.isFinite(Date.parse(value));
}

export function parseDate(value: unknown): Date {
    if (typeof value !== "string" || !isValidISODate(value)) {
        throw new Error("Invalid ISO-8601 date");
    }
    return new Date(value);
}

export function serializeDate(value: Date): string {
    if (!(value instanceof Date) || !Number.isFinite(value.getTime())) {
        throw new Error("Invalid date");
    }
    return value.toISOString();
}

export function isValidURL(value: string): boolean {
    try {
        new URL(value);
        return true;
    } catch {
        return false;
    }
}

export function parseURL(value: unknown): URL {
    if (typeof value !== "string" || !isValidURL(value)) {
        throw new Error("Invalid URL");
    }
    return new URL(value);
}

export function serializeURL(value: URL): string {
    if (!(value instanceof URL)) {
        throw new Error("Invalid URL");
    }
    return value.toString();
}

export function isValidBase64(value: string): boolean {
    // Without a repeated group, whose backtracking overflows the stack on a value of some megabytes.
    return value.length % 4 === 0 && /^[A-Za-z0-9+/]*={0,2}$/.test(value);
}

export function base64ToUint8Array(value: unknown): Uint8Array {
    if (typeof value !== "string" || !isValidBase64(value)) {
        throw new Error("Invalid base64 value");
    }
    return decodeValidBase64(value);
}

/** Decodes base64 that `isValidBase64` has already accepted. */
export function decodeValidBase64(value: string): Uint8Array {
    const binary = atob(value);
    const bytes = new Uint8Array(binary.length);
    for (let index = 0; index < binary.length; index += 1) {
        bytes[index] = binary.charCodeAt(index);
    }
    return bytes;
}

export function uint8ArrayToBase64(value: Uint8Array): string {
    if (!(value instanceof Uint8Array)) {
        throw new Error("Invalid binary value");
    }
    const chunks: string[] = [];
    const chunkSize = 24_576;
    for (let offset = 0; offset < value.length; offset += chunkSize) {
        chunks.push(btoa(String.fromCharCode(...value.subarray(offset, offset + chunkSize))));
    }
    return chunks.join("");
}

export function isValidUUID(value: string): boolean {
    return /^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$/.test(value);
}

export function isValidCalendarDate(value: string): boolean {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(value)) {
        return false;
    }
    const date = new Date(`${value}T00:00:00.000Z`);
    return Number.isFinite(date.getTime()) && date.toISOString().slice(0, 10) === value;
}

export function isValidLocalTime(value: string): boolean {
    return /^(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?$/.test(value);
}

/** A whole number in the given range. `parseJsonBody` reads one written with a fraction, such as `1.0`, as a `number`. */
export function parseInteger(value: number | bigint, minimum: bigint, maximum: bigint): bigint {
    const integer = typeof value === "bigint" ? value : Number.isSafeInteger(value) ? BigInt(value) : null;
    if (integer === null || integer < minimum || integer > maximum) {
        throw new Error("Integer is outside the supported range");
    }
    return integer;
}

export function parseNarrowInteger(value: number | bigint, minimum: bigint, maximum: bigint): number {
    return Number(parseInteger(value, minimum, maximum));
}

/** The entries of a dictionary, which is a plain object. */
export function dictionaryEntries<Value>(value: Readonly<Record<string, Value>>): [string, Value][] {
    if (Object.prototype.toString.call(value) !== "[object Object]") {
        throw new Error("Invalid dictionary");
    }
    return Object.entries(value);
}

/** The closest double to a JSON number, which `parseJsonBody` reads as a `bigint` when it is written as an integer. */
export function parseDouble(value: number | bigint): number {
    const double = Number(value);
    if (!Number.isFinite(double)) {
        throw new Error("Number is outside the supported range");
    }
    return double;
}

type ParameterRequest = {
    params: Record<string, string | string[] | undefined>;
    query: unknown;
    get(name: string): string | undefined;
};

export function readRequestParameter(
    request: ParameterRequest,
    location: "path" | "query" | "header" | "cookie",
    name: string
): string | undefined {
    switch (location) {
        case "path": {
            const value = request.params[name];
            if (Array.isArray(value)) {
                throw new Error(`Invalid ${location} parameter: ${name}`);
            }
            return value;
        }
        case "query": {
            const query = request.query;
            if (typeof query !== "object" || query === null || Array.isArray(query)) {
                return undefined;
            }
            const value = (query as Record<string, unknown>)[name];
            if (value === undefined) {
                return undefined;
            }
            if (typeof value === "string") {
                return value;
            }
            if (Array.isArray(value) && value.every((item) => typeof item === "string")) {
                return (value as string[]).join(",");
            }
            throw new Error(`Invalid ${location} parameter: ${name}`);
        }
        case "header":
            return request.get(name);
        case "cookie":
            return readCookie(request.get("Cookie"), name);
    }
}

function readCookie(header: string | undefined, name: string): string | undefined {
    if (header === undefined) {
        return undefined;
    }
    for (const item of header.split(";")) {
        const separator = item.indexOf("=");
        if (separator < 0) {
            continue;
        }
        const cookieName = item.slice(0, separator).trim();
        if (cookieName !== name && cookieName !== encodeURIComponent(name)) {
            continue;
        }
        const value = item.slice(separator + 1).trim().replace(/^"(.*)"$/, "$1");
        try {
            return decodeURIComponent(value);
        } catch {
            throw new Error(`Invalid cookie parameter: ${name}`);
        }
    }
    return undefined;
}

export function parseParameterString(value: string | undefined, name: string, required: boolean): string | undefined {
    if (value === undefined) {
        if (required) {
            throw new Error(`Missing parameter: ${name}`);
        }
        return undefined;
    }
    return value;
}

/** The text of a parameter that is not a string: an empty value is missing. */
export function parseParameterText(value: string | undefined, name: string, required: boolean): string | undefined {
    return parseParameterString(value === "" ? undefined : value, name, required);
}

/** The comma-separated items of an array, without the spaces and tabs around them. Empty items are ignored. */
export function parseParameterArray(value: string | undefined, name: string, required: boolean): string[] | undefined {
    if (value === undefined) {
        if (required) {
            throw new Error(`Missing parameter: ${name}`);
        }
        return undefined;
    }
    return value.split(",").map((item) => item.replace(/^[ \t]+|[ \t]+$/g, "")).filter((item) => item !== "");
}

export function parseParameterBoolean(value: string | undefined, name: string, required: boolean): boolean | undefined {
    const text = parseParameterText(value, name, required);
    if (text === undefined) {
        return undefined;
    }
    if (text === "true") {
        return true;
    }
    if (text === "false") {
        return false;
    }
    throw new Error(`Invalid boolean parameter: ${name}`);
}

export function parseParameterBigInt(
    value: string | undefined,
    name: string,
    required: boolean,
    minimum?: bigint,
    maximum?: bigint
): bigint | undefined {
    const text = parseParameterText(value, name, required);
    if (text === undefined || !/^[+-]?\d+$/.test(text)) {
        if (text === undefined) {
            return undefined;
        }
        throw new Error(`Invalid integer parameter: ${name}`);
    }
    try {
        const integer = BigInt(text);
        if ((minimum !== undefined && integer < minimum) || (maximum !== undefined && integer > maximum)) {
            throw new Error(`Integer parameter is outside the supported range: ${name}`);
        }
        return integer;
    } catch {
        throw new Error(`Invalid integer parameter: ${name}`);
    }
}

export function parseParameterNarrowInteger(
    value: string | undefined,
    name: string,
    required: boolean,
    minimum: number,
    maximum: number
): number | undefined {
    const text = parseParameterText(value, name, required);
    if (text === undefined) {
        return undefined;
    }
    if (!/^[+-]?\d+$/.test(text)) {
        throw new Error(`Invalid integer parameter: ${name}`);
    }
    const integer = Number(text);
    if (!Number.isSafeInteger(integer) || integer < minimum || integer > maximum) {
        throw new Error(`Integer parameter is outside the supported range: ${name}`);
    }
    return integer;
}

export function parseParameterDateTime(value: string | undefined, name: string, required: boolean): Date | undefined {
    const text = parseParameterText(value, name, required);
    return text === undefined ? undefined : parseDate(text);
}

export function parseParameterDate(value: string | undefined, name: string, required: boolean): string | undefined {
    const text = parseParameterText(value, name, required);
    if (text !== undefined && !isValidCalendarDate(text)) {
        throw new Error(`Invalid date parameter: ${name}`);
    }
    return text;
}

export function parseParameterTime(value: string | undefined, name: string, required: boolean): string | undefined {
    const text = parseParameterText(value, name, required);
    if (text !== undefined && !isValidLocalTime(text)) {
        throw new Error(`Invalid time parameter: ${name}`);
    }
    return text;
}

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
const generatedReservedSubprotocolHeaders: ReadonlySet<string> = new Set(["cf-connecting-ip", "connection", "content-length", "cookie", "expect", "forwarded", "host", "keep-alive", "origin", "referer", "te", "trailer", "transfer-encoding", "true-client-ip", "upgrade", "via", "x-client-ip", "x-cluster-client-ip", "x-real-ip"]);
const generatedReservedSubprotocolHeaderPrefixes: readonly string[] = ["proxy-", "sec-", "x-forwarded-"];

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
