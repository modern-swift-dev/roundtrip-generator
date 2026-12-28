// Generated code. Do not edit. Generator: TypeScriptApiGenerator.

export type ApiRequestPath =
    | { kind: "relative"; path: string }
    | { kind: "absolute"; url: string }
    | { kind: "runtime"; requestUrl: string | URL };

export type ApiFileContent = Blob | File | { blob: Blob; fileName?: string; contentType?: string };
export type MultipartPart = string | Blob | File | ArrayBuffer | ApiFileContent;
/** Parts by name. An array sends one part per element under the same name. */
export type MultipartBody = Record<string, MultipartPart | readonly MultipartPart[]>;

export interface ApiRequest {
    method: string;
    path: ApiRequestPath;
    queryParameters?: Record<string, string>;
    headers?: Record<string, string>;
    body?: unknown;
    contentType?: string | null;
    accept?: string;
}

export interface ApiResponse {
    statusCode: number;
    headers: Record<string, string[]>;
    body: ArrayBuffer | null;
    mimeType: string | null;
}

export interface ApiOperationResult<T> {
    value: T;
    response: ApiResponse;
}

export interface PagedResults<T> {
    results: T[];
    next?: string | null | undefined;
    count?: number | null | undefined;
}

export interface LocalizedData<T> {
    values: Record<string, T>;
}

export interface DateInterval {
    start: string;
    end: string;
}

/** One dispatched server-sent event: its `event:` name, joined `data:` lines and last event ID. */
export interface ServerSentEvent {
    event: string;
    data: string;
    id: string | null;
}

/** An event of a resumable stream with the last event ID received so far, to pass back as `lastEventId`. */
export interface StreamMessage<Event> {
    event: Event;
    id: string | null;
}

/** Decodes a declared event, or returns `undefined` to skip an undeclared one. */
export type ServerSentEventDecoder<T> = (serverSentEvent: ServerSentEvent) => T | undefined;

/** A field of a patch. On the wire, an unmodified field is absent, `null` deletes the value, and a value replaces it. */
export type PatchableValue<T> =
    | { state: "unmodified" }
    | { state: "modified"; value: T | null };

export type ApiKeyProvider = () => string | null | undefined | Promise<string | null | undefined>;
export type DefaultHeaderProvider = () => Record<string, string> | Promise<Record<string, string>>;
export type JsonEncoder<T> = (value: T) => unknown;
export type JsonDecoder<T> = (value: unknown) => T;

export interface ApiClientOptions {
    baseUrl?: string | URL | undefined;
    apiKey?: string | ApiKeyProvider | null | undefined;
    defaultHeaders?: Record<string, string> | DefaultHeaderProvider | undefined;
    /** Limits of message channels. */
    messageChannels?: MessageChannelOptions | undefined;
}

export class ApiError extends Error {
    readonly response?: ApiResponse | undefined;

    constructor(message: string, response?: ApiResponse) {
        super(message);
        this.response = response;
        this.name = "ApiError";
    }

    static invalidUrl(): ApiError {
        return new ApiError("Invalid URL");
    }

    /** A header value that is not printable ASCII, which servers would not all read as it was sent. */
    static invalidHeaderValue(name: string): ApiError {
        return new ApiError(`The value of the header ${name} is not printable ASCII`);
    }

    static missingApiKey(): ApiError {
        return new ApiError("Missing API key");
    }

    static invalidStatus(response: ApiResponse): ApiError {
        return new ApiError(`Invalid HTTP status: ${response.statusCode}`, response);
    }

    static streamingUnavailable(): ApiError {
        return new ApiError("Event streams require fetch response streaming");
    }

    /** A message channel whose handshake failed, including a refused one: browsers do not expose its status. */
    static connectionFailed(): ApiError {
        return new ApiError("Message channel connection failed");
    }

    static channelClosed(): ApiError {
        return new ApiError("Message channel is closed");
    }
}

export class ApiClient {
    private readonly baseUrl: string | URL | undefined;
    private readonly apiKeyValue: string | ApiKeyProvider | null | undefined;
    private readonly defaultHeaders: Record<string, string> | DefaultHeaderProvider | undefined;
    private readonly messageChannelLimits: MessageChannelLimits;

    constructor(options: ApiClientOptions = {}) {
        this.baseUrl = options.baseUrl;
        this.apiKeyValue = options.apiKey;
        this.defaultHeaders = options.defaultHeaders;
        this.messageChannelLimits = messageChannelLimits(options.messageChannels);
    }

    async apiKey(): Promise<string | null> {
        if (typeof this.apiKeyValue === "function") {
            return (await this.apiKeyValue()) ?? null;
        }
        return this.apiKeyValue ?? null;
    }

    async requireApiKey(): Promise<string> {
        const value = await this.apiKey();
        if (!value || value.length === 0) {
            throw ApiError.missingApiKey();
        }
        return value;
    }

    /** Aborting `signal` cancels the request. */
    async execute(
        request: ApiRequest,
        validStatusCodes: number[],
        decoder?: undefined,
        signal?: AbortSignal
    ): Promise<ApiResponse>;
    async execute<T>(
        request: ApiRequest,
        validStatusCodes: number[],
        decoder: JsonDecoder<T>,
        signal?: AbortSignal
    ): Promise<ApiOperationResult<T>>;
    async execute<T>(
        request: ApiRequest,
        validStatusCodes: number[],
        decoder?: JsonDecoder<T>,
        signal?: AbortSignal
    ): Promise<ApiResponse | ApiOperationResult<T>> {
        const response = await apiResponse(await this.fetch(request, signal));
        if (!validStatusCodes.includes(response.statusCode)) {
            throw ApiError.invalidStatus(response);
        }
        if (!decoder) {
            return response;
        }
        const value = decoder(await responseJson(response));
        return { value, response };
    }

    /** Aborting `signal` cancels the request. */
    async executeBinary(
        request: ApiRequest,
        validStatusCodes: number[],
        signal?: AbortSignal
    ): Promise<ApiOperationResult<ArrayBuffer>> {
        const response = await apiResponse(await this.fetch(request, signal));
        if (!validStatusCodes.includes(response.statusCode)) {
            throw ApiError.invalidStatus(response);
        }
        return { value: response.body ?? new ArrayBuffer(0), response };
    }

    /**
     * Opens a server-sent event stream and resolves once success headers arrive.
     *
     * Requires `fetch` response streaming (a readable `Response.body`), which some runtimes,
     * such as React Native, lack. Aborting `signal` or leaving iteration early closes the connection.
     * Undeclared events are skipped, `retry:` is ignored, and the client never reconnects on its own.
     */
    async executeEventStream<T>(
        request: ApiRequest,
        validStatusCodes: number[],
        decoder: ServerSentEventDecoder<T>,
        signal?: AbortSignal
    ): Promise<AsyncIterable<T>> {
        const fetched = await this.fetch(request, signal);
        if (!validStatusCodes.includes(fetched.status)) {
            throw ApiError.invalidStatus(await apiResponse(fetched));
        }
        if (!fetched.body) {
            throw ApiError.streamingUnavailable();
        }
        return decodeServerSentEvents(fetched.body, decoder);
    }

    /**
     * Opens a message channel over the global `WebSocket` and resolves once the server accepts the handshake.
     *
     * Browsers cannot set headers on a WebSocket, so every header, `Authorization` included, travels as a
     * `roundtrip.header.<name>.<value>` subprotocol entry after `roundtrip`. A refused handshake rejects with
     * `ApiError.connectionFailed()`. Aborting `signal` closes the channel. The client never reconnects on its own.
     */
    async openMessageChannel<ClientMessage, ServerMessage>(
        request: ApiRequest,
        encode: (message: ClientMessage) => ChannelMessageEnvelope,
        decode: (message: ChannelMessageEnvelope) => ServerMessage | undefined,
        signal?: AbortSignal
    ): Promise<MessageChannel<ClientMessage, ServerMessage>> {
        const url = new URL(buildUrl(request.path, this.baseUrl, request.queryParameters ?? {}));
        url.protocol = url.protocol === "https:" ? "wss:" : url.protocol === "http:" ? "ws:" : url.protocol;
        const headers = await this.requestHeaders(request);
        return connectMessageChannel(url.toString(), headers, encode, decode, this.messageChannelLimits, signal);
    }

    /** The default headers and those of the request, which replace default ones whatever their case. */
    private async requestHeaders(request: ApiRequest): Promise<Headers> {
        const headers = new Headers();
        const setAll = (values: Record<string, string>) => {
            for (const [name, value] of Object.entries(values)) {
                if (!/^[\t\x20-\x7e]*$/.test(value)) {
                    throw ApiError.invalidHeaderValue(name);
                }
                headers.set(name, value);
            }
        };
        setAll(await resolveHeaders(this.defaultHeaders));
        if (request.body !== undefined && request.body !== null) {
            // The body has a type of its own, which a multipart body needs for its boundary.
            headers.delete("Content-Type");
        }
        setAll(request.headers ?? {});
        return headers;
    }

    private async fetch(request: ApiRequest, signal?: AbortSignal): Promise<Response> {
        const url = buildUrl(request.path, this.baseUrl, request.queryParameters ?? {});
        const headers = await this.requestHeaders(request);
        if (request.accept && !headers.has("Accept")) {
            headers.set("Accept", request.accept);
        }

        let body: BodyInit | null = null;
        if (request.body !== undefined && request.body !== null) {
            // Bytes come first: they are sent unchanged, even when their media type is JSON.
            if (request.body instanceof Blob || request.body instanceof ArrayBuffer || request.body instanceof FormData) {
                body = request.body;
            } else if (!request.contentType && isMultipartBody(request.body)) {
                body = multipartFormData(request.body);
            } else {
                body = JSON.stringify(encodeJsonValue(request.body));
            }
            if (request.contentType && !(body instanceof FormData) && !headers.has("Content-Type")) {
                headers.set("Content-Type", request.contentType);
            }
        }

        return fetchFollowingRedirects(url, { method: request.method, headers, body, signal: signal ?? null });
    }
}

interface FetchOptions {
    method: string;
    headers: Headers;
    body: BodyInit | null;
    signal: AbortSignal | null;
}

/** The headers a request keeps when a redirect changes its origin: content negotiation and the description of the body. */
const crossOriginHeaders = [
    "accept",
    "accept-language",
    "accept-encoding",
    "content-type",
    "content-length",
    "content-encoding",
    "content-language",
    "user-agent"
];

/**
 * Follows redirects by the rules of `fetch`, which send the app's headers to any origin, except `Authorization` and
 * `Cookie`. This drops all of them when a redirect changes the origin, so no credentials go to another server. The
 * following hops do not have them either.
 */
async function fetchFollowingRedirects(url: string, { method, headers, body, signal }: FetchOptions): Promise<Response> {
    if (browserFollowsRedirects()) {
        return fetch(url, { method, headers, body, signal });
    }
    for (let redirects = 0; ; redirects += 1) {
        const response = await fetch(url, { method, headers, body, signal, redirect: "manual" });
        const location = response.headers.get("Location");
        if (![301, 302, 303, 307, 308].includes(response.status) || location === null) {
            return response;
        }
        await response.body?.cancel().catch(() => undefined);
        if (redirects === 20) {
            throw new TypeError("Too many redirects");
        }

        const target = redirectTarget(location, url);
        const isPost = method.toUpperCase() === "POST";
        const isRead = ["GET", "HEAD"].includes(method.toUpperCase());
        if (response.status === 303 ? !isRead : response.status < 303 && isPost) {
            method = "GET";
            body = null;
            ["Content-Type", "Content-Length", "Content-Encoding", "Content-Language", "Content-Location"].forEach((name) => headers.delete(name));
        }
        if (target.origin !== new URL(url).origin) {
            const kept = new Headers();
            headers.forEach((value, name) => {
                if (crossOriginHeaders.includes(name)) {
                    kept.set(name, value);
                }
            });
            headers = kept;
        }
        url = target.href;
    }
}

/** Resolves the location of a redirect, and refuses those `fetch` refuses. */
function redirectTarget(location: string, url: string): URL {
    // Headers have a character per byte, and servers send unencoded paths as UTF-8.
    const target = new URL(new TextDecoder().decode(Uint8Array.from(location, (character) => character.charCodeAt(0))), url);
    if (target.protocol !== "https:" && target.protocol !== "http:") {
        throw new TypeError("Redirect to a URL that is not HTTP");
    }
    if ((target.username !== "" || target.password !== "") && target.origin !== new URL(url).origin) {
        throw new TypeError("Redirect to another origin with credentials in the URL");
    }
    return target;
}

/**
 * Browsers hide redirects from scripts, so following them here would send the request twice. They only send the app's
 * headers to another origin that allows them through CORS. Unlike other runtimes, they drop a `Cookie` header.
 */
function browserFollowsRedirects(): boolean {
    return !new Request("http://localhost", { headers: { Cookie: "name=value" } }).headers.has("Cookie");
}

async function apiResponse(fetched: Response): Promise<ApiResponse> {
    const responseHeaders: Record<string, string[]> = {};
    fetched.headers.forEach((value, key) => {
        responseHeaders[key] = responseHeaders[key] ? [...responseHeaders[key], value] : [value];
    });
    return {
        statusCode: fetched.status,
        headers: responseHeaders,
        body: await fetched.arrayBuffer(),
        mimeType: fetched.headers.get("content-type")
    };
}

export function decodeStreamMessage<Event>(
    serverSentEvent: ServerSentEvent,
    decoder: ServerSentEventDecoder<Event>
): StreamMessage<Event> | undefined {
    const event = decoder(serverSentEvent);
    return event === undefined ? undefined : { event, id: serverSentEvent.id };
}

function decodeServerSentEvents<T>(
    body: ReadableStream<Uint8Array>,
    decoder: ServerSentEventDecoder<T>
): AsyncIterable<T> {
    const reader = body.getReader();
    const events = readServerSentEvents(reader, decoder);
    const finish = events.return.bind(events);
    // The `finally` of a generator does not run when it is closed before its first event is read, and only runs after
    // the pending read otherwise, so closing the stream closes the connection itself.
    events.return = async () => {
        await reader.cancel().catch(() => undefined);
        return finish();
    };
    return events;
}

async function* readServerSentEvents<T>(
    reader: ReadableStreamDefaultReader<Uint8Array>,
    decoder: ServerSentEventDecoder<T>
): AsyncGenerator<T, void, undefined> {
    const parser = new ServerSentEventParser();
    try {
        for (;;) {
            const { done, value } = await reader.read();
            for (const serverSentEvent of parser.push(done ? undefined : value)) {
                const event = decoder(serverSentEvent);
                if (event !== undefined) {
                    yield event;
                }
            }
            if (done) {
                return;
            }
        }
    } finally {
        // Closes the connection when iteration stops early or decoding fails.
        await reader.cancel().catch(() => undefined);
    }
}

/** Parses an `text/event-stream` body per the WHATWG HTML event stream interpretation rules. */
class ServerSentEventParser {
    private readonly textDecoder = new TextDecoder();
    /** The start of a line whose end has not arrived yet. Only new text is searched for line endings. */
    private unfinishedLine = "";
    private data = "";
    private eventType = "";
    private lastEventId: string | null = null;
    private skipLineFeed = false;

    /** Parses the next chunk, or the end of the stream when `chunk` is `undefined`. */
    push(chunk: Uint8Array | undefined): ServerSentEvent[] {
        let text = chunk ? this.textDecoder.decode(chunk, { stream: true }) : this.textDecoder.decode();
        if (text !== "" && this.skipLineFeed) {
            // The LF of a CRLF whose CR ended the previous chunk, which already ended that line.
            this.skipLineFeed = false;
            text = text.replace(/^\n/, "");
        }
        const serverSentEvents: ServerSentEvent[] = [];
        const lineBreak = /\r\n|\r|\n/g;
        let start = 0;
        let match: RegExpExecArray | null;
        while ((match = lineBreak.exec(text)) !== null) {
            const serverSentEvent = this.line(this.unfinishedLine + text.slice(start, match.index));
            this.unfinishedLine = "";
            if (serverSentEvent) {
                serverSentEvents.push(serverSentEvent);
            }
            start = lineBreak.lastIndex;
        }
        if (text.endsWith("\r")) {
            // The CR is a complete line ending; a LF starting the next chunk would be the rest of its CRLF.
            this.skipLineFeed = true;
        }
        // An incomplete event at the end of the stream is discarded.
        this.unfinishedLine = chunk ? this.unfinishedLine + text.slice(start) : "";
        return serverSentEvents;
    }

    private line(line: string): ServerSentEvent | undefined {
        if (line === "") {
            return this.dispatch();
        }
        if (line.startsWith(":")) {
            return undefined;
        }
        const colon = line.indexOf(":");
        const field = colon === -1 ? line : line.slice(0, colon);
        let value = colon === -1 ? "" : line.slice(colon + 1);
        if (value.startsWith(" ")) {
            value = value.slice(1);
        }
        switch (field) {
            case "event":
                this.eventType = value;
                break;
            case "data":
                this.data += `${value}\n`;
                break;
            case "id":
                if (!value.includes("\0")) {
                    this.lastEventId = value;
                }
                break;
            default:
                // `retry:` and unknown fields are ignored.
                break;
        }
        return undefined;
    }

    private dispatch(): ServerSentEvent | undefined {
        const data = this.data;
        const eventType = this.eventType;
        this.data = "";
        this.eventType = "";
        if (data === "") {
            return undefined;
        }
        return { event: eventType || "message", data: data.slice(0, -1), id: this.lastEventId || null };
    }
}

export function appendQueryParameter(values: Record<string, string>, key: string, value: unknown): void {
    if (value === null || value === undefined) {
        return;
    }
    if (Array.isArray(value)) {
        values[key] = value.map(encodeFormValue).join(",");
        return;
    }
    values[key] = encodeFormValue(value);
}

export function encodeFormValue(value: unknown): string {
    if (value instanceof Date) {
        return value.toISOString();
    }
    if (value instanceof URL) {
        return value.toString();
    }
    return String(value);
}

/**
 * Encodes a path parameter. Refuses an empty value, `.` and `..`: a URL resolves dot segments even when they
 * are percent-encoded, so the request would reach another endpoint.
 */
export function encodePathValue(value: string): string {
    if (value === "" || value === "." || value === "..") {
        throw ApiError.invalidUrl();
    }
    return encodeURIComponent(value);
}

export function makeCookieHeader(values: Record<string, string>): string | undefined {
    const cookies = Object.entries(values).map(([key, value]) => {
        return `${encodeURIComponent(key)}=${encodeURIComponent(value)}`;
    });
    return cookies.length > 0 ? cookies.join("; ") : undefined;
}

export function encodeJsonValue(value: unknown): unknown {
    if (value instanceof Date) {
        return value.toISOString();
    }
    if (value instanceof URL) {
        return value.toString();
    }
    if (value instanceof ArrayBuffer) {
        return arrayBufferToBase64(value);
    }
    if (Array.isArray(value)) {
        return value.map(encodeJsonValue);
    }
    if (value && typeof value === "object") {
        if ("toJSON" in value && typeof value.toJSON === "function") {
            // A type of the application, which `JSON.stringify` writes in its own way.
            return value;
        }
        const output: Record<string, unknown> = {};
        Object.entries(value).forEach(([key, item]) => {
            if (item !== undefined) {
                output[key] = encodeJsonValue(item);
            }
        });
        return output;
    }
    return value;
}

export function decodeDate(value: unknown): Date {
    return value instanceof Date ? value : new Date(String(value));
}

export function decodeUrl(value: unknown): URL {
    return value instanceof URL ? value : new URL(String(value));
}

export function decodeArrayBuffer(value: unknown): ArrayBuffer {
    if (value instanceof ArrayBuffer) {
        return value;
    }
    return base64ToArrayBuffer(String(value));
}

export function decodePagedResults<T>(value: unknown, decoder: JsonDecoder<T>): PagedResults<T> {
    const object = value as { results?: unknown[]; next?: string | null; count?: number | null };
    return {
        results: (object.results ?? []).map(decoder),
        next: object.next ?? null,
        count: object.count ?? null
    };
}

export function encodePagedResults<T>(page: PagedResults<T>, encoder: JsonEncoder<T>): unknown {
    return { results: page.results.map((item) => encoder(item)), next: page.next, count: page.count };
}

export function decodeLocalizedData<T>(value: unknown, decoder: JsonDecoder<T>): LocalizedData<T> {
    const object = value as { values?: Record<string, unknown> };
    return { values: Object.fromEntries(Object.entries(object.values ?? {}).map(([language, item]) => [language, decoder(item)])) };
}

export function encodeLocalizedData<T>(data: LocalizedData<T>, encoder: JsonEncoder<T>): unknown {
    return { values: Object.fromEntries(Object.entries(data.values).map(([language, item]) => [language, encoder(item)])) };
}

export function decodePatchableValue<T>(value: unknown, decoder: JsonDecoder<T>): PatchableValue<T> {
    if (value === undefined) {
        return { state: "unmodified" };
    }
    return { state: "modified", value: value === null ? null : decoder(value) };
}

/** Returns `undefined` for an unmodified field, which JSON leaves out. */
export function encodePatchableValue<T>(patch: PatchableValue<T>, encoder: JsonEncoder<T>): unknown {
    if (patch.state === "unmodified") {
        return undefined;
    }
    return patch.value === null ? null : encoder(patch.value);
}

/**
 * Checks that parsed JSON has the JSON kinds a schema requires, throwing a `TypeError` naming `path` if not.
 * Unknown object properties are allowed, so servers can add fields without breaking clients.
 */
export type JsonCheck = (value: unknown, path: string) => void;

/** Parses an event's JSON data and checks it, so a payload that does not match its schema ends the stream. */
export function parseEventData(serverSentEvent: ServerSentEvent, check: JsonCheck): unknown {
    const value: unknown = JSON.parse(serverSentEvent.data);
    check(value, serverSentEvent.event);
    return value;
}

function jsonCheckError(path: string, expected: string, value: unknown): TypeError {
    return new TypeError(value === undefined ? `${path} is missing` : `${path} must be ${expected}`);
}

export function checkJsonString(value: unknown, path: string): void {
    if (typeof value !== "string") {
        throw jsonCheckError(path, "a string", value);
    }
}

export function checkJsonNumber(value: unknown, path: string): void {
    if (typeof value !== "number") {
        throw jsonCheckError(path, "a number", value);
    }
}

export function checkJsonBoolean(value: unknown, path: string): void {
    if (typeof value !== "boolean") {
        throw jsonCheckError(path, "a boolean", value);
    }
}

/** Accepts any value, for types whose JSON shape the client does not know, such as mapped types. */
export const checkJsonAny: JsonCheck = () => {};

/** Accepts an absent value, but not `null`. */
export function checkJsonOptional(check: JsonCheck): JsonCheck {
    return (value, path) => {
        if (value !== undefined) {
            check(value, path);
        }
    };
}

/** Accepts an absent or `null` value. */
export function checkJsonNullable(check: JsonCheck): JsonCheck {
    return (value, path) => {
        if (value !== undefined && value !== null) {
            check(value, path);
        }
    };
}

export function checkJsonArray(item: JsonCheck): JsonCheck {
    return (value, path) => {
        if (!Array.isArray(value)) {
            throw jsonCheckError(path, "an array", value);
        }
        value.forEach((element, index) => item(element, `${path}[${index}]`));
    };
}

export function checkJsonMap(item: JsonCheck): JsonCheck {
    return (value, path) => {
        Object.entries(checkJsonObject(value, path, {})).forEach(([key, element]) => item(element, `${path}.${key}`));
    };
}

/** Checks an object's own properties by wire name and returns the object. */
export function checkJsonObject(value: unknown, path: string, properties: Record<string, JsonCheck>): Record<string, unknown> {
    if (typeof value !== "object" || value === null || Array.isArray(value)) {
        throw jsonCheckError(path, "an object", value);
    }
    const object = value as Record<string, unknown>;
    Object.entries(properties).forEach(([key, check]) => {
        check(Object.prototype.hasOwnProperty.call(object, key) ? object[key] : undefined, `${path}.${key}`);
    });
    return object;
}

export function checkJsonPagedResults(item: JsonCheck): JsonCheck {
    return (value, path) => {
        checkJsonObject(value, path, {
            results: checkJsonArray(item),
            next: checkJsonNullable(checkJsonString),
            count: checkJsonNullable(checkJsonNumber)
        });
    };
}

export function checkJsonLocalizedData(item: JsonCheck): JsonCheck {
    return (value, path) => {
        checkJsonObject(value, path, { values: checkJsonMap(item) });
    };
}

export async function responseJson(response: ApiResponse): Promise<unknown> {
    if (!response.body || response.body.byteLength === 0) {
        return null;
    }
    return JSON.parse(new TextDecoder().decode(response.body));
}

function buildUrl(path: ApiRequestPath, baseUrl: string | URL | undefined, query: Record<string, string>): string {
    let url: URL;
    switch (path.kind) {
        case "relative":
            if (!baseUrl) {
                throw ApiError.invalidUrl();
            }
            // Appended to the base URL's own path, if any, instead of replacing it.
            url = new URL(`${new URL(baseUrl).href.replace(/\/*([?#].*)?$/, "")}/${path.path.replace(/^\/+/, "")}`);
            break;
        case "absolute":
            url = new URL(path.url);
            break;
        case "runtime":
            url = new URL(path.requestUrl);
            break;
    }
    const added = new URLSearchParams(query).toString();
    if (added !== "") {
        // `searchParams` would encode the URL's own query again, which breaks signed URLs.
        url.search = url.search === "" ? added : `${url.search}&${added}`;
    }
    return url.toString();
}

async function resolveHeaders(provider: Record<string, string> | DefaultHeaderProvider | undefined): Promise<Record<string, string>> {
    if (!provider) {
        return {};
    }
    return typeof provider === "function" ? await provider() : provider;
}

function isMultipartBody(value: unknown): value is MultipartBody {
    return !!value && typeof value === "object" && !(value instanceof Blob) && !(value instanceof ArrayBuffer);
}

function isMultipartPartList(value: MultipartPart | readonly MultipartPart[]): value is readonly MultipartPart[] {
    return Array.isArray(value);
}

function multipartFormData(body: MultipartBody): FormData {
    const formData = new FormData();
    const parts = Object.entries(body).flatMap(([name, value]) => (isMultipartPartList(value) ? value : [value]).map((part) => [name, part] as const));
    parts.forEach(([name, part]) => {
        if (part instanceof File) {
            formData.append(name, part, part.name);
        } else if (part instanceof Blob) {
            formData.append(name, part);
        } else if (part instanceof ArrayBuffer) {
            formData.append(name, new Blob([part]));
        } else if (typeof part === "object" && part !== null && "blob" in part) {
            const { blob, contentType, fileName = blob instanceof File ? blob.name : undefined } = part as Exclude<ApiFileContent, Blob>;
            formData.append(name, contentType ? new Blob([blob], { type: contentType }) : blob, fileName);
        } else {
            formData.append(name, String(part));
        }
    });
    return formData;
}

export function arrayBufferToBase64(buffer: ArrayBuffer): string {
    const bytes = new Uint8Array(buffer);
    const chunks: string[] = [];
    // Keep arguments bounded and align chunks to complete base64 triplets.
    const chunkSize = 24_576;
    for (let offset = 0; offset < bytes.length; offset += chunkSize) {
        chunks.push(btoa(String.fromCharCode(...bytes.subarray(offset, offset + chunkSize))));
    }
    return chunks.join("");
}

export function base64ToArrayBuffer(value: string): ArrayBuffer {
    const binary = atob(value);
    const bytes = new Uint8Array(binary.length);
    for (let index = 0; index < binary.length; index += 1) {
        bytes[index] = binary.charCodeAt(index);
    }
    return bytes.buffer;
}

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
