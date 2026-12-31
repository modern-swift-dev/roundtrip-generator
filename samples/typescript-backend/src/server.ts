import express, { type Request } from "express";
import { z } from "zod";
import { createApp as createGeneratedApp } from "./app.js";
import { setTimeout as sleep } from "node:timers/promises";
import { generatedResponse, GeneratedValidationError } from "./generated/runtime.js";
import type { GeneratedBodyLimits, GeneratedMessageChannelOptions, StreamMessage } from "./generated/runtime.js";
import type { LocalizedNamedObject, PagedResults, PatchedUser, PrimitiveMatrix } from "./generated/models.js";
import type {
    GeneratedHandlers,
    ShowcaseEventStreamsWatchNotificationsEvent,
    ShowcaseWebSocketsChatClientMessage,
    ShowcaseWebSocketsChatServerMessage,
    GeneratedMultipartAdapterFactory,
    GeneratedRequestPolicy
} from "./generated/routes.js";

type RequestContext = { identity: string; order: string[] };
type Integration = { secured: GeneratedRequestPolicy<RequestContext> };
type UploadedPart = { filename?: string | undefined; contentType?: string | undefined; bytes: Uint8Array };
type Multipart = { futureProfilesUploadProfilePhoto: GeneratedMultipartAdapterFactory<UploadedPart> };

type DomainProfile = {
    id: string;
    firstName: string;
    biography?: string | null | undefined;
    createdAt: Date;
    privateGeometry: string;
    privatePaymentToken: string;
};

type ProfileFailure =
    | { status: 403; code: "FORBIDDEN" }
    | { status: 404; code: "PROFILE_NOT_FOUND" };

class ProfileError extends Error {
    readonly failure: ProfileFailure;

    constructor(failure: ProfileFailure) {
        super(failure.code);
        this.failure = failure;
    }
}

class UploadError extends Error {}

const profileInput = z.object({
    profileId: z.uuid(),
    fields: z.array(z.enum(["biography", "omit-biography", "invalid-output", "missing"])).optional(),
    apiKey: z.string()
});
const profileOutput = z.object({
    id: z.string(),
    firstName: z.string(),
    biography: z.string().nullable().optional(),
    createdAt: z.date(),
    privateGeometry: z.string(),
    privatePaymentToken: z.string()
}).transform((value) => ({
    id: value.id,
    firstName: value.firstName,
    biography: value.biography,
    createdAt: value.createdAt
}));

const ledgerEntry = z.object({
    entryName: z.string(),
    amount: z.bigint(),
    capturedAt: z.date(),
    evidence: z.instanceof(Uint8Array)
});
const ledgerInput = z.object({
    profileId: z.uuid(),
    apiKey: z.string(),
    body: z.object({ entries: z.array(ledgerEntry), totals: z.record(z.string(), z.bigint()) })
}).transform((value) => ({
    profileId: value.profileId,
    entries: value.body.entries,
    totals: value.body.totals,
    privateBalance: value.body.entries.reduce((sum, entry) => sum + entry.amount, 0n)
}));
const ledgerOutput = z.object({
    profileId: z.string(),
    entries: z.array(ledgerEntry),
    totals: z.record(z.string(), z.bigint()),
    privateBalance: z.bigint()
}).transform((value) => ({ entries: value.entries, totals: value.totals }));

export const bindings = {
    futureProfilesGetProfile: { input: profileInput, output: profileOutput },
    futureProfilesProcessLedger: { input: ledgerInput, output: ledgerOutput },
    // The contract leaves parts of these bodies to the application, which accepts them as they are.
    futureBodiesMatrix: { input: z.custom<PrimitiveMatrix>(), output: z.custom<PrimitiveMatrix>() },
    futureBodiesNames: { input: z.custom<PagedResults<LocalizedNamedObject>>(), output: z.custom<PagedResults<LocalizedNamedObject>>() }
};

const requestOrder = new WeakMap<Request, string[]>();
export const integration: Integration = {
    secured: {
        middleware: [(request, response, next) => {
            requestOrder.set(request, ["auth"]);
            if (request.get("authorization") !== "Bearer future-user") {
                response.status(401).json({ code: "AUTH_REQUIRED" });
                return;
            }
            next();
        }],
        context: (request) => {
            const order = requestOrder.get(request) ?? [];
            order.push("context");
            return { identity: "future-user", order };
        }
    }
};

function parseMultipart(request: Request): ReadonlyMap<string, readonly UploadedPart[]> {
    const contentType = request.get("content-type") ?? "";
    const boundaryMatch = /boundary=(?:"([^"]+)"|([^;]+))/.exec(contentType);
    if (!boundaryMatch || !(request.body instanceof Uint8Array)) {
        throw new UploadError("Missing multipart body or boundary");
    }
    const boundary = boundaryMatch[1] ?? boundaryMatch[2];
    const source = Buffer.from(request.body).toString("latin1");
    const parts = new Map<string, UploadedPart[]>();
    for (let section of source.split(`--${boundary}`).slice(1)) {
        if (section.startsWith("--")) break;
        if (section.startsWith("\r\n")) section = section.slice(2);
        if (section.endsWith("\r\n")) section = section.slice(0, -2);
        const separator = section.indexOf("\r\n\r\n");
        if (separator < 0) continue;
        const headers = section.slice(0, separator);
        const disposition = /content-disposition:\s*form-data;([^\r\n]*)/i.exec(headers)?.[1] ?? "";
        const name = /(?:^\s*|;\s*)name="([^"]+)"/i.exec(disposition)?.[1];
        if (!name) continue;
        const filename = /(?:^\s*|;\s*)filename="([^"]*)"/i.exec(disposition)?.[1];
        const partContentType = /content-type:\s*([^\r\n]+)/i.exec(headers)?.[1];
        const part: UploadedPart = {
            filename: filename || undefined,
            contentType: partContentType,
            bytes: Uint8Array.from(Buffer.from(section.slice(separator + 4), "latin1"))
        };
        parts.set(name, [...(parts.get(name) ?? []), part]);
    }
    return parts;
}

export const multipart: Multipart = {
    futureProfilesUploadProfilePhoto: ({ id, requiredParts, maxBodySize }) => {
        if (id !== "Future.Profiles.UploadProfilePhoto" || requiredParts.join(",") !== "file,metadata") {
            throw new Error("Unexpected multipart operation metadata");
        }
        return {
            middleware: [
                express.raw({ type: "multipart/form-data", limit: maxBodySize }),
                (request, _response, next) => {
                    requestOrder.get(request)?.push("upload");
                    next();
                }
            ],
            read: (request) => {
                const parts = parseMultipart(request);
                if (parts.get("file")?.[0]?.contentType !== "image/png") {
                    throw new UploadError("Only PNG profile photos are accepted");
                }
                return parts;
            }
        };
    }
};

/** What the notification stream observed, for the HTTP test. */
export const notificationStreamProbe = { cancelled: false, finished: false };
export const patchHandlerCalls = { count: 0 };
/** The last patch a user received, for the test with the generated client. */
export const userPatchProbe = { body: undefined as PatchedUser | undefined };

/** The last file or image the backend received, for the test with the generated client. */
export const uploadProbe = { body: undefined as Uint8Array | undefined };

async function* watchNotifications(
    channel: string | undefined,
    lastEventId: string | undefined,
    signal: AbortSignal
): AsyncGenerator<StreamMessage<ShowcaseEventStreamsWatchNotificationsEvent>> {
    notificationStreamProbe.cancelled = false;
    notificationStreamProbe.finished = false;
    let sequence = Number(lastEventId ?? "0");
    const nextId = () => String(sequence += 1);
    try {
        switch (channel) {
            case "slow":
                await sleep(60, undefined, { signal });
                yield { event: { type: "heartbeat" }, id: nextId() };
                return;
            case "invalid":
                yield { event: { type: "heartbeat" }, id: nextId() };
                yield {
                    event: {
                        type: "notification",
                        data: { objectType: "push", payload: { id: "not-a-uuid", title: "t", body: "b", customData: {} }, visibility: "public" }
                    },
                    id: nextId()
                };
                return;
            case "live":
                yield { event: { type: "heartbeat" }, id: nextId() };
                await new Promise((resolve) => signal.addEventListener("abort", resolve, { once: true }));
                notificationStreamProbe.cancelled = signal.aborted;
                return;
            default:
                yield {
                    event: {
                        type: "notification",
                        data: {
                            objectType: "email",
                            payload: {
                                id: "550e8400-e29b-41d4-a716-446655440000",
                                subject: "Welcome",
                                body: "Hello",
                                recipients: ["ada@example.com"]
                            },
                            visibility: "public",
                            sentAt: new Date("2026-09-21T12:34:56Z")
                        }
                    },
                    id: nextId()
                };
                yield { event: { type: "heartbeat" }, id: nextId() };
        }
    } finally {
        notificationStreamProbe.finished = true;
    }
}

/** What the chat channel observed, for the WebSocket test. */
export const chatProbe = { clientVersion: undefined as string | undefined, order: "", cancelled: false, finished: false };

async function* chat(
    nickname: string | undefined,
    incoming: AsyncIterable<ShowcaseWebSocketsChatClientMessage>
): AsyncGenerator<ShowcaseWebSocketsChatServerMessage> {
    const author = nickname ?? "anonymous";
    let sequence = 0;
    try {
        for await (const message of incoming) {
            switch (message.type) {
                case "say": {
                    const { requestId, text } = message.data;
                    if (text === "/close") {
                        yield { type: "roomClosing" };
                        return;
                    }
                    if (text.trim() === "") {
                        yield { type: "rejected", data: { requestId, reason: "Message text is blank" } };
                        break;
                    }
                    sequence += 1;
                    const messageId = `message-${sequence}`;
                    yield { type: "accepted", data: { requestId, messageId } };
                    yield { type: "message", data: { messageId, author, text, sentAt: new Date() } };
                    break;
                }
                case "typing":
                    yield { type: "memberTyping", data: { nickname: author } };
                    break;
            }
        }
    } finally {
        chatProbe.finished = true;
    }
}

export const handlers: GeneratedHandlers<typeof bindings, Integration, Multipart> = {
    futureProfilesGetProfile: async (input, context) => {
        if (context.identity !== "future-user") throw new ProfileError({ status: 403, code: "FORBIDDEN" });
        if (input.fields?.includes("missing")) throw new ProfileError({ status: 404, code: "PROFILE_NOT_FOUND" });
        return generatedResponse<DomainProfile>({
            id: input.fields?.includes("invalid-output") ? "not-a-uuid" : input.profileId,
            firstName: "Ada",
            biography: input.fields?.includes("omit-biography") ? undefined : null,
            createdAt: new Date("2026-09-21T12:34:56Z"),
            privateGeometry: "POLYGON(private)",
            privatePaymentToken: "payment-secret"
        }, { status: 200, headers: { "x-profile-owner": context.identity } });
    },
    futureProfilesPatchProfile: async (input) => {
        patchHandlerCalls.count += 1;
        return generatedResponse(input.body, { status: 200, headers: { "x-idempotency-key": input.idempotencyKey } });
    },
    futureProfilesUploadProfilePhoto: async (input, context) => {
        context.order.push("handler");
        const file = input.body.required.file[0];
        const metadata = input.body.required.metadata[0];
        if (new TextDecoder().decode(metadata.bytes) !== "profile") {
            throw new UploadError("Invalid profile metadata");
        }
        return generatedResponse({ profileId: input.profileId, byteCount: file.bytes.length }, {
            status: 201,
            headers: { "x-profile-owner": context.identity, "x-middleware-order": context.order.join(",") }
        });
    },
    futureProfilesProcessLedger: async (input, context) => {
        if (context.identity !== "future-user") throw new ProfileError({ status: 403, code: "FORBIDDEN" });
        return input;
    },
    futureProfilesRawReceipts: async (input) => input,
    showcaseEventStreamsWatchNotifications: async (input, _context, signal) =>
        watchNotifications(input.channel, input.lastEventId, signal),
    showcaseEventStreamsGenerateReport: async (input, context) => {
        if (context.identity !== "future-user" || input.body.query === "forbidden") {
            throw new ProfileError({ status: 403, code: "FORBIDDEN" });
        }
        const rowLimit = input.body.rowLimit ?? 2n;
        return (async function* () {
            yield { type: "progress" as const, data: { percent: 0.5 } };
            if (input.body.query === "unavailable") {
                yield { type: "failed" as const, data: { code: "SOURCE_UNAVAILABLE", message: "The report source is unavailable" } };
                return;
            }
            for (let index = 0n; index < rowLimit; index += 1n) {
                yield { type: "rowReady" as const, data: { index: 9223372036854775806n + index, value: `${input.body.query}-${index}` } };
            }
            yield { type: "completed" as const, data: { rowCount: rowLimit, completedAt: new Date("2026-09-21T12:34:56Z") } };
        })();
    },
    futureBodiesDrawing: async (input) => input,
    futureBodiesMatrix: async (input) => input,
    futureBodiesNotification: async (input) => input,
    futureBodiesNames: async (input) => input,
    futureBodiesOddNames: async (input) => input,
    adminUserPatch: async (input) => {
        userPatchProbe.body = input.body;
        return { id: input.userId };
    },
    adminConsentPatch: async (input) => ({ consentKey: input.consentId }),
    showcaseTransportUploadFile: async (input) => {
        uploadProbe.body = input.body;
        return { uploadId: "550e8400-e29b-41d4-a716-446655440000", bytes: BigInt(input.body.length), state: "stored" };
    },
    showcaseTransportUploadImage: async (input) => {
        uploadProbe.body = input.body;
        return { uploadId: "550e8400-e29b-41d4-a716-446655440000", bytes: BigInt(input.body.length), state: "stored" };
    },
    showcaseWebSocketsChat: async (input, context, incoming, signal) => {
        context.order.push("handler");
        chatProbe.clientVersion = input.clientVersion;
        chatProbe.order = context.order.join(",");
        chatProbe.cancelled = false;
        chatProbe.finished = false;
        signal.addEventListener("abort", () => { chatProbe.cancelled = true; }, { once: true });
        return chat(input.nickname, incoming);
    },
    showcaseParametersEchoDates: async (input) => {
        const startOfDay = (day: string | undefined) => day === undefined ? undefined : new Date(`${day}T00:00:00Z`);
        const dates = [
            startOfDay(input.pathDay), input.pathInstant,
            startOfDay(input.queryDay), input.queryInstant,
            startOfDay(input.headerDay), input.headerInstant,
            startOfDay(input.cookieDay), input.cookieInstant
        ];
        return { dates: dates.filter((date) => date !== undefined) };
    },
    showcaseParametersEchoValues: async (input) => input,
    showcaseNotesEchoNotes: async (input) => input,
    showcaseAgreementsCreateAgreement: async (input) => input,
    showcaseAgreementsReplaceAgreements: async (input) => input,
    showcaseRoutesGetUser: async (input) => ({ operation: "getUser", values: [input.id] }),
    showcaseRoutesDeleteUser: async (input) => ({ operation: "deleteUser", values: [input.userId] }),
    showcaseRoutesListPosts: async (input) => ({ operation: "listPosts", values: [input.userId] }),
    showcaseRoutesGetPost: async (input) => ({ operation: "getPost", values: [input.owner, input.id] }),
    showcaseRoutesGetMe: async () => ({ operation: "getMe", values: [] }),
    showcaseRoutesGetMyTeamSection: async (input) => ({ operation: "getMyTeamSection", values: [input.section] }),
    showcaseRoutesGetTeamEntry: async (input) => ({ operation: "getTeamEntry", values: [input.team, input.kind, input.entry] }),
    showcasePathsPlain: async () => ({ operation: "plain", values: [] }),
    showcasePathsEncoded: async () => ({ operation: "encoded", values: [] }),
    showcasePathsPunctuation: async () => ({ operation: "punctuation", values: [] }),
    showcasePathsPunctuationEncoded: async () => ({ operation: "punctuationEncoded", values: [] }),
    showcasePathsReserved: async () => ({ operation: "reserved", values: [] }),
    showcasePathsQuoted: async () => ({ operation: "quoted", values: [] }),
    showcasePathsPercent: async () => ({ operation: "percent", values: [] }),
    showcasePathsWildcards: async () => ({ operation: "wildcards", values: [] }),
    showcasePathsBatch: async () => ({ operation: "batch", values: [] }),
    showcasePathsUpper: async () => ({ operation: "upper", values: [] }),
    showcasePathsLower: async () => ({ operation: "lower", values: [] }),
    showcasePathsHyphen: async (input) => ({ operation: "hyphen", values: [input.userId] }),
    showcasePathsSymbols: async (input) => ({ operation: "symbols", values: [input.groupId] }),
    showcasePartialPathsItem: async (input) => ({ operation: "item", values: [input.id] }),
    showcasePartialPathsItemCancel: async (input) => ({ operation: "itemCancel", values: [input.id] }),
    showcasePartialPathsFile: async (input) => ({ operation: "file", values: [input.name] }),
    showcasePartialPathsPrice: async (input) => ({ operation: "price", values: [input.amount] }),
    showcasePartialPathsRange: async (input) => ({ operation: "range", values: [input.low, input.high] }),
    v1CatalogProductsListCategories: async () => [{ id: "c1", name: "Lighting" }],
    v1CatalogProductsGet: async (input) => ({ id: input.productId, name: "Lamp", priceCents: 1999n }),
    v2CatalogProductsListCategories: async () => [{ id: "c1", name: "Lighting" }],
    v2CatalogProductsGet: async (input) => ({ id: input.productId, title: "Lamp", price: { amount: "19.99", currency: "CAD" } })
};

export function createApp(eventStreamKeepAliveIntervalMs?: number, messageChannels?: GeneratedMessageChannelOptions, bodyLimits?: GeneratedBodyLimits) {
    const app = createGeneratedApp(handlers, bindings, { integration, multipart, eventStreamKeepAliveIntervalMs, messageChannels, bodyLimits });
    app.use((error: unknown, _request: Request, response: express.Response, _next: express.NextFunction) => {
        if (error instanceof ProfileError) {
            response.status(error.failure.status).json({ code: error.failure.code });
            return;
        }
        if (error instanceof UploadError) {
            response.status(415).json({ code: "UPLOAD_REJECTED" });
            return;
        }
        if (error instanceof GeneratedValidationError) {
            response.status(error.phase === "input" ? 400 : 500).json({ code: `GENERATED_${error.phase.toUpperCase()}` });
            return;
        }
        if (error instanceof Error && "status" in error && error.status === 413) {
            response.status(413).json({ code: "BODY_TOO_LARGE" });
            return;
        }
        response.status(500).json({ code: "UNEXPECTED" });
    });
    return app;
}
