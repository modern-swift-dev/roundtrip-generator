// Generated code. Do not edit. Generator: TypeScriptBackendGenerator.

import express, { type Application, type NextFunction, type Request, type RequestHandler, type Response } from "express";
import { z } from "zod";
import type {
    GeneratedBodyLimits,
    GeneratedChannelMessageEnvelope,
    GeneratedEventFrame,
    GeneratedMessageChannelOptions,
    GeneratedResponse,
    StreamMessage
} from "./runtime.js";
import {
    GeneratedValidationError,
    createGeneratedEventStreamAbortController,
    createGeneratedMessageChannelServer,
    generatedBodyLimits,
    generatedEventStreamKeepAliveInterval,
    generatedResponse,
    generatedResponseHasBody,
    generatedUploadLimit,
    isGeneratedBodyTooLarge,
    isGeneratedHandshake,
    lazySchema,
    normalizeGeneratedResponse,
    parseJsonBody,
    parseParameterArray,
    parseParameterBigInt,
    parseParameterBoolean,
    parseParameterDate,
    parseParameterDateTime,
    parseParameterNarrowInteger,
    parseParameterString,
    parseParameterText,
    parseParameterTime,
    readRequestParameter,
    sendGeneratedEventStream,
    serveGeneratedMessageChannel,
    setGeneratedResponseHeaders,
    stringifyJsonResponse,
    takeGeneratedUpgrade,
    validateGeneratedResponseStatus
} from "./runtime.js";
import * as Models from "./models.js";

const generatedSchema1 = lazySchema(() => z.array(z.string()));
const generatedSchema2 = lazySchema(() => z.array(Models.ProductCategoryWireSchema()));
const generatedSchema3 = lazySchema(() => Models.PagedResultsWireSchema(Models.LocalizedNamedObjectWireSchema()));
const generatedSchema4 = lazySchema(() => z.array(Models.AgreementWireSchema()));
const generatedSchema5 = lazySchema(() => Models.PagedResultsWireSchema(Models.IdentifiedUserWireSchema()));

export type GeneratedOperationId =
    | "Future.Profiles.GetProfile"
    | "Future.Profiles.PatchProfile"
    | "Future.Profiles.UploadProfilePhoto"
    | "Future.Profiles.ProcessLedger"
    | "Future.Profiles.RawReceipts"
    | "Future.Bodies.Drawing"
    | "Future.Bodies.Matrix"
    | "Future.Bodies.Notification"
    | "Future.Bodies.Names"
    | "Future.Bodies.OddNames"
    | "Showcase.EventStreams.WatchNotifications"
    | "Showcase.EventStreams.GenerateReport"
    | "Showcase.WebSockets.Chat"
    | "Showcase.Parameters.EchoDates"
    | "Showcase.Parameters.EchoValues"
    | "Showcase.Parameters.EchoTimes"
    | "Showcase.Parameters.EchoNames"
    | "Showcase.Parameters.EchoParts"
    | "Showcase.Routes.GetUser"
    | "Showcase.Routes.DeleteUser"
    | "Showcase.Routes.ListPosts"
    | "Showcase.Routes.GetPost"
    | "Showcase.Routes.GetMe"
    | "Showcase.Routes.GetMyTeamSection"
    | "Showcase.Routes.GetTeamEntry"
    | "Showcase.Paths.Plain"
    | "Showcase.Paths.Encoded"
    | "Showcase.Paths.Punctuation"
    | "Showcase.Paths.PunctuationEncoded"
    | "Showcase.Paths.Reserved"
    | "Showcase.Paths.Quoted"
    | "Showcase.Paths.Percent"
    | "Showcase.Paths.Wildcards"
    | "Showcase.Paths.Batch"
    | "Showcase.Paths.Upper"
    | "Showcase.Paths.Lower"
    | "Showcase.Paths.Hyphen"
    | "Showcase.Paths.Symbols"
    | "Showcase.PartialPaths.Item"
    | "Showcase.PartialPaths.ItemCancel"
    | "Showcase.PartialPaths.File"
    | "Showcase.PartialPaths.Price"
    | "Showcase.PartialPaths.Range"
    | "Showcase.Transport.UploadMultipart"
    | "Showcase.Transport.UploadFile"
    | "Showcase.Transport.UploadBinary"
    | "Showcase.Transport.UploadImage"
    | "Showcase.Transport.DeleteWithBody"
    | "Showcase.Notes.EchoNotes"
    | "Showcase.Agreements.CreateAgreement"
    | "Showcase.Agreements.ReplaceAgreements"
    | "Admin.User.Create"
    | "Admin.User.Update"
    | "Admin.User.Patch"
    | "Admin.User.Delete"
    | "Admin.User.List"
    | "Admin.User.Get"
    | "Admin.Consent.Create"
    | "Admin.Consent.Patch"
    | "Admin.Consent.Get"
    | "V1Catalog.Products.ListCategories"
    | "V1Catalog.Products.Get"
    | "V2Catalog.Products.ListCategories"
    | "V2Catalog.Products.Get";

export type GeneratedSchemaBinding<Output = unknown, Input = unknown> = z.ZodType<Output, Input>;

export interface GeneratedOperationBinding<HandlerInput = unknown, HandlerOutput = unknown, WireOutput = unknown> {
    input?: GeneratedSchemaBinding<HandlerInput>;
    output?: GeneratedSchemaBinding<WireOutput, HandlerOutput>;
}

/** Bindings of an event-stream operation: an input schema, and one schema per event, keyed by mapped name, that turns the handler's value into the event data. */
export interface GeneratedEventStreamBinding<EventData = Record<string, unknown>> {
    input?: GeneratedSchemaBinding;
    /** Event streams bind each event's data instead. */
    output?: never;
    events?: { readonly [Type in keyof EventData]?: GeneratedSchemaBinding<EventData[Type]> };
}

/** Bindings of a message-channel operation: an input schema. Channel messages have no bindings. */
export interface GeneratedMessageChannelBinding {
    input?: GeneratedSchemaBinding;
    /** Message channels have no output. */
    output?: never;
}
export type GeneratedMaybePromise<Value> = Value | Promise<Value>;

export interface GeneratedRequestPolicy<Context = unknown> {
    readonly middleware?: readonly RequestHandler[];
    context(request: Request, response: Response): GeneratedMaybePromise<Context>;
}

export interface GeneratedRequestIntegration {
    readonly secured?: GeneratedRequestPolicy;
    readonly optional?: GeneratedRequestPolicy;
    readonly unsecured?: GeneratedRequestPolicy;
}

export type GeneratedHandlerContext<Integration, Policy extends keyof GeneratedRequestIntegration> =
    Policy extends keyof Integration
        ? Integration[Policy] extends GeneratedRequestPolicy<infer Context> ? Context : undefined
        : undefined;

export interface GeneratedMultipartOperation {
    readonly id: string;
    readonly requiredParts: readonly string[];
    /** The most parts a request may carry under each repeated name that declares a limit. */
    readonly maxParts: Readonly<Record<string, number>>;
    /**
     * `GeneratedBodyLimits.upload`, in bytes. The route refuses a request whose `Content-Length` is larger; one
     * without `Content-Length` is the adapter's to limit.
     */
    readonly maxBodySize: number;
}

export interface GeneratedMultipartAdapter<Part = unknown> {
    readonly middleware: readonly RequestHandler[];
    read(request: Request, response: Response): GeneratedMaybePromise<ReadonlyMap<string, readonly Part[]>>;
}

export type GeneratedMultipartAdapterFactory<Part = unknown> =
    (operation: GeneratedMultipartOperation) => GeneratedMultipartAdapter<Part>;

export interface GeneratedMultipartAdapters {
    futureProfilesUploadProfilePhoto?: GeneratedMultipartAdapterFactory;
    showcaseParametersEchoParts?: GeneratedMultipartAdapterFactory;
    showcaseTransportUploadMultipart?: GeneratedMultipartAdapterFactory;
}

export type GeneratedMultipartAdapterPart<Factory> =
    NonNullable<Factory> extends GeneratedMultipartAdapterFactory<infer Part> ? Part : never;

export type GeneratedMultipartBody<Part, RequiredPart extends string> = {
    readonly parts: ReadonlyMap<string, readonly Part[]>;
    readonly required: { readonly [Name in RequiredPart]: readonly [Part, ...Part[]] };
};

export type GeneratedPublicErrorBody = never;

export interface GeneratedMappedError {
    readonly status: number;
    readonly value?: GeneratedPublicErrorBody;
    readonly headers?: Readonly<Record<string, string>>;
}

export interface GeneratedRouteOptions<Integration extends GeneratedRequestIntegration = {}, Multipart extends GeneratedMultipartAdapters = {}> {
    operationMiddleware?: Partial<Record<keyof GeneratedHandlers, readonly RequestHandler[]>> | undefined;
    mapError?: ((error: unknown) => GeneratedMaybePromise<GeneratedMappedError | undefined>) | undefined;
    jsonBodyParser?: RequestHandler | undefined;
    rawBodyParser?: RequestHandler | undefined;
    /** The largest request bodies of the default parsers and of multipart uploads. */
    bodyLimits?: GeneratedBodyLimits | undefined;
    integration?: Integration | undefined;
    multipart?: Multipart | undefined;
    /** Milliseconds between `: keep-alive` comments on event streams. Defaults to 15 000. */
    eventStreamKeepAliveIntervalMs?: number | undefined;
    /** Limits and keep-alive of message channels. */
    messageChannels?: GeneratedMessageChannelOptions | undefined;
}

/**
 * The path and query of a request target, with the percent-encoding of the generated routes. Express matches literal
 * segments against the path as sent, so another spelling of `/users/me` would otherwise be served by `/users/:id`.
 *
 * Nothing is left that Express gives to `url.parse`, which spells a path in its own way: another origin, `#` or a space.
 */
function generatedRequestTarget(target: string): string {
    // Node gives each byte of the target as one character.
    const encode = (character: string) => `%${character.charCodeAt(0).toString(16).toUpperCase().padStart(2, "0")}`;
    return target
        .replace(/^[a-z][a-z0-9+.-]*:\/\/[^/?#]*\/?/i, "/")
        .replace(/^[^?]*/, (path) => path
            .replace(/%[0-9a-f]{2}/gi, (encoded) => {
                const character = String.fromCharCode(Number.parseInt(encoded.slice(1), 16));
                return /[A-Za-z0-9._~!$&'()*+,;=:@-]/.test(character) ? character : encoded.toUpperCase();
            })
            .replace(/[^A-Za-z0-9._~!$&'()*+,;=:@/%-]/g, encode))
        .replace(/[^!-~]|#/g, encode);
}

export interface GeneratedSchemaBindings {
    futureProfilesGetProfile?: GeneratedOperationBinding<unknown, unknown, Models.Profile>;
    futureProfilesPatchProfile?: GeneratedOperationBinding<unknown, unknown, Models.ProfilePatch>;
    futureProfilesUploadProfilePhoto?: GeneratedOperationBinding<unknown, unknown, Models.PhotoReceipt>;
    futureProfilesProcessLedger?: GeneratedOperationBinding<unknown, unknown, Models.LedgerBatch>;
    futureProfilesRawReceipts?: GeneratedOperationBinding<unknown, unknown, unknown>;
    futureBodiesDrawing?: GeneratedOperationBinding<unknown, unknown, Models.Drawing>;
    futureBodiesMatrix?: GeneratedOperationBinding<unknown, unknown, Models.PrimitiveMatrix>;
    futureBodiesNotification?: GeneratedOperationBinding<unknown, unknown, Models.NotificationEnvelope>;
    futureBodiesNames?: GeneratedOperationBinding<unknown, unknown, Models.PagedResults<Models.LocalizedNamedObject>>;
    futureBodiesOddNames?: GeneratedOperationBinding<unknown, unknown, Models.Null>;
    showcaseEventStreamsWatchNotifications?: GeneratedEventStreamBinding<{ notification: Models.NotificationEnvelope }>;
    showcaseEventStreamsGenerateReport?: GeneratedEventStreamBinding<{ progress: Models.ReportProgress; rowReady: Models.ReportRow; completed: Models.ReportSummary; failed: Models.ReportFailure }>;
    showcaseWebSocketsChat?: GeneratedMessageChannelBinding;
    showcaseParametersEchoDates?: GeneratedOperationBinding<unknown, unknown, Models.DateEcho>;
    showcaseParametersEchoValues?: GeneratedOperationBinding<unknown, unknown, Models.ValueEcho>;
    showcaseParametersEchoTimes?: GeneratedOperationBinding<unknown, unknown, Models.TimeEcho>;
    showcaseParametersEchoNames?: GeneratedEventStreamBinding<{ names: string[] }>;
    showcaseParametersEchoParts?: GeneratedOperationBinding<unknown, unknown, string[]>;
    showcaseRoutesGetUser?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcaseRoutesDeleteUser?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcaseRoutesListPosts?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcaseRoutesGetPost?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcaseRoutesGetMe?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcaseRoutesGetMyTeamSection?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcaseRoutesGetTeamEntry?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePathsPlain?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePathsEncoded?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePathsPunctuation?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePathsPunctuationEncoded?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePathsReserved?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePathsQuoted?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePathsPercent?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePathsWildcards?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePathsBatch?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePathsUpper?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePathsLower?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePathsHyphen?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePathsSymbols?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePartialPathsItem?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePartialPathsItemCancel?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePartialPathsFile?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePartialPathsPrice?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcasePartialPathsRange?: GeneratedOperationBinding<unknown, unknown, Models.RouteEcho>;
    showcaseTransportUploadMultipart?: GeneratedOperationBinding<unknown, unknown, Models.UploadReceipt>;
    showcaseTransportUploadFile?: GeneratedOperationBinding<unknown, unknown, Models.UploadReceipt>;
    showcaseTransportUploadBinary?: GeneratedOperationBinding<unknown, unknown, unknown>;
    showcaseTransportUploadImage?: GeneratedOperationBinding<unknown, unknown, Models.UploadReceipt>;
    showcaseTransportDeleteWithBody?: GeneratedOperationBinding<unknown, unknown, Models.UploadReceipt>;
    showcaseNotesEchoNotes?: GeneratedOperationBinding<unknown, unknown, Models.NotePair>;
    showcaseAgreementsCreateAgreement?: GeneratedOperationBinding<unknown, unknown, Models.Agreement>;
    showcaseAgreementsReplaceAgreements?: GeneratedOperationBinding<unknown, unknown, Models.Agreement[]>;
    adminUserCreate?: GeneratedOperationBinding<unknown, unknown, Models.IdUser>;
    adminUserUpdate?: GeneratedOperationBinding<unknown, unknown, Models.IdUser>;
    adminUserPatch?: GeneratedOperationBinding<unknown, unknown, Models.IdUser>;
    adminUserDelete?: GeneratedOperationBinding<unknown, unknown, unknown>;
    adminUserList?: GeneratedOperationBinding<unknown, unknown, Models.PagedResults<Models.IdentifiedUser>>;
    adminUserGet?: GeneratedOperationBinding<unknown, unknown, Models.IdentifiedUser>;
    adminConsentCreate?: GeneratedOperationBinding<unknown, unknown, Models.IdConsent>;
    adminConsentPatch?: GeneratedOperationBinding<unknown, unknown, Models.IdConsent>;
    adminConsentGet?: GeneratedOperationBinding<unknown, unknown, Models.IdentifiedConsent>;
    v1CatalogProductsListCategories?: GeneratedOperationBinding<unknown, unknown, Models.ProductCategory[]>;
    v1CatalogProductsGet?: GeneratedOperationBinding<unknown, unknown, Models.V1CatalogProduct>;
    v2CatalogProductsListCategories?: GeneratedOperationBinding<unknown, unknown, Models.ProductCategory[]>;
    v2CatalogProductsGet?: GeneratedOperationBinding<unknown, unknown, Models.V2CatalogProduct>;
}

export type GeneratedHandlerInput<Binding, Default> = Binding extends { input?: infer Schema }
    ? NonNullable<Schema> extends z.ZodTypeAny ? z.output<NonNullable<Schema>> : Default
    : Default;

export type GeneratedHandlerValue<Binding, Default> = Binding extends { output?: infer Schema }
    ? NonNullable<Schema> extends z.ZodTypeAny ? z.input<NonNullable<Schema>> | Promise<z.input<NonNullable<Schema>>> : Default | Promise<Default>
    : Default | Promise<Default>;

export type GeneratedHandlerOutput<Binding, Default> = GeneratedHandlerValue<Binding, Default>
    | GeneratedResponse<Awaited<GeneratedHandlerValue<Binding, Default>>>
    | Promise<GeneratedResponse<Awaited<GeneratedHandlerValue<Binding, Default>>> | Awaited<GeneratedHandlerValue<Binding, Default>>>;

export type GeneratedEventDataValue<Binding, Type extends string, Default> = Binding extends { events?: infer Events }
    ? Type extends keyof NonNullable<Events>
        ? NonNullable<NonNullable<Events>[Type]> extends z.ZodTypeAny ? z.input<NonNullable<NonNullable<Events>[Type]>> : Default
        : Default
    : Default;

export type GeneratedWireOutput<Binding, Default> = Binding extends { output?: infer Schema }
    ? NonNullable<Schema> extends z.ZodTypeAny ? z.output<NonNullable<Schema>> : Default
    : Default;

export interface FutureProfilesGetProfileInput {
    profileId: string;
    fields?: string[] | undefined;
    apiKey: string;
}

export type FutureProfilesGetProfileHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["futureProfilesGetProfile"], FutureProfilesGetProfileInput>, context: GeneratedHandlerContext<Integration, "secured">) => GeneratedHandlerOutput<Bindings["futureProfilesGetProfile"], Models.Profile>;
export interface FutureProfilesPatchProfileInput {
    profileId: string;
    idempotencyKey: string;
    apiKey: string;
    body: Models.ProfilePatch;
}

export type FutureProfilesPatchProfileHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["futureProfilesPatchProfile"], FutureProfilesPatchProfileInput>, context: GeneratedHandlerContext<Integration, "secured">) => GeneratedHandlerOutput<Bindings["futureProfilesPatchProfile"], Models.ProfilePatch>;
export interface FutureProfilesUploadProfilePhotoInput<Multipart extends GeneratedMultipartAdapters = {}> {
    profileId: string;
    apiKey: string;
    body: GeneratedMultipartBody<GeneratedMultipartAdapterPart<Multipart["futureProfilesUploadProfilePhoto"]>, "file" | "metadata">;
}

export type FutureProfilesUploadProfilePhotoHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}, Multipart extends GeneratedMultipartAdapters = {}> = (input: GeneratedHandlerInput<Bindings["futureProfilesUploadProfilePhoto"], FutureProfilesUploadProfilePhotoInput<Multipart>>, context: GeneratedHandlerContext<Integration, "secured">) => GeneratedHandlerOutput<Bindings["futureProfilesUploadProfilePhoto"], Models.PhotoReceipt>;
export interface FutureProfilesProcessLedgerInput {
    profileId: string;
    apiKey: string;
    body: Models.LedgerBatch;
}

export type FutureProfilesProcessLedgerHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["futureProfilesProcessLedger"], FutureProfilesProcessLedgerInput>, context: GeneratedHandlerContext<Integration, "secured">) => GeneratedHandlerOutput<Bindings["futureProfilesProcessLedger"], Models.LedgerBatch>;


export type FutureProfilesRawReceiptsHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["futureProfilesRawReceipts"], Uint8Array>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["futureProfilesRawReceipts"], Uint8Array>;


export type FutureBodiesDrawingHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["futureBodiesDrawing"], Models.Drawing>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["futureBodiesDrawing"], Models.Drawing>;


export type FutureBodiesMatrixHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["futureBodiesMatrix"], Models.PrimitiveMatrix>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["futureBodiesMatrix"], Models.PrimitiveMatrix>;


export type FutureBodiesNotificationHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["futureBodiesNotification"], Models.NotificationEnvelope>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["futureBodiesNotification"], Models.NotificationEnvelope>;


export type FutureBodiesNamesHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["futureBodiesNames"], Models.PagedResults<Models.LocalizedNamedObject>>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["futureBodiesNames"], Models.PagedResults<Models.LocalizedNamedObject>>;


export type FutureBodiesOddNamesHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["futureBodiesOddNames"], Models.Null>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["futureBodiesOddNames"], Models.Null>;
export interface ShowcaseEventStreamsWatchNotificationsInput {
    channel?: string | undefined;
    lastEventId?: string | undefined;
}
export type ShowcaseEventStreamsWatchNotificationsEvent<Binding = {}> =
    | { type: "notification"; data: GeneratedEventDataValue<Binding, "notification", Models.NotificationEnvelope> }
    | { type: "heartbeat" };

export const ShowcaseEventStreamsWatchNotificationsEventWireSchema = lazySchema(() => z.discriminatedUnion("type", [
    z.object({
        type: z.literal("notification"),
        data: Models.NotificationEnvelopeWireSchema(),
    }),
    z.object({
        type: z.literal("heartbeat"),
    })
]));

export function encodeShowcaseEventStreamsWatchNotificationsEvent(value: ShowcaseEventStreamsWatchNotificationsEvent): z.output<ReturnType<typeof ShowcaseEventStreamsWatchNotificationsEventWireSchema>> {
    switch (value.type) {
        case "notification":
            return ShowcaseEventStreamsWatchNotificationsEventWireSchema().parse({ type: value.type, data: Models.encodeNotificationEnvelope(value.data) });
        case "heartbeat":
            return ShowcaseEventStreamsWatchNotificationsEventWireSchema().parse({ type: value.type });
        default:
            return ShowcaseEventStreamsWatchNotificationsEventWireSchema().parse(value);
    }
}

function encodeEvent_showcaseEventStreamsWatchNotifications(event: ShowcaseEventStreamsWatchNotificationsEvent): GeneratedEventFrame {
    const wire = encodeShowcaseEventStreamsWatchNotificationsEvent(event);
    switch (wire.type) {
        case "notification": return { event: "notification", data: stringifyJsonResponse(wire.data) };
        case "heartbeat": return { event: "heartbeat" };
    }
}
function encodeStreamMessage_showcaseEventStreamsWatchNotifications<Event>(message: StreamMessage<Event>, bind: (event: Event) => ShowcaseEventStreamsWatchNotificationsEvent): GeneratedEventFrame {
    if (typeof message !== "object" || message === null) {
        throw new Error("Invalid stream message");
    }
    return { ...encodeEvent_showcaseEventStreamsWatchNotifications(bind(message.event)), id: message.id };
}
export type ShowcaseEventStreamsWatchNotificationsHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseEventStreamsWatchNotifications"], ShowcaseEventStreamsWatchNotificationsInput>, context: GeneratedHandlerContext<Integration, "unsecured">, signal: AbortSignal) => GeneratedHandlerOutput<{}, AsyncIterable<StreamMessage<ShowcaseEventStreamsWatchNotificationsEvent<Bindings["showcaseEventStreamsWatchNotifications"]>>>>;
export interface ShowcaseEventStreamsGenerateReportInput {
    apiKey: string;
    body: Models.ReportRequest;
}
export type ShowcaseEventStreamsGenerateReportEvent<Binding = {}> =
    | { type: "progress"; data: GeneratedEventDataValue<Binding, "progress", Models.ReportProgress> }
    | { type: "rowReady"; data: GeneratedEventDataValue<Binding, "rowReady", Models.ReportRow> }
    | { type: "completed"; data: GeneratedEventDataValue<Binding, "completed", Models.ReportSummary> }
    | { type: "failed"; data: GeneratedEventDataValue<Binding, "failed", Models.ReportFailure> };

export const ShowcaseEventStreamsGenerateReportEventWireSchema = lazySchema(() => z.discriminatedUnion("type", [
    z.object({
        type: z.literal("progress"),
        data: Models.ReportProgressWireSchema(),
    }),
    z.object({
        type: z.literal("rowReady"),
        data: Models.ReportRowWireSchema(),
    }),
    z.object({
        type: z.literal("completed"),
        data: Models.ReportSummaryWireSchema(),
    }),
    z.object({
        type: z.literal("failed"),
        data: Models.ReportFailureWireSchema(),
    })
]));

export function encodeShowcaseEventStreamsGenerateReportEvent(value: ShowcaseEventStreamsGenerateReportEvent): z.output<ReturnType<typeof ShowcaseEventStreamsGenerateReportEventWireSchema>> {
    switch (value.type) {
        case "progress":
            return ShowcaseEventStreamsGenerateReportEventWireSchema().parse({ type: value.type, data: Models.encodeUnvalidated_ReportProgress(value.data) });
        case "rowReady":
            return ShowcaseEventStreamsGenerateReportEventWireSchema().parse({ type: value.type, data: Models.encodeUnvalidated_ReportRow(value.data) });
        case "completed":
            return ShowcaseEventStreamsGenerateReportEventWireSchema().parse({ type: value.type, data: Models.encodeUnvalidated_ReportSummary(value.data) });
        case "failed":
            return ShowcaseEventStreamsGenerateReportEventWireSchema().parse({ type: value.type, data: Models.encodeUnvalidated_ReportFailure(value.data) });
        default:
            return ShowcaseEventStreamsGenerateReportEventWireSchema().parse(value);
    }
}

function encodeEvent_showcaseEventStreamsGenerateReport(event: ShowcaseEventStreamsGenerateReportEvent): GeneratedEventFrame {
    const wire = encodeShowcaseEventStreamsGenerateReportEvent(event);
    switch (wire.type) {
        case "progress": return { event: "progress", data: stringifyJsonResponse(wire.data) };
        case "rowReady": return { event: "row_ready", data: stringifyJsonResponse(wire.data) };
        case "completed": return { event: "completed", data: stringifyJsonResponse(wire.data) };
        case "failed": return { event: "failed", data: stringifyJsonResponse(wire.data) };
    }
}
export type ShowcaseEventStreamsGenerateReportHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseEventStreamsGenerateReport"], ShowcaseEventStreamsGenerateReportInput>, context: GeneratedHandlerContext<Integration, "secured">, signal: AbortSignal) => GeneratedHandlerOutput<{}, AsyncIterable<ShowcaseEventStreamsGenerateReportEvent<Bindings["showcaseEventStreamsGenerateReport"]>>>;
export interface ShowcaseWebSocketsChatInput {
    roomId: string;
    nickname?: string | undefined;
    clientVersion?: string | undefined;
    apiKey: string;
}
export type ShowcaseWebSocketsChatClientMessage =
    | { type: "say"; data: Models.ChatDraft }
    | { type: "typing" };

export type ShowcaseWebSocketsChatServerMessage =
    | { type: "accepted"; data: Models.ChatReceipt }
    | { type: "rejected"; data: Models.ChatRejection }
    | { type: "message"; data: Models.ChatMessage }
    | { type: "memberTyping"; data: Models.ChatMember }
    | { type: "roomClosing" };

/** Decodes a client message by its wire name. Returns `undefined` for an undeclared type and throws on undecodable data. */
export function decodeShowcaseWebSocketsChatClientMessage(message: GeneratedChannelMessageEnvelope): ShowcaseWebSocketsChatClientMessage | undefined {
    switch (message.type) {
        case "say":
            return { type: "say", data: Models.decodeChatDraft(message.data) };
        case "typing":
            return { type: "typing" };
        default:
            return undefined;
    }
}

export const ShowcaseWebSocketsChatServerMessageWireSchema = lazySchema(() => z.discriminatedUnion("type", [
    z.object({
        type: z.literal("accepted"),
        data: Models.ChatReceiptWireSchema(),
    }),
    z.object({
        type: z.literal("rejected"),
        data: Models.ChatRejectionWireSchema(),
    }),
    z.object({
        type: z.literal("message"),
        data: Models.ChatMessageWireSchema(),
    }),
    z.object({
        type: z.literal("member_typing"),
        data: Models.ChatMemberWireSchema(),
    }),
    z.object({
        type: z.literal("room_closing"),
    })
]));

export function encodeShowcaseWebSocketsChatServerMessage(value: ShowcaseWebSocketsChatServerMessage): z.output<ReturnType<typeof ShowcaseWebSocketsChatServerMessageWireSchema>> {
    switch (value.type) {
        case "accepted":
            return ShowcaseWebSocketsChatServerMessageWireSchema().parse({ type: "accepted", data: Models.encodeUnvalidated_ChatReceipt(value.data) });
        case "rejected":
            return ShowcaseWebSocketsChatServerMessageWireSchema().parse({ type: "rejected", data: Models.encodeUnvalidated_ChatRejection(value.data) });
        case "message":
            return ShowcaseWebSocketsChatServerMessageWireSchema().parse({ type: "message", data: Models.encodeUnvalidated_ChatMessage(value.data) });
        case "memberTyping":
            return ShowcaseWebSocketsChatServerMessageWireSchema().parse({ type: "member_typing", data: Models.encodeUnvalidated_ChatMember(value.data) });
        case "roomClosing":
            return ShowcaseWebSocketsChatServerMessageWireSchema().parse({ type: "room_closing" });
        default:
            throw new Error("Undeclared server message type");
    }
}
export type ShowcaseWebSocketsChatHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseWebSocketsChat"], ShowcaseWebSocketsChatInput>, context: GeneratedHandlerContext<Integration, "secured">, incoming: AsyncIterable<ShowcaseWebSocketsChatClientMessage>, signal: AbortSignal) => GeneratedMaybePromise<AsyncIterable<ShowcaseWebSocketsChatServerMessage>>;
export interface ShowcaseParametersEchoDatesInput {
    pathDay: string;
    pathInstant: Date;
    queryDay: string;
    queryInstant?: Date | undefined;
    headerDay?: string | undefined;
    headerInstant: Date;
    cookieDay: string;
    cookieInstant?: Date | undefined;
}

export type ShowcaseParametersEchoDatesHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseParametersEchoDates"], ShowcaseParametersEchoDatesInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcaseParametersEchoDates"], Models.DateEcho>;
export interface ShowcaseParametersEchoValuesInput {
    pathNumbers: bigint[];
    count: number;
    signed?: number | undefined;
    unsigned?: number | undefined;
    wide?: bigint | undefined;
    whole?: bigint | undefined;
    flag?: boolean | undefined;
    visibility?: Models.SampleVisibility | undefined;
    text?: string | undefined;
    filterName?: string | undefined;
    numbers?: bigint[] | undefined;
    unsignedNumbers?: number[] | undefined;
    texts?: string[] | undefined;
    defaulted?: string[] | undefined;
    headerNumber?: number | undefined;
    headerText?: string | undefined;
    headerNumbers?: bigint[] | undefined;
    headerTexts?: string[] | undefined;
    cookieNumber?: number | undefined;
    cookieNumbers?: bigint[] | undefined;
}

export type ShowcaseParametersEchoValuesHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseParametersEchoValues"], ShowcaseParametersEchoValuesInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcaseParametersEchoValues"], Models.ValueEcho>;
export interface ShowcaseParametersEchoTimesInput {
    pathTime: string;
    queryTime: string;
    headerTime: string;
    cookieTime?: string | undefined;
    body: Models.TimeEcho;
}

export type ShowcaseParametersEchoTimesHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseParametersEchoTimes"], ShowcaseParametersEchoTimesInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcaseParametersEchoTimes"], Models.TimeEcho>;
export interface ShowcaseParametersEchoNamesInput {
    service: string;
    values: string[];
    security: string;
    request?: string | undefined;
    eventStreams: string;
    client?: string | undefined;
    cookies: string;
    headers?: string | undefined;
    apiKey: string;
}
export type ShowcaseParametersEchoNamesEvent<Binding = {}> =
    | { type: "names"; data: GeneratedEventDataValue<Binding, "names", string[]> };

export const ShowcaseParametersEchoNamesEventWireSchema = lazySchema(() => z.discriminatedUnion("type", [
    z.object({
        type: z.literal("names"),
        data: z.array(z.string()),
    })
]));

export function encodeShowcaseParametersEchoNamesEvent(value: ShowcaseParametersEchoNamesEvent): z.output<ReturnType<typeof ShowcaseParametersEchoNamesEventWireSchema>> {
    switch (value.type) {
        case "names":
            return ShowcaseParametersEchoNamesEventWireSchema().parse({ type: value.type, data: value.data.map((item) => item) });
        default:
            return ShowcaseParametersEchoNamesEventWireSchema().parse(value);
    }
}

function encodeEvent_showcaseParametersEchoNames(event: ShowcaseParametersEchoNamesEvent): GeneratedEventFrame {
    const wire = encodeShowcaseParametersEchoNamesEvent(event);
    switch (wire.type) {
        case "names": return { event: "names", data: stringifyJsonResponse(wire.data) };
    }
}
export type ShowcaseParametersEchoNamesHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseParametersEchoNames"], ShowcaseParametersEchoNamesInput>, context: GeneratedHandlerContext<Integration, "secured">, signal: AbortSignal) => GeneratedHandlerOutput<{}, AsyncIterable<ShowcaseParametersEchoNamesEvent<Bindings["showcaseParametersEchoNames"]>>>;
export interface ShowcaseParametersEchoPartsInput<Multipart extends GeneratedMultipartAdapters = {}> {
    apiKey: string;
    body: GeneratedMultipartBody<GeneratedMultipartAdapterPart<Multipart["showcaseParametersEchoParts"]>, "service" | "security" | "eventStreams">;
}

export type ShowcaseParametersEchoPartsHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}, Multipart extends GeneratedMultipartAdapters = {}> = (input: GeneratedHandlerInput<Bindings["showcaseParametersEchoParts"], ShowcaseParametersEchoPartsInput<Multipart>>, context: GeneratedHandlerContext<Integration, "secured">) => GeneratedHandlerOutput<Bindings["showcaseParametersEchoParts"], string[]>;
export interface ShowcaseRoutesGetUserInput {
    id: string;
}

export type ShowcaseRoutesGetUserHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseRoutesGetUser"], ShowcaseRoutesGetUserInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcaseRoutesGetUser"], Models.RouteEcho>;
export interface ShowcaseRoutesDeleteUserInput {
    userId: string;
}

export type ShowcaseRoutesDeleteUserHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseRoutesDeleteUser"], ShowcaseRoutesDeleteUserInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcaseRoutesDeleteUser"], Models.RouteEcho>;
export interface ShowcaseRoutesListPostsInput {
    userId: string;
}

export type ShowcaseRoutesListPostsHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseRoutesListPosts"], ShowcaseRoutesListPostsInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcaseRoutesListPosts"], Models.RouteEcho>;
export interface ShowcaseRoutesGetPostInput {
    owner: string;
    id: string;
}

export type ShowcaseRoutesGetPostHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseRoutesGetPost"], ShowcaseRoutesGetPostInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcaseRoutesGetPost"], Models.RouteEcho>;


export type ShowcaseRoutesGetMeHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseRoutesGetMe"], void>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcaseRoutesGetMe"], Models.RouteEcho>;
export interface ShowcaseRoutesGetMyTeamSectionInput {
    section: string;
}

export type ShowcaseRoutesGetMyTeamSectionHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseRoutesGetMyTeamSection"], ShowcaseRoutesGetMyTeamSectionInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcaseRoutesGetMyTeamSection"], Models.RouteEcho>;
export interface ShowcaseRoutesGetTeamEntryInput {
    team: string;
    kind: string;
    entry: string;
}

export type ShowcaseRoutesGetTeamEntryHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseRoutesGetTeamEntry"], ShowcaseRoutesGetTeamEntryInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcaseRoutesGetTeamEntry"], Models.RouteEcho>;


export type ShowcasePathsPlainHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePathsPlain"], void>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePathsPlain"], Models.RouteEcho>;


export type ShowcasePathsEncodedHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePathsEncoded"], void>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePathsEncoded"], Models.RouteEcho>;


export type ShowcasePathsPunctuationHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePathsPunctuation"], void>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePathsPunctuation"], Models.RouteEcho>;


export type ShowcasePathsPunctuationEncodedHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePathsPunctuationEncoded"], void>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePathsPunctuationEncoded"], Models.RouteEcho>;


export type ShowcasePathsReservedHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePathsReserved"], void>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePathsReserved"], Models.RouteEcho>;


export type ShowcasePathsQuotedHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePathsQuoted"], void>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePathsQuoted"], Models.RouteEcho>;


export type ShowcasePathsPercentHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePathsPercent"], void>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePathsPercent"], Models.RouteEcho>;


export type ShowcasePathsWildcardsHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePathsWildcards"], void>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePathsWildcards"], Models.RouteEcho>;


export type ShowcasePathsBatchHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePathsBatch"], void>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePathsBatch"], Models.RouteEcho>;


export type ShowcasePathsUpperHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePathsUpper"], void>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePathsUpper"], Models.RouteEcho>;


export type ShowcasePathsLowerHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePathsLower"], void>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePathsLower"], Models.RouteEcho>;
export interface ShowcasePathsHyphenInput {
    userId: string;
}

export type ShowcasePathsHyphenHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePathsHyphen"], ShowcasePathsHyphenInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePathsHyphen"], Models.RouteEcho>;
export interface ShowcasePathsSymbolsInput {
    groupId: string;
}

export type ShowcasePathsSymbolsHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePathsSymbols"], ShowcasePathsSymbolsInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePathsSymbols"], Models.RouteEcho>;
export interface ShowcasePartialPathsItemInput {
    id: string;
}

export type ShowcasePartialPathsItemHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePartialPathsItem"], ShowcasePartialPathsItemInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePartialPathsItem"], Models.RouteEcho>;
export interface ShowcasePartialPathsItemCancelInput {
    id: string;
}

export type ShowcasePartialPathsItemCancelHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePartialPathsItemCancel"], ShowcasePartialPathsItemCancelInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePartialPathsItemCancel"], Models.RouteEcho>;
export interface ShowcasePartialPathsFileInput {
    name: string;
}

export type ShowcasePartialPathsFileHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePartialPathsFile"], ShowcasePartialPathsFileInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePartialPathsFile"], Models.RouteEcho>;
export interface ShowcasePartialPathsPriceInput {
    amount: string;
}

export type ShowcasePartialPathsPriceHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePartialPathsPrice"], ShowcasePartialPathsPriceInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePartialPathsPrice"], Models.RouteEcho>;
export interface ShowcasePartialPathsRangeInput {
    low: string;
    high: string;
}

export type ShowcasePartialPathsRangeHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcasePartialPathsRange"], ShowcasePartialPathsRangeInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcasePartialPathsRange"], Models.RouteEcho>;
export interface ShowcaseTransportUploadMultipartInput<Multipart extends GeneratedMultipartAdapters = {}> {
    compress?: boolean | undefined;
    apiKey: string;
    body: GeneratedMultipartBody<GeneratedMultipartAdapterPart<Multipart["showcaseTransportUploadMultipart"]>, "file" | "metadata">;
}

export type ShowcaseTransportUploadMultipartHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}, Multipart extends GeneratedMultipartAdapters = {}> = (input: GeneratedHandlerInput<Bindings["showcaseTransportUploadMultipart"], ShowcaseTransportUploadMultipartInput<Multipart>>, context: GeneratedHandlerContext<Integration, "secured">) => GeneratedHandlerOutput<Bindings["showcaseTransportUploadMultipart"], Models.UploadReceipt>;
export interface ShowcaseTransportUploadFileInput {
    apiKey: string;
    body: Uint8Array;
}

export type ShowcaseTransportUploadFileHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseTransportUploadFile"], ShowcaseTransportUploadFileInput>, context: GeneratedHandlerContext<Integration, "secured">) => GeneratedHandlerOutput<Bindings["showcaseTransportUploadFile"], Models.UploadReceipt>;
export interface ShowcaseTransportUploadBinaryInput {
    contentMd5?: string | undefined;
    apiKey: string;
    body: Uint8Array;
}

export type ShowcaseTransportUploadBinaryHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseTransportUploadBinary"], ShowcaseTransportUploadBinaryInput>, context: GeneratedHandlerContext<Integration, "secured">) => GeneratedHandlerOutput<Bindings["showcaseTransportUploadBinary"], Uint8Array>;
export interface ShowcaseTransportUploadImageInput {
    apiKey: string;
    body: Uint8Array;
}

export type ShowcaseTransportUploadImageHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseTransportUploadImage"], ShowcaseTransportUploadImageInput>, context: GeneratedHandlerContext<Integration, "secured">) => GeneratedHandlerOutput<Bindings["showcaseTransportUploadImage"], Models.UploadReceipt>;
export interface ShowcaseTransportDeleteWithBodyInput {
    apiKey: string;
    body: Models.DeleteReceiptRequest;
}

export type ShowcaseTransportDeleteWithBodyHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseTransportDeleteWithBody"], ShowcaseTransportDeleteWithBodyInput>, context: GeneratedHandlerContext<Integration, "secured">) => GeneratedHandlerOutput<Bindings["showcaseTransportDeleteWithBody"], Models.UploadReceipt>;


export type ShowcaseNotesEchoNotesHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseNotesEchoNotes"], Models.NotePair>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcaseNotesEchoNotes"], Models.NotePair>;


export type ShowcaseAgreementsCreateAgreementHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseAgreementsCreateAgreement"], Models.Agreement>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcaseAgreementsCreateAgreement"], Models.Agreement>;


export type ShowcaseAgreementsReplaceAgreementsHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["showcaseAgreementsReplaceAgreements"], Models.Agreement[]>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["showcaseAgreementsReplaceAgreements"], Models.Agreement[]>;


export type AdminUserCreateHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["adminUserCreate"], Models.User>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["adminUserCreate"], Models.IdUser>;
export interface AdminUserUpdateInput {
    userId: bigint;
    body: Models.User;
}

export type AdminUserUpdateHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["adminUserUpdate"], AdminUserUpdateInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["adminUserUpdate"], Models.IdUser>;
export interface AdminUserPatchInput {
    userId: bigint;
    body: Models.PatchedUser;
}

export type AdminUserPatchHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["adminUserPatch"], AdminUserPatchInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["adminUserPatch"], Models.IdUser>;
export interface AdminUserDeleteInput {
    userId: bigint;
}

export type AdminUserDeleteHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["adminUserDelete"], AdminUserDeleteInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["adminUserDelete"], void>;
export interface AdminUserListInput {
    text?: string | undefined;
}

export type AdminUserListHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["adminUserList"], AdminUserListInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["adminUserList"], Models.PagedResults<Models.IdentifiedUser>>;
export interface AdminUserGetInput {
    userId: bigint;
}

export type AdminUserGetHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["adminUserGet"], AdminUserGetInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["adminUserGet"], Models.IdentifiedUser>;


export type AdminConsentCreateHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["adminConsentCreate"], Models.Consent>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["adminConsentCreate"], Models.IdConsent>;
export interface AdminConsentPatchInput {
    consentId: string;
    body: Models.PatchedConsent;
}

export type AdminConsentPatchHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["adminConsentPatch"], AdminConsentPatchInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["adminConsentPatch"], Models.IdConsent>;
export interface AdminConsentGetInput {
    consentId: string;
}

export type AdminConsentGetHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["adminConsentGet"], AdminConsentGetInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["adminConsentGet"], Models.IdentifiedConsent>;


export type V1CatalogProductsListCategoriesHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["v1CatalogProductsListCategories"], void>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["v1CatalogProductsListCategories"], Models.ProductCategory[]>;
export interface V1CatalogProductsGetInput {
    productId: string;
}

export type V1CatalogProductsGetHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["v1CatalogProductsGet"], V1CatalogProductsGetInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["v1CatalogProductsGet"], Models.V1CatalogProduct>;


export type V2CatalogProductsListCategoriesHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["v2CatalogProductsListCategories"], void>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["v2CatalogProductsListCategories"], Models.ProductCategory[]>;
export interface V2CatalogProductsGetInput {
    productId: string;
}

export type V2CatalogProductsGetHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["v2CatalogProductsGet"], V2CatalogProductsGetInput>, context: GeneratedHandlerContext<Integration, "unsecured">) => GeneratedHandlerOutput<Bindings["v2CatalogProductsGet"], Models.V2CatalogProduct>;

export interface GeneratedHandlers<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}, Multipart extends GeneratedMultipartAdapters = {}> {
    futureProfilesGetProfile?: FutureProfilesGetProfileHandler<Bindings, Integration>;
    futureProfilesPatchProfile?: FutureProfilesPatchProfileHandler<Bindings, Integration>;
    futureProfilesUploadProfilePhoto?: FutureProfilesUploadProfilePhotoHandler<Bindings, Integration, Multipart>;
    futureProfilesProcessLedger?: FutureProfilesProcessLedgerHandler<Bindings, Integration>;
    futureProfilesRawReceipts?: FutureProfilesRawReceiptsHandler<Bindings, Integration>;
    futureBodiesDrawing?: FutureBodiesDrawingHandler<Bindings, Integration>;
    futureBodiesMatrix?: FutureBodiesMatrixHandler<Bindings, Integration>;
    futureBodiesNotification?: FutureBodiesNotificationHandler<Bindings, Integration>;
    futureBodiesNames?: FutureBodiesNamesHandler<Bindings, Integration>;
    futureBodiesOddNames?: FutureBodiesOddNamesHandler<Bindings, Integration>;
    showcaseEventStreamsWatchNotifications?: ShowcaseEventStreamsWatchNotificationsHandler<Bindings, Integration>;
    showcaseEventStreamsGenerateReport?: ShowcaseEventStreamsGenerateReportHandler<Bindings, Integration>;
    showcaseWebSocketsChat?: ShowcaseWebSocketsChatHandler<Bindings, Integration>;
    showcaseParametersEchoDates?: ShowcaseParametersEchoDatesHandler<Bindings, Integration>;
    showcaseParametersEchoValues?: ShowcaseParametersEchoValuesHandler<Bindings, Integration>;
    showcaseParametersEchoTimes?: ShowcaseParametersEchoTimesHandler<Bindings, Integration>;
    showcaseParametersEchoNames?: ShowcaseParametersEchoNamesHandler<Bindings, Integration>;
    showcaseParametersEchoParts?: ShowcaseParametersEchoPartsHandler<Bindings, Integration, Multipart>;
    showcaseRoutesGetUser?: ShowcaseRoutesGetUserHandler<Bindings, Integration>;
    showcaseRoutesDeleteUser?: ShowcaseRoutesDeleteUserHandler<Bindings, Integration>;
    showcaseRoutesListPosts?: ShowcaseRoutesListPostsHandler<Bindings, Integration>;
    showcaseRoutesGetPost?: ShowcaseRoutesGetPostHandler<Bindings, Integration>;
    showcaseRoutesGetMe?: ShowcaseRoutesGetMeHandler<Bindings, Integration>;
    showcaseRoutesGetMyTeamSection?: ShowcaseRoutesGetMyTeamSectionHandler<Bindings, Integration>;
    showcaseRoutesGetTeamEntry?: ShowcaseRoutesGetTeamEntryHandler<Bindings, Integration>;
    showcasePathsPlain?: ShowcasePathsPlainHandler<Bindings, Integration>;
    showcasePathsEncoded?: ShowcasePathsEncodedHandler<Bindings, Integration>;
    showcasePathsPunctuation?: ShowcasePathsPunctuationHandler<Bindings, Integration>;
    showcasePathsPunctuationEncoded?: ShowcasePathsPunctuationEncodedHandler<Bindings, Integration>;
    showcasePathsReserved?: ShowcasePathsReservedHandler<Bindings, Integration>;
    showcasePathsQuoted?: ShowcasePathsQuotedHandler<Bindings, Integration>;
    showcasePathsPercent?: ShowcasePathsPercentHandler<Bindings, Integration>;
    showcasePathsWildcards?: ShowcasePathsWildcardsHandler<Bindings, Integration>;
    showcasePathsBatch?: ShowcasePathsBatchHandler<Bindings, Integration>;
    showcasePathsUpper?: ShowcasePathsUpperHandler<Bindings, Integration>;
    showcasePathsLower?: ShowcasePathsLowerHandler<Bindings, Integration>;
    showcasePathsHyphen?: ShowcasePathsHyphenHandler<Bindings, Integration>;
    showcasePathsSymbols?: ShowcasePathsSymbolsHandler<Bindings, Integration>;
    showcasePartialPathsItem?: ShowcasePartialPathsItemHandler<Bindings, Integration>;
    showcasePartialPathsItemCancel?: ShowcasePartialPathsItemCancelHandler<Bindings, Integration>;
    showcasePartialPathsFile?: ShowcasePartialPathsFileHandler<Bindings, Integration>;
    showcasePartialPathsPrice?: ShowcasePartialPathsPriceHandler<Bindings, Integration>;
    showcasePartialPathsRange?: ShowcasePartialPathsRangeHandler<Bindings, Integration>;
    showcaseTransportUploadMultipart?: ShowcaseTransportUploadMultipartHandler<Bindings, Integration, Multipart>;
    showcaseTransportUploadFile?: ShowcaseTransportUploadFileHandler<Bindings, Integration>;
    showcaseTransportUploadBinary?: ShowcaseTransportUploadBinaryHandler<Bindings, Integration>;
    showcaseTransportUploadImage?: ShowcaseTransportUploadImageHandler<Bindings, Integration>;
    showcaseTransportDeleteWithBody?: ShowcaseTransportDeleteWithBodyHandler<Bindings, Integration>;
    showcaseNotesEchoNotes?: ShowcaseNotesEchoNotesHandler<Bindings, Integration>;
    showcaseAgreementsCreateAgreement?: ShowcaseAgreementsCreateAgreementHandler<Bindings, Integration>;
    showcaseAgreementsReplaceAgreements?: ShowcaseAgreementsReplaceAgreementsHandler<Bindings, Integration>;
    adminUserCreate?: AdminUserCreateHandler<Bindings, Integration>;
    adminUserUpdate?: AdminUserUpdateHandler<Bindings, Integration>;
    adminUserPatch?: AdminUserPatchHandler<Bindings, Integration>;
    adminUserDelete?: AdminUserDeleteHandler<Bindings, Integration>;
    adminUserList?: AdminUserListHandler<Bindings, Integration>;
    adminUserGet?: AdminUserGetHandler<Bindings, Integration>;
    adminConsentCreate?: AdminConsentCreateHandler<Bindings, Integration>;
    adminConsentPatch?: AdminConsentPatchHandler<Bindings, Integration>;
    adminConsentGet?: AdminConsentGetHandler<Bindings, Integration>;
    v1CatalogProductsListCategories?: V1CatalogProductsListCategoriesHandler<Bindings, Integration>;
    v1CatalogProductsGet?: V1CatalogProductsGetHandler<Bindings, Integration>;
    v2CatalogProductsListCategories?: V2CatalogProductsListCategoriesHandler<Bindings, Integration>;
    v2CatalogProductsGet?: V2CatalogProductsGetHandler<Bindings, Integration>;
}

export function registerGeneratedRoutes<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}, Multipart extends GeneratedMultipartAdapters = {}>(app: Application, handlers: GeneratedHandlers<Bindings, Integration, Multipart>, bindings?: Bindings, options?: GeneratedRouteOptions<Integration, Multipart>): void {
    const bodyLimits = generatedBodyLimits(options?.bodyLimits);
    const eventStreamKeepAliveIntervalMs = generatedEventStreamKeepAliveInterval(options?.eventStreamKeepAliveIntervalMs);
    const messageChannels = createGeneratedMessageChannelServer(options?.messageChannels);
    const handler_futureProfilesGetProfile = handlers.futureProfilesGetProfile;
    if (handler_futureProfilesGetProfile) {
                    if (!options?.integration?.secured) { throw new Error("Missing secured request policy"); }
    }
    const handler_futureProfilesPatchProfile = handlers.futureProfilesPatchProfile;
    if (handler_futureProfilesPatchProfile) {
                    if (!options?.integration?.secured) { throw new Error("Missing secured request policy"); }
    }
    const handler_futureProfilesUploadProfilePhoto = handlers.futureProfilesUploadProfilePhoto;
    if (handler_futureProfilesUploadProfilePhoto) {
                    if (!options?.integration?.secured) { throw new Error("Missing secured request policy"); }
    }
    const multipartAdapter_futureProfilesUploadProfilePhotoFactory = options?.multipart?.futureProfilesUploadProfilePhoto;
    if (handler_futureProfilesUploadProfilePhoto && !multipartAdapter_futureProfilesUploadProfilePhotoFactory) { throw new Error("Missing multipart adapter for futureProfilesUploadProfilePhoto"); }
    const multipartAdapter_futureProfilesUploadProfilePhoto = handler_futureProfilesUploadProfilePhoto && multipartAdapter_futureProfilesUploadProfilePhotoFactory?.({
        id: "Future.Profiles.UploadProfilePhoto",
        requiredParts: ["file", "metadata"],
        maxParts: {},
        maxBodySize: bodyLimits.upload
    }) as GeneratedMultipartAdapter<GeneratedMultipartAdapterPart<Multipart["futureProfilesUploadProfilePhoto"]>> | undefined;
    const handler_futureProfilesProcessLedger = handlers.futureProfilesProcessLedger;
    if (handler_futureProfilesProcessLedger) {
                    if (!options?.integration?.secured) { throw new Error("Missing secured request policy"); }
    }
    const handler_futureProfilesRawReceipts = handlers.futureProfilesRawReceipts;
    const handler_futureBodiesDrawing = handlers.futureBodiesDrawing;
    const handler_futureBodiesMatrix = handlers.futureBodiesMatrix;
    if (handler_futureBodiesMatrix) {
                    if (!bindings?.futureBodiesMatrix?.input) { throw new Error("Missing schema binding for futureBodiesMatrix input"); }
                    if (!bindings?.futureBodiesMatrix?.output) { throw new Error("Missing schema binding for futureBodiesMatrix output"); }
    }
    const handler_futureBodiesNotification = handlers.futureBodiesNotification;
    const handler_futureBodiesNames = handlers.futureBodiesNames;
    if (handler_futureBodiesNames) {
                    if (!bindings?.futureBodiesNames?.input) { throw new Error("Missing schema binding for futureBodiesNames input"); }
                    if (!bindings?.futureBodiesNames?.output) { throw new Error("Missing schema binding for futureBodiesNames output"); }
    }
    const handler_futureBodiesOddNames = handlers.futureBodiesOddNames;
    const handler_showcaseEventStreamsWatchNotifications = handlers.showcaseEventStreamsWatchNotifications;
    if (handler_showcaseEventStreamsWatchNotifications) {
                    if (bindings?.showcaseEventStreamsWatchNotifications?.output) { throw new Error("Event stream operation showcaseEventStreamsWatchNotifications does not support an output schema binding"); }
    }
    const handler_showcaseEventStreamsGenerateReport = handlers.showcaseEventStreamsGenerateReport;
    if (handler_showcaseEventStreamsGenerateReport) {
                    if (bindings?.showcaseEventStreamsGenerateReport?.output) { throw new Error("Event stream operation showcaseEventStreamsGenerateReport does not support an output schema binding"); }
                    if (!options?.integration?.secured) { throw new Error("Missing secured request policy"); }
    }
    const handler_showcaseWebSocketsChat = handlers.showcaseWebSocketsChat;
    if (handler_showcaseWebSocketsChat) {
                    if (bindings?.showcaseWebSocketsChat?.output) { throw new Error("Message channel operation showcaseWebSocketsChat does not support an output schema binding"); }
                    if (!options?.integration?.secured) { throw new Error("Missing secured request policy"); }
    }
    const handler_showcaseParametersEchoDates = handlers.showcaseParametersEchoDates;
    const handler_showcaseParametersEchoValues = handlers.showcaseParametersEchoValues;
    const handler_showcaseParametersEchoTimes = handlers.showcaseParametersEchoTimes;
    const handler_showcaseParametersEchoNames = handlers.showcaseParametersEchoNames;
    if (handler_showcaseParametersEchoNames) {
                    if (bindings?.showcaseParametersEchoNames?.output) { throw new Error("Event stream operation showcaseParametersEchoNames does not support an output schema binding"); }
                    if (!options?.integration?.secured) { throw new Error("Missing secured request policy"); }
    }
    const handler_showcaseParametersEchoParts = handlers.showcaseParametersEchoParts;
    if (handler_showcaseParametersEchoParts) {
                    if (!options?.integration?.secured) { throw new Error("Missing secured request policy"); }
    }
    const multipartAdapter_showcaseParametersEchoPartsFactory = options?.multipart?.showcaseParametersEchoParts;
    if (handler_showcaseParametersEchoParts && !multipartAdapter_showcaseParametersEchoPartsFactory) { throw new Error("Missing multipart adapter for showcaseParametersEchoParts"); }
    const multipartAdapter_showcaseParametersEchoParts = handler_showcaseParametersEchoParts && multipartAdapter_showcaseParametersEchoPartsFactory?.({
        id: "Showcase.Parameters.EchoParts",
        requiredParts: ["service", "security", "eventStreams"],
        maxParts: {},
        maxBodySize: bodyLimits.upload
    }) as GeneratedMultipartAdapter<GeneratedMultipartAdapterPart<Multipart["showcaseParametersEchoParts"]>> | undefined;
    const handler_showcaseRoutesGetUser = handlers.showcaseRoutesGetUser;
    const handler_showcaseRoutesDeleteUser = handlers.showcaseRoutesDeleteUser;
    const handler_showcaseRoutesListPosts = handlers.showcaseRoutesListPosts;
    const handler_showcaseRoutesGetPost = handlers.showcaseRoutesGetPost;
    const handler_showcaseRoutesGetMe = handlers.showcaseRoutesGetMe;
    const handler_showcaseRoutesGetMyTeamSection = handlers.showcaseRoutesGetMyTeamSection;
    const handler_showcaseRoutesGetTeamEntry = handlers.showcaseRoutesGetTeamEntry;
    const handler_showcasePathsPlain = handlers.showcasePathsPlain;
    const handler_showcasePathsEncoded = handlers.showcasePathsEncoded;
    const handler_showcasePathsPunctuation = handlers.showcasePathsPunctuation;
    const handler_showcasePathsPunctuationEncoded = handlers.showcasePathsPunctuationEncoded;
    const handler_showcasePathsReserved = handlers.showcasePathsReserved;
    const handler_showcasePathsQuoted = handlers.showcasePathsQuoted;
    const handler_showcasePathsPercent = handlers.showcasePathsPercent;
    const handler_showcasePathsWildcards = handlers.showcasePathsWildcards;
    const handler_showcasePathsBatch = handlers.showcasePathsBatch;
    const handler_showcasePathsUpper = handlers.showcasePathsUpper;
    const handler_showcasePathsLower = handlers.showcasePathsLower;
    const handler_showcasePathsHyphen = handlers.showcasePathsHyphen;
    const handler_showcasePathsSymbols = handlers.showcasePathsSymbols;
    const handler_showcasePartialPathsItem = handlers.showcasePartialPathsItem;
    const handler_showcasePartialPathsItemCancel = handlers.showcasePartialPathsItemCancel;
    const handler_showcasePartialPathsFile = handlers.showcasePartialPathsFile;
    const handler_showcasePartialPathsPrice = handlers.showcasePartialPathsPrice;
    const handler_showcasePartialPathsRange = handlers.showcasePartialPathsRange;
    const handler_showcaseTransportUploadMultipart = handlers.showcaseTransportUploadMultipart;
    if (handler_showcaseTransportUploadMultipart) {
                    if (!options?.integration?.secured) { throw new Error("Missing secured request policy"); }
    }
    const multipartAdapter_showcaseTransportUploadMultipartFactory = options?.multipart?.showcaseTransportUploadMultipart;
    if (handler_showcaseTransportUploadMultipart && !multipartAdapter_showcaseTransportUploadMultipartFactory) { throw new Error("Missing multipart adapter for showcaseTransportUploadMultipart"); }
    const multipartAdapter_showcaseTransportUploadMultipart = handler_showcaseTransportUploadMultipart && multipartAdapter_showcaseTransportUploadMultipartFactory?.({
        id: "Showcase.Transport.UploadMultipart",
        requiredParts: ["file", "metadata"],
        maxParts: { "attachments": 2 },
        maxBodySize: bodyLimits.upload
    }) as GeneratedMultipartAdapter<GeneratedMultipartAdapterPart<Multipart["showcaseTransportUploadMultipart"]>> | undefined;
    const handler_showcaseTransportUploadFile = handlers.showcaseTransportUploadFile;
    if (handler_showcaseTransportUploadFile) {
                    if (!options?.integration?.secured) { throw new Error("Missing secured request policy"); }
    }
    const handler_showcaseTransportUploadBinary = handlers.showcaseTransportUploadBinary;
    if (handler_showcaseTransportUploadBinary) {
                    if (!options?.integration?.secured) { throw new Error("Missing secured request policy"); }
    }
    const handler_showcaseTransportUploadImage = handlers.showcaseTransportUploadImage;
    if (handler_showcaseTransportUploadImage) {
                    if (!options?.integration?.secured) { throw new Error("Missing secured request policy"); }
    }
    const handler_showcaseTransportDeleteWithBody = handlers.showcaseTransportDeleteWithBody;
    if (handler_showcaseTransportDeleteWithBody) {
                    if (!options?.integration?.secured) { throw new Error("Missing secured request policy"); }
    }
    const handler_showcaseNotesEchoNotes = handlers.showcaseNotesEchoNotes;
    const handler_showcaseAgreementsCreateAgreement = handlers.showcaseAgreementsCreateAgreement;
    const handler_showcaseAgreementsReplaceAgreements = handlers.showcaseAgreementsReplaceAgreements;
    const handler_adminUserCreate = handlers.adminUserCreate;
    const handler_adminUserUpdate = handlers.adminUserUpdate;
    const handler_adminUserPatch = handlers.adminUserPatch;
    const handler_adminUserDelete = handlers.adminUserDelete;
    const handler_adminUserList = handlers.adminUserList;
    if (handler_adminUserList) {
                    if (!bindings?.adminUserList?.output) { throw new Error("Missing schema binding for adminUserList output"); }
    }
    const handler_adminUserGet = handlers.adminUserGet;
    const handler_adminConsentCreate = handlers.adminConsentCreate;
    const handler_adminConsentPatch = handlers.adminConsentPatch;
    const handler_adminConsentGet = handlers.adminConsentGet;
    const handler_v1CatalogProductsListCategories = handlers.v1CatalogProductsListCategories;
    const handler_v1CatalogProductsGet = handlers.v1CatalogProductsGet;
    const handler_v2CatalogProductsListCategories = handlers.v2CatalogProductsListCategories;
    const handler_v2CatalogProductsGet = handlers.v2CatalogProductsGet;
    const router = express.Router({ caseSensitive: true });
    if (handler_showcaseWebSocketsChat) {
                    const sendPublicError_showcaseWebSocketsChat = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/rooms/:room_id/chat", generatedHandshakeFilter, ...generatedGuardedMiddleware([...(options?.integration?.secured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseWebSocketsChat ?? []), generatedRequestContextMiddleware(options?.integration?.secured)]), async (request: Request, _response: Response, next: NextFunction) => {
                            const upgrade = takeGeneratedUpgrade(request);
                            if (!upgrade) {
                                next("route");
                                return;
                            }
                            let decodedInput: ShowcaseWebSocketsChatInput;
                            try {
                                        const raw_roomId = readRequestParameter(request, "path", "room_id");
                                    const parsed_roomId = parseParameterString(raw_roomId, "room_id", true);
                                    const raw_nickname = readRequestParameter(request, "query", "nickname");
                                    const parsed_nickname = parseParameterString(raw_nickname, "nickname", false);
                                    const raw_clientVersion = readRequestParameter(request, "header", "X-Client-Version");
                                    const parsed_clientVersion = parseParameterString(raw_clientVersion, "X-Client-Version", false);
                                    const raw_apiKey = readRequestParameter(request, "header", "Authorization");
                                    const parsed_apiKey = parseParameterString(raw_apiKey, "Authorization", true);

                                    decodedInput = {
                                        roomId: parsed_roomId,
                                        nickname: parsed_nickname,
                                        clientVersion: parsed_clientVersion,
                                        apiKey: parsed_apiKey,
                                    } as ShowcaseWebSocketsChatInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.WebSockets.Chat", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseWebSocketsChat"], ShowcaseWebSocketsChatInput>;
                            try {
                                input = (bindings?.showcaseWebSocketsChat?.input ? bindings.showcaseWebSocketsChat.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseWebSocketsChat"], ShowcaseWebSocketsChatInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.WebSockets.Chat", "input", error) : generatedThrownError(error));
                                return;
                            }

                            try {
                                await serveGeneratedMessageChannel(
                                    messageChannels,
                                    upgrade,
                                    "Showcase.WebSockets.Chat",
                                    (incoming: AsyncIterable<ShowcaseWebSocketsChatClientMessage>, signal: AbortSignal) => handler_showcaseWebSocketsChat(input, generatedRequestContext<GeneratedHandlerContext<Integration, "secured">>(request), incoming, signal),
                                    decodeShowcaseWebSocketsChatClientMessage,
                                    (message: ShowcaseWebSocketsChatServerMessage) => stringifyJsonResponse(encodeShowcaseWebSocketsChatServerMessage(message))
                                );
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseWebSocketsChat(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.WebSockets.Chat", "output", failure));
                        }
                    });
    }
    if (handler_showcaseRoutesGetMyTeamSection) {
                    const sendPublicError_showcaseRoutesGetMyTeamSection = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/routes/teams/my%20team/:section", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseRoutesGetMyTeamSection ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseRoutesGetMyTeamSectionInput;
                            try {
                                        const raw_section = readRequestParameter(request, "path", "section");
                                    const parsed_section = parseParameterString(raw_section, "section", true);

                                    decodedInput = {
                                        section: parsed_section,
                                    } as ShowcaseRoutesGetMyTeamSectionInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Routes.GetMyTeamSection", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseRoutesGetMyTeamSection"], ShowcaseRoutesGetMyTeamSectionInput>;
                            try {
                                input = (bindings?.showcaseRoutesGetMyTeamSection?.input ? bindings.showcaseRoutesGetMyTeamSection.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseRoutesGetMyTeamSection"], ShowcaseRoutesGetMyTeamSectionInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Routes.GetMyTeamSection", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseRoutesGetMyTeamSection(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseRoutesGetMyTeamSection(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseRoutesGetMyTeamSection"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseRoutesGetMyTeamSection?.output ? bindings.showcaseRoutesGetMyTeamSection.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseRoutesGetMyTeamSection"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Routes.GetMyTeamSection", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Routes.GetMyTeamSection", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseRoutesGetMyTeamSection(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Routes.GetMyTeamSection", "output", failure));
                        }
                    });
    }
    if (handler_showcaseRoutesGetMe) {
                    const sendPublicError_showcaseRoutesGetMe = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/routes/users/me", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseRoutesGetMe ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: void;
                            try {
                                        decodedInput = undefined;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Routes.GetMe", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseRoutesGetMe"], void>;
                            try {
                                input = (bindings?.showcaseRoutesGetMe?.input ? bindings.showcaseRoutesGetMe.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseRoutesGetMe"], void>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Routes.GetMe", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseRoutesGetMe(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseRoutesGetMe(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseRoutesGetMe"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseRoutesGetMe?.output ? bindings.showcaseRoutesGetMe.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseRoutesGetMe"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Routes.GetMe", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Routes.GetMe", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseRoutesGetMe(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Routes.GetMe", "output", failure));
                        }
                    });
    }
    if (handler_showcasePathsWildcards) {
                    const sendPublicError_showcasePathsWildcards = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/\\*/\\*\\*", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePathsWildcards ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: void;
                            try {
                                        decodedInput = undefined;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Paths.Wildcards", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePathsWildcards"], void>;
                            try {
                                input = (bindings?.showcasePathsWildcards?.input ? bindings.showcasePathsWildcards.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePathsWildcards"], void>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Wildcards", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePathsWildcards(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePathsWildcards(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePathsWildcards"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePathsWildcards?.output ? bindings.showcasePathsWildcards.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePathsWildcards"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Wildcards", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Paths.Wildcards", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePathsWildcards(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Paths.Wildcards", "output", failure));
                        }
                    });
    }
    if (handler_showcasePartialPathsItemCancel) {
                    const sendPublicError_showcasePartialPathsItemCancel = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/items/:\"id\"\\:cancel", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePartialPathsItemCancel ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcasePartialPathsItemCancelInput;
                            try {
                                        const raw_id = readRequestParameter(request, "path", "id");
                                    const parsed_id = parseParameterString(raw_id, "id", true);

                                    decodedInput = {
                                        id: parsed_id,
                                    } as ShowcasePartialPathsItemCancelInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.PartialPaths.ItemCancel", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePartialPathsItemCancel"], ShowcasePartialPathsItemCancelInput>;
                            try {
                                input = (bindings?.showcasePartialPathsItemCancel?.input ? bindings.showcasePartialPathsItemCancel.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePartialPathsItemCancel"], ShowcasePartialPathsItemCancelInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.PartialPaths.ItemCancel", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePartialPathsItemCancel(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePartialPathsItemCancel(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePartialPathsItemCancel"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePartialPathsItemCancel?.output ? bindings.showcasePartialPathsItemCancel.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePartialPathsItemCancel"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.PartialPaths.ItemCancel", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.PartialPaths.ItemCancel", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePartialPathsItemCancel(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.PartialPaths.ItemCancel", "output", failure));
                        }
                    });
    }
    if (handler_showcasePartialPathsFile) {
                    const sendPublicError_showcasePartialPathsFile = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/files/:\"name\".json", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePartialPathsFile ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcasePartialPathsFileInput;
                            try {
                                        const raw_name = readRequestParameter(request, "path", "name");
                                    const parsed_name = parseParameterString(raw_name, "name", true);

                                    decodedInput = {
                                        name: parsed_name,
                                    } as ShowcasePartialPathsFileInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.PartialPaths.File", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePartialPathsFile"], ShowcasePartialPathsFileInput>;
                            try {
                                input = (bindings?.showcasePartialPathsFile?.input ? bindings.showcasePartialPathsFile.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePartialPathsFile"], ShowcasePartialPathsFileInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.PartialPaths.File", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePartialPathsFile(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePartialPathsFile(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePartialPathsFile"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePartialPathsFile?.output ? bindings.showcasePartialPathsFile.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePartialPathsFile"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.PartialPaths.File", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.PartialPaths.File", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePartialPathsFile(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.PartialPaths.File", "output", failure));
                        }
                    });
    }
    if (handler_showcasePartialPathsPrice) {
                    const sendPublicError_showcasePartialPathsPrice = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/prices/$$:\"amount\"\\*", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePartialPathsPrice ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcasePartialPathsPriceInput;
                            try {
                                        const raw_amount = readRequestParameter(request, "path", "amount");
                                    const parsed_amount = parseParameterString(raw_amount, "amount", true);

                                    decodedInput = {
                                        amount: parsed_amount,
                                    } as ShowcasePartialPathsPriceInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.PartialPaths.Price", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePartialPathsPrice"], ShowcasePartialPathsPriceInput>;
                            try {
                                input = (bindings?.showcasePartialPathsPrice?.input ? bindings.showcasePartialPathsPrice.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePartialPathsPrice"], ShowcasePartialPathsPriceInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.PartialPaths.Price", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePartialPathsPrice(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePartialPathsPrice(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePartialPathsPrice"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePartialPathsPrice?.output ? bindings.showcasePartialPathsPrice.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePartialPathsPrice"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.PartialPaths.Price", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.PartialPaths.Price", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePartialPathsPrice(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.PartialPaths.Price", "output", failure));
                        }
                    });
    }
    if (handler_showcasePartialPathsRange) {
                    const sendPublicError_showcasePartialPathsRange = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/ranges/:\"low\"..:\"high\"", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePartialPathsRange ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcasePartialPathsRangeInput;
                            try {
                                        const raw_low = readRequestParameter(request, "path", "low");
                                    const parsed_low = parseParameterString(raw_low, "low", true);
                                    const raw_high = readRequestParameter(request, "path", "high");
                                    const parsed_high = parseParameterString(raw_high, "high", true);

                                    decodedInput = {
                                        low: parsed_low,
                                        high: parsed_high,
                                    } as ShowcasePartialPathsRangeInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.PartialPaths.Range", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePartialPathsRange"], ShowcasePartialPathsRangeInput>;
                            try {
                                input = (bindings?.showcasePartialPathsRange?.input ? bindings.showcasePartialPathsRange.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePartialPathsRange"], ShowcasePartialPathsRangeInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.PartialPaths.Range", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePartialPathsRange(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePartialPathsRange(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePartialPathsRange"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePartialPathsRange?.output ? bindings.showcasePartialPathsRange.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePartialPathsRange"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.PartialPaths.Range", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.PartialPaths.Range", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePartialPathsRange(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.PartialPaths.Range", "output", failure));
                        }
                    });
    }
    if (handler_showcaseRoutesGetPost) {
                    const sendPublicError_showcaseRoutesGetPost = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/routes/users/:owner/posts/:id", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseRoutesGetPost ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseRoutesGetPostInput;
                            try {
                                        const raw_owner = readRequestParameter(request, "path", "owner");
                                    const parsed_owner = parseParameterString(raw_owner, "owner", true);
                                    const raw_id = readRequestParameter(request, "path", "id");
                                    const parsed_id = parseParameterString(raw_id, "id", true);

                                    decodedInput = {
                                        owner: parsed_owner,
                                        id: parsed_id,
                                    } as ShowcaseRoutesGetPostInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Routes.GetPost", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseRoutesGetPost"], ShowcaseRoutesGetPostInput>;
                            try {
                                input = (bindings?.showcaseRoutesGetPost?.input ? bindings.showcaseRoutesGetPost.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseRoutesGetPost"], ShowcaseRoutesGetPostInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Routes.GetPost", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseRoutesGetPost(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseRoutesGetPost(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseRoutesGetPost"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseRoutesGetPost?.output ? bindings.showcaseRoutesGetPost.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseRoutesGetPost"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Routes.GetPost", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Routes.GetPost", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseRoutesGetPost(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Routes.GetPost", "output", failure));
                        }
                    });
    }
    if (handler_showcaseRoutesListPosts) {
                    const sendPublicError_showcaseRoutesListPosts = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/routes/users/:user_id/posts", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseRoutesListPosts ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseRoutesListPostsInput;
                            try {
                                        const raw_userId = readRequestParameter(request, "path", "user_id");
                                    const parsed_userId = parseParameterString(raw_userId, "user_id", true);

                                    decodedInput = {
                                        userId: parsed_userId,
                                    } as ShowcaseRoutesListPostsInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Routes.ListPosts", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseRoutesListPosts"], ShowcaseRoutesListPostsInput>;
                            try {
                                input = (bindings?.showcaseRoutesListPosts?.input ? bindings.showcaseRoutesListPosts.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseRoutesListPosts"], ShowcaseRoutesListPostsInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Routes.ListPosts", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseRoutesListPosts(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseRoutesListPosts(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseRoutesListPosts"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseRoutesListPosts?.output ? bindings.showcaseRoutesListPosts.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseRoutesListPosts"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Routes.ListPosts", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Routes.ListPosts", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseRoutesListPosts(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Routes.ListPosts", "output", failure));
                        }
                    });
    }
    if (handler_showcasePathsSymbols) {
                    const sendPublicError_showcasePathsSymbols = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/groups/:\"group.id\"/a%20b", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePathsSymbols ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcasePathsSymbolsInput;
                            try {
                                        const raw_groupId = readRequestParameter(request, "path", "group.id");
                                    const parsed_groupId = parseParameterString(raw_groupId, "group.id", true);

                                    decodedInput = {
                                        groupId: parsed_groupId,
                                    } as ShowcasePathsSymbolsInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Paths.Symbols", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePathsSymbols"], ShowcasePathsSymbolsInput>;
                            try {
                                input = (bindings?.showcasePathsSymbols?.input ? bindings.showcasePathsSymbols.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePathsSymbols"], ShowcasePathsSymbolsInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Symbols", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePathsSymbols(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePathsSymbols(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePathsSymbols"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePathsSymbols?.output ? bindings.showcasePathsSymbols.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePathsSymbols"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Symbols", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Paths.Symbols", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePathsSymbols(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Paths.Symbols", "output", failure));
                        }
                    });
    }
    if (handler_showcaseRoutesGetTeamEntry) {
                    const sendPublicError_showcaseRoutesGetTeamEntry = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/routes/teams/:team/:kind/:entry", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseRoutesGetTeamEntry ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseRoutesGetTeamEntryInput;
                            try {
                                        const raw_team = readRequestParameter(request, "path", "team");
                                    const parsed_team = parseParameterString(raw_team, "team", true);
                                    const raw_kind = readRequestParameter(request, "path", "kind");
                                    const parsed_kind = parseParameterString(raw_kind, "kind", true);
                                    const raw_entry = readRequestParameter(request, "path", "entry");
                                    const parsed_entry = parseParameterString(raw_entry, "entry", true);

                                    decodedInput = {
                                        team: parsed_team,
                                        kind: parsed_kind,
                                        entry: parsed_entry,
                                    } as ShowcaseRoutesGetTeamEntryInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Routes.GetTeamEntry", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseRoutesGetTeamEntry"], ShowcaseRoutesGetTeamEntryInput>;
                            try {
                                input = (bindings?.showcaseRoutesGetTeamEntry?.input ? bindings.showcaseRoutesGetTeamEntry.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseRoutesGetTeamEntry"], ShowcaseRoutesGetTeamEntryInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Routes.GetTeamEntry", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseRoutesGetTeamEntry(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseRoutesGetTeamEntry(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseRoutesGetTeamEntry"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseRoutesGetTeamEntry?.output ? bindings.showcaseRoutesGetTeamEntry.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseRoutesGetTeamEntry"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Routes.GetTeamEntry", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Routes.GetTeamEntry", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseRoutesGetTeamEntry(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Routes.GetTeamEntry", "output", failure));
                        }
                    });
    }
    if (handler_showcaseParametersEchoDates) {
                    const sendPublicError_showcaseParametersEchoDates = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/parameters/dates/:path_day/:path_instant", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseParametersEchoDates ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseParametersEchoDatesInput;
                            try {
                                        const raw_pathDay = readRequestParameter(request, "path", "path_day");
                                    const parsed_pathDay = parseParameterDate(raw_pathDay, "path_day", true);
                                    const raw_pathInstant = readRequestParameter(request, "path", "path_instant");
                                    const parsed_pathInstant = parseParameterDateTime(raw_pathInstant, "path_instant", true);
                                    const raw_queryDay = readRequestParameter(request, "query", "query_day");
                                    const parsed_queryDay = parseParameterDate(raw_queryDay, "query_day", true);
                                    const raw_queryInstant = readRequestParameter(request, "query", "query_instant");
                                    const parsed_queryInstant = parseParameterDateTime(raw_queryInstant, "query_instant", false);
                                    const raw_headerDay = readRequestParameter(request, "header", "X-Day");
                                    const parsed_headerDay = parseParameterDate(raw_headerDay, "X-Day", false);
                                    const raw_headerInstant = readRequestParameter(request, "header", "X-Instant");
                                    const parsed_headerInstant = parseParameterDateTime(raw_headerInstant, "X-Instant", true);
                                    const raw_cookieDay = readRequestParameter(request, "cookie", "cookie_day");
                                    const parsed_cookieDay = parseParameterDate(raw_cookieDay, "cookie_day", true);
                                    const raw_cookieInstant = readRequestParameter(request, "cookie", "cookie_instant");
                                    const parsed_cookieInstant = parseParameterDateTime(raw_cookieInstant, "cookie_instant", false);

                                    decodedInput = {
                                        pathDay: parsed_pathDay,
                                        pathInstant: parsed_pathInstant,
                                        queryDay: parsed_queryDay,
                                        queryInstant: parsed_queryInstant,
                                        headerDay: parsed_headerDay,
                                        headerInstant: parsed_headerInstant,
                                        cookieDay: parsed_cookieDay,
                                        cookieInstant: parsed_cookieInstant,
                                    } as ShowcaseParametersEchoDatesInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Parameters.EchoDates", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseParametersEchoDates"], ShowcaseParametersEchoDatesInput>;
                            try {
                                input = (bindings?.showcaseParametersEchoDates?.input ? bindings.showcaseParametersEchoDates.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseParametersEchoDates"], ShowcaseParametersEchoDatesInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Parameters.EchoDates", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseParametersEchoDates(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseParametersEchoDates(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseParametersEchoDates"], Models.DateEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseParametersEchoDates?.output ? bindings.showcaseParametersEchoDates.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseParametersEchoDates"], Models.DateEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Parameters.EchoDates", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeDateEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Parameters.EchoDates", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseParametersEchoDates(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Parameters.EchoDates", "output", failure));
                        }
                    });
    }
    if (handler_showcaseParametersEchoValues) {
                    const sendPublicError_showcaseParametersEchoValues = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/parameters/values/:path_numbers", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseParametersEchoValues ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseParametersEchoValuesInput;
                            try {
                                        const raw_pathNumbers = readRequestParameter(request, "path", "path_numbers");
                                    const parsed_pathNumbers = parseParameterArray(raw_pathNumbers, "path_numbers", true)?.map((item) => parseParameterBigInt(item, "path_numbers", true, -9223372036854775808n, 9223372036854775807n));
                                    const raw_count = readRequestParameter(request, "query", "count");
                                    const parsed_count = parseParameterNarrowInteger(raw_count, "count", true, -2147483648, 2147483647);
                                    const raw_signed = readRequestParameter(request, "query", "signed");
                                    const parsed_signed = parseParameterNarrowInteger(raw_signed, "signed", false, -2147483648, 2147483647);
                                    const raw_unsigned = readRequestParameter(request, "query", "unsigned");
                                    const parsed_unsigned = parseParameterNarrowInteger(raw_unsigned, "unsigned", false, 0, 4294967295);
                                    const raw_wide = readRequestParameter(request, "query", "wide");
                                    const parsed_wide = parseParameterBigInt(raw_wide, "wide", false, 0n, 18446744073709551615n);
                                    const raw_whole = readRequestParameter(request, "query", "whole");
                                    const parsed_whole = parseParameterBigInt(raw_whole, "whole", false, -9223372036854775808n, 9223372036854775807n);
                                    const raw_flag = readRequestParameter(request, "query", "flag");
                                    const parsed_flag = parseParameterBoolean(raw_flag, "flag", false);
                                    const raw_visibility = readRequestParameter(request, "query", "visibility");
                                    const parsed_visibility = (() => { const value = parseParameterText(raw_visibility, "visibility", false); return value === undefined ? undefined : Models.decodeSampleVisibility(value); })();
                                    const raw_text = readRequestParameter(request, "query", "text");
                                    const parsed_text = parseParameterString(raw_text, "text", false);
                                    const raw_filterName = readRequestParameter(request, "query", "filter[name]");
                                    const parsed_filterName = parseParameterString(raw_filterName, "filter[name]", false);
                                    const raw_numbers = readRequestParameter(request, "query", "numbers");
                                    const parsed_numbers = parseParameterArray(raw_numbers, "numbers", false)?.map((item) => parseParameterBigInt(item, "numbers", true, -9223372036854775808n, 9223372036854775807n));
                                    const raw_unsignedNumbers = readRequestParameter(request, "query", "unsigned_numbers");
                                    const parsed_unsignedNumbers = parseParameterArray(raw_unsignedNumbers, "unsigned_numbers", false)?.map((item) => parseParameterNarrowInteger(item, "unsigned_numbers", true, 0, 4294967295));
                                    const raw_texts = readRequestParameter(request, "query", "texts");
                                    const parsed_texts = parseParameterArray(raw_texts, "texts", false)?.map((item) => parseParameterString(item, "texts", true));
                                    const raw_defaulted = readRequestParameter(request, "query", "defaulted");
                                    const parsed_defaulted = parseParameterArray(raw_defaulted, "defaulted", false)?.map((item) => parseParameterString(item, "defaulted", true));
                                    const raw_headerNumber = readRequestParameter(request, "header", "X-Number");
                                    const parsed_headerNumber = parseParameterNarrowInteger(raw_headerNumber, "X-Number", false, -2147483648, 2147483647);
                                    const raw_headerText = readRequestParameter(request, "header", "X-Text");
                                    const parsed_headerText = parseParameterString(raw_headerText, "X-Text", false);
                                    const raw_headerNumbers = readRequestParameter(request, "header", "X-Numbers");
                                    const parsed_headerNumbers = parseParameterArray(raw_headerNumbers, "X-Numbers", false)?.map((item) => parseParameterBigInt(item, "X-Numbers", true, -9223372036854775808n, 9223372036854775807n));
                                    const raw_headerTexts = readRequestParameter(request, "header", "X-Texts");
                                    const parsed_headerTexts = parseParameterArray(raw_headerTexts, "X-Texts", false)?.map((item) => parseParameterString(item, "X-Texts", true));
                                    const raw_cookieNumber = readRequestParameter(request, "cookie", "cookie_number");
                                    const parsed_cookieNumber = parseParameterNarrowInteger(raw_cookieNumber, "cookie_number", false, -2147483648, 2147483647);
                                    const raw_cookieNumbers = readRequestParameter(request, "cookie", "cookie_numbers");
                                    const parsed_cookieNumbers = parseParameterArray(raw_cookieNumbers, "cookie_numbers", false)?.map((item) => parseParameterBigInt(item, "cookie_numbers", true, -9223372036854775808n, 9223372036854775807n));

                                    decodedInput = {
                                        pathNumbers: parsed_pathNumbers,
                                        count: parsed_count,
                                        signed: parsed_signed,
                                        unsigned: parsed_unsigned,
                                        wide: parsed_wide,
                                        whole: parsed_whole,
                                        flag: parsed_flag,
                                        visibility: parsed_visibility,
                                        text: parsed_text,
                                        filterName: parsed_filterName,
                                        numbers: parsed_numbers,
                                        unsignedNumbers: parsed_unsignedNumbers,
                                        texts: parsed_texts,
                                        defaulted: parsed_defaulted,
                                        headerNumber: parsed_headerNumber,
                                        headerText: parsed_headerText,
                                        headerNumbers: parsed_headerNumbers,
                                        headerTexts: parsed_headerTexts,
                                        cookieNumber: parsed_cookieNumber,
                                        cookieNumbers: parsed_cookieNumbers,
                                    } as ShowcaseParametersEchoValuesInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Parameters.EchoValues", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseParametersEchoValues"], ShowcaseParametersEchoValuesInput>;
                            try {
                                input = (bindings?.showcaseParametersEchoValues?.input ? bindings.showcaseParametersEchoValues.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseParametersEchoValues"], ShowcaseParametersEchoValuesInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Parameters.EchoValues", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseParametersEchoValues(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseParametersEchoValues(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseParametersEchoValues"], Models.ValueEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseParametersEchoValues?.output ? bindings.showcaseParametersEchoValues.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseParametersEchoValues"], Models.ValueEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Parameters.EchoValues", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeValueEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Parameters.EchoValues", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseParametersEchoValues(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Parameters.EchoValues", "output", failure));
                        }
                    });
    }
    if (handler_showcaseParametersEchoTimes) {
                    const sendPublicError_showcaseParametersEchoTimes = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/showcase/parameters/times/:path_time", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseParametersEchoTimes ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseParametersEchoTimesInput;
                            try {
                                        const raw_pathTime = readRequestParameter(request, "path", "path_time");
                                    const parsed_pathTime = parseParameterTime(raw_pathTime, "path_time", true);
                                    const raw_queryTime = readRequestParameter(request, "query", "query_time");
                                    const parsed_queryTime = parseParameterTime(raw_queryTime, "query_time", true);
                                    const raw_headerTime = readRequestParameter(request, "header", "X-Time");
                                    const parsed_headerTime = parseParameterTime(raw_headerTime, "X-Time", true);
                                    const raw_cookieTime = readRequestParameter(request, "cookie", "cookie_time");
                                    const parsed_cookieTime = parseParameterTime(raw_cookieTime, "cookie_time", false);
                                    const body = Models.decodeTimeEcho(parseJsonBody(request.body));
                                    decodedInput = {
                                        pathTime: parsed_pathTime,
                                        queryTime: parsed_queryTime,
                                        headerTime: parsed_headerTime,
                                        cookieTime: parsed_cookieTime,
                                        body,
                                    } as ShowcaseParametersEchoTimesInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Parameters.EchoTimes", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseParametersEchoTimes"], ShowcaseParametersEchoTimesInput>;
                            try {
                                input = (bindings?.showcaseParametersEchoTimes?.input ? bindings.showcaseParametersEchoTimes.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseParametersEchoTimes"], ShowcaseParametersEchoTimesInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Parameters.EchoTimes", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseParametersEchoTimes(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseParametersEchoTimes(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseParametersEchoTimes"], Models.TimeEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseParametersEchoTimes?.output ? bindings.showcaseParametersEchoTimes.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseParametersEchoTimes"], Models.TimeEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Parameters.EchoTimes", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeTimeEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Parameters.EchoTimes", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseParametersEchoTimes(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Parameters.EchoTimes", "output", failure));
                        }
                    });
    }
    if (handler_showcaseParametersEchoNames) {
                    const sendPublicError_showcaseParametersEchoNames = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };
                    const bindEvent_showcaseParametersEchoNames = (event: ShowcaseParametersEchoNamesEvent<Bindings["showcaseParametersEchoNames"]>): ShowcaseParametersEchoNamesEvent => {
                        switch (event.type) {
                            case "names": {
                                const binding = bindings?.showcaseParametersEchoNames?.events?.["names"];
                                return (binding ? { type: event.type, data: binding.parse(event.data) } : event) as ShowcaseParametersEchoNamesEvent;
                            }
                            default:
                                return event as ShowcaseParametersEchoNamesEvent;
                        }
                    };
                        router.get("/showcase/parameters/names/:service", ...generatedGuardedMiddleware([...(options?.integration?.secured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseParametersEchoNames ?? []), generatedRequestContextMiddleware(options?.integration?.secured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseParametersEchoNamesInput;
                            try {
                                        const raw_service = readRequestParameter(request, "path", "service");
                                    const parsed_service = parseParameterString(raw_service, "service", true);
                                    const raw_values = readRequestParameter(request, "query", "values");
                                    const parsed_values = parseParameterArray(raw_values, "values", true)?.map((item) => parseParameterString(item, "values", true));
                                    const raw_security = readRequestParameter(request, "query", "security");
                                    const parsed_security = parseParameterString(raw_security, "security", true);
                                    const raw_request = readRequestParameter(request, "query", "request");
                                    const parsed_request = parseParameterString(raw_request, "request", false);
                                    const raw_eventStreams = readRequestParameter(request, "header", "X-Event-Streams");
                                    const parsed_eventStreams = parseParameterString(raw_eventStreams, "X-Event-Streams", true);
                                    const raw_client = readRequestParameter(request, "header", "X-Client");
                                    const parsed_client = parseParameterString(raw_client, "X-Client", false);
                                    const raw_cookies = readRequestParameter(request, "cookie", "cookies");
                                    const parsed_cookies = parseParameterString(raw_cookies, "cookies", true);
                                    const raw_headers = readRequestParameter(request, "cookie", "headers");
                                    const parsed_headers = parseParameterString(raw_headers, "headers", false);
                                    const raw_apiKey = readRequestParameter(request, "header", "Authorization");
                                    const parsed_apiKey = parseParameterString(raw_apiKey, "Authorization", true);

                                    decodedInput = {
                                        service: parsed_service,
                                        values: parsed_values,
                                        security: parsed_security,
                                        request: parsed_request,
                                        eventStreams: parsed_eventStreams,
                                        client: parsed_client,
                                        cookies: parsed_cookies,
                                        headers: parsed_headers,
                                        apiKey: parsed_apiKey,
                                    } as ShowcaseParametersEchoNamesInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Parameters.EchoNames", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseParametersEchoNames"], ShowcaseParametersEchoNamesInput>;
                            try {
                                input = (bindings?.showcaseParametersEchoNames?.input ? bindings.showcaseParametersEchoNames.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseParametersEchoNames"], ShowcaseParametersEchoNamesInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Parameters.EchoNames", "input", error) : generatedThrownError(error));
                                return;
                            }

                                        const eventStreamController = createGeneratedEventStreamAbortController(response);
                                    if (eventStreamController.signal.aborted) {
                                        return;
                                    }
                            try {
                                const handlerOutput = await handler_showcaseParametersEchoNames(input, generatedRequestContext<GeneratedHandlerContext<Integration, "secured">>(request), eventStreamController.signal);
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseParametersEchoNames(output, response)) { return; }
                                                    await sendGeneratedEventStream(response, output, eventStreamController, eventStreamKeepAliveIntervalMs, (event: ShowcaseParametersEchoNamesEvent<Bindings["showcaseParametersEchoNames"]>) => encodeEvent_showcaseParametersEchoNames(bindEvent_showcaseParametersEchoNames(event)));
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Parameters.EchoNames", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseParametersEchoNames(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Parameters.EchoNames", "output", failure));
                        }
                    });
    }
    if (handler_showcaseRoutesGetUser) {
                    const sendPublicError_showcaseRoutesGetUser = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/routes/users/:id", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseRoutesGetUser ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseRoutesGetUserInput;
                            try {
                                        const raw_id = readRequestParameter(request, "path", "id");
                                    const parsed_id = parseParameterString(raw_id, "id", true);

                                    decodedInput = {
                                        id: parsed_id,
                                    } as ShowcaseRoutesGetUserInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Routes.GetUser", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseRoutesGetUser"], ShowcaseRoutesGetUserInput>;
                            try {
                                input = (bindings?.showcaseRoutesGetUser?.input ? bindings.showcaseRoutesGetUser.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseRoutesGetUser"], ShowcaseRoutesGetUserInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Routes.GetUser", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseRoutesGetUser(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseRoutesGetUser(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseRoutesGetUser"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseRoutesGetUser?.output ? bindings.showcaseRoutesGetUser.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseRoutesGetUser"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Routes.GetUser", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Routes.GetUser", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseRoutesGetUser(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Routes.GetUser", "output", failure));
                        }
                    });
    }
    if (handler_showcaseRoutesDeleteUser) {
                    const sendPublicError_showcaseRoutesDeleteUser = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.delete("/showcase/routes/users/:user_id", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseRoutesDeleteUser ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseRoutesDeleteUserInput;
                            try {
                                        const raw_userId = readRequestParameter(request, "path", "user_id");
                                    const parsed_userId = parseParameterString(raw_userId, "user_id", true);

                                    decodedInput = {
                                        userId: parsed_userId,
                                    } as ShowcaseRoutesDeleteUserInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Routes.DeleteUser", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseRoutesDeleteUser"], ShowcaseRoutesDeleteUserInput>;
                            try {
                                input = (bindings?.showcaseRoutesDeleteUser?.input ? bindings.showcaseRoutesDeleteUser.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseRoutesDeleteUser"], ShowcaseRoutesDeleteUserInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Routes.DeleteUser", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseRoutesDeleteUser(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseRoutesDeleteUser(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseRoutesDeleteUser"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseRoutesDeleteUser?.output ? bindings.showcaseRoutesDeleteUser.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseRoutesDeleteUser"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Routes.DeleteUser", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Routes.DeleteUser", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseRoutesDeleteUser(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Routes.DeleteUser", "output", failure));
                        }
                    });
    }
    if (handler_showcasePathsHyphen) {
                    const sendPublicError_showcasePathsHyphen = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/users/:\"user-id\"", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePathsHyphen ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcasePathsHyphenInput;
                            try {
                                        const raw_userId = readRequestParameter(request, "path", "user-id");
                                    const parsed_userId = parseParameterString(raw_userId, "user-id", true);

                                    decodedInput = {
                                        userId: parsed_userId,
                                    } as ShowcasePathsHyphenInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Paths.Hyphen", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePathsHyphen"], ShowcasePathsHyphenInput>;
                            try {
                                input = (bindings?.showcasePathsHyphen?.input ? bindings.showcasePathsHyphen.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePathsHyphen"], ShowcasePathsHyphenInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Hyphen", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePathsHyphen(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePathsHyphen(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePathsHyphen"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePathsHyphen?.output ? bindings.showcasePathsHyphen.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePathsHyphen"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Hyphen", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Paths.Hyphen", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePathsHyphen(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Paths.Hyphen", "output", failure));
                        }
                    });
    }
    if (handler_showcasePartialPathsItem) {
                    const sendPublicError_showcasePartialPathsItem = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/items/:id", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePartialPathsItem ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcasePartialPathsItemInput;
                            try {
                                        const raw_id = readRequestParameter(request, "path", "id");
                                    const parsed_id = parseParameterString(raw_id, "id", true);

                                    decodedInput = {
                                        id: parsed_id,
                                    } as ShowcasePartialPathsItemInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.PartialPaths.Item", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePartialPathsItem"], ShowcasePartialPathsItemInput>;
                            try {
                                input = (bindings?.showcasePartialPathsItem?.input ? bindings.showcasePartialPathsItem.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePartialPathsItem"], ShowcasePartialPathsItemInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.PartialPaths.Item", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePartialPathsItem(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePartialPathsItem(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePartialPathsItem"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePartialPathsItem?.output ? bindings.showcasePartialPathsItem.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePartialPathsItem"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.PartialPaths.Item", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.PartialPaths.Item", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePartialPathsItem(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.PartialPaths.Item", "output", failure));
                        }
                    });
    }
    if (handler_v1CatalogProductsGet) {
                    const sendPublicError_v1CatalogProductsGet = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/api/v1/products/:product_id", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.v1CatalogProductsGet ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: V1CatalogProductsGetInput;
                            try {
                                        const raw_productId = readRequestParameter(request, "path", "product_id");
                                    const parsed_productId = parseParameterString(raw_productId, "product_id", true);

                                    decodedInput = {
                                        productId: parsed_productId,
                                    } as V1CatalogProductsGetInput;
                            } catch (error) {
                                next(new GeneratedValidationError("V1Catalog.Products.Get", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["v1CatalogProductsGet"], V1CatalogProductsGetInput>;
                            try {
                                input = (bindings?.v1CatalogProductsGet?.input ? bindings.v1CatalogProductsGet.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["v1CatalogProductsGet"], V1CatalogProductsGetInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("V1Catalog.Products.Get", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_v1CatalogProductsGet(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_v1CatalogProductsGet(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["v1CatalogProductsGet"], Models.V1CatalogProduct>;
                                                    try {
                                                        publicOutput = (bindings?.v1CatalogProductsGet?.output ? bindings.v1CatalogProductsGet.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["v1CatalogProductsGet"], Models.V1CatalogProduct>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("V1Catalog.Products.Get", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeV1CatalogProduct(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("V1Catalog.Products.Get", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_v1CatalogProductsGet(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("V1Catalog.Products.Get", "output", failure));
                        }
                    });
    }
    if (handler_v2CatalogProductsGet) {
                    const sendPublicError_v2CatalogProductsGet = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/api/v2/products/:product_id", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.v2CatalogProductsGet ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: V2CatalogProductsGetInput;
                            try {
                                        const raw_productId = readRequestParameter(request, "path", "product_id");
                                    const parsed_productId = parseParameterString(raw_productId, "product_id", true);

                                    decodedInput = {
                                        productId: parsed_productId,
                                    } as V2CatalogProductsGetInput;
                            } catch (error) {
                                next(new GeneratedValidationError("V2Catalog.Products.Get", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["v2CatalogProductsGet"], V2CatalogProductsGetInput>;
                            try {
                                input = (bindings?.v2CatalogProductsGet?.input ? bindings.v2CatalogProductsGet.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["v2CatalogProductsGet"], V2CatalogProductsGetInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("V2Catalog.Products.Get", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_v2CatalogProductsGet(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_v2CatalogProductsGet(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["v2CatalogProductsGet"], Models.V2CatalogProduct>;
                                                    try {
                                                        publicOutput = (bindings?.v2CatalogProductsGet?.output ? bindings.v2CatalogProductsGet.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["v2CatalogProductsGet"], Models.V2CatalogProduct>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("V2Catalog.Products.Get", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeV2CatalogProduct(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("V2Catalog.Products.Get", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_v2CatalogProductsGet(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("V2Catalog.Products.Get", "output", failure));
                        }
                    });
    }
    if (handler_showcaseEventStreamsWatchNotifications) {
                    const sendPublicError_showcaseEventStreamsWatchNotifications = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };
                    const bindEvent_showcaseEventStreamsWatchNotifications = (event: ShowcaseEventStreamsWatchNotificationsEvent<Bindings["showcaseEventStreamsWatchNotifications"]>): ShowcaseEventStreamsWatchNotificationsEvent => {
                        switch (event.type) {
                            case "notification": {
                                const binding = bindings?.showcaseEventStreamsWatchNotifications?.events?.["notification"];
                                return (binding ? { type: event.type, data: binding.parse(event.data) } : event) as ShowcaseEventStreamsWatchNotificationsEvent;
                            }
                            default:
                                return event as ShowcaseEventStreamsWatchNotificationsEvent;
                        }
                    };
                        router.get("/showcase/events/notifications", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseEventStreamsWatchNotifications ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseEventStreamsWatchNotificationsInput;
                            try {
                                        const raw_channel = readRequestParameter(request, "query", "channel");
                                    const parsed_channel = parseParameterString(raw_channel, "channel", false);
                                    const raw_lastEventId = readRequestParameter(request, "header", "Last-Event-ID");
                                    const parsed_lastEventId = parseParameterString(raw_lastEventId, "Last-Event-ID", false);

                                    decodedInput = {
                                        channel: parsed_channel,
                                        lastEventId: parsed_lastEventId,
                                    } as ShowcaseEventStreamsWatchNotificationsInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.EventStreams.WatchNotifications", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseEventStreamsWatchNotifications"], ShowcaseEventStreamsWatchNotificationsInput>;
                            try {
                                input = (bindings?.showcaseEventStreamsWatchNotifications?.input ? bindings.showcaseEventStreamsWatchNotifications.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseEventStreamsWatchNotifications"], ShowcaseEventStreamsWatchNotificationsInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.EventStreams.WatchNotifications", "input", error) : generatedThrownError(error));
                                return;
                            }

                                        const eventStreamController = createGeneratedEventStreamAbortController(response);
                                    if (eventStreamController.signal.aborted) {
                                        return;
                                    }
                            try {
                                const handlerOutput = await handler_showcaseEventStreamsWatchNotifications(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request), eventStreamController.signal);
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseEventStreamsWatchNotifications(output, response)) { return; }
                                                    await sendGeneratedEventStream(response, output, eventStreamController, eventStreamKeepAliveIntervalMs, (message: StreamMessage<ShowcaseEventStreamsWatchNotificationsEvent<Bindings["showcaseEventStreamsWatchNotifications"]>>) => encodeStreamMessage_showcaseEventStreamsWatchNotifications(message, bindEvent_showcaseEventStreamsWatchNotifications));
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.EventStreams.WatchNotifications", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseEventStreamsWatchNotifications(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.EventStreams.WatchNotifications", "output", failure));
                        }
                    });
    }
    if (handler_showcaseEventStreamsGenerateReport) {
                    const sendPublicError_showcaseEventStreamsGenerateReport = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };
                    const bindEvent_showcaseEventStreamsGenerateReport = (event: ShowcaseEventStreamsGenerateReportEvent<Bindings["showcaseEventStreamsGenerateReport"]>): ShowcaseEventStreamsGenerateReportEvent => {
                        switch (event.type) {
                            case "progress": {
                                const binding = bindings?.showcaseEventStreamsGenerateReport?.events?.["progress"];
                                return (binding ? { type: event.type, data: binding.parse(event.data) } : event) as ShowcaseEventStreamsGenerateReportEvent;
                            }
                            case "rowReady": {
                                const binding = bindings?.showcaseEventStreamsGenerateReport?.events?.["rowReady"];
                                return (binding ? { type: event.type, data: binding.parse(event.data) } : event) as ShowcaseEventStreamsGenerateReportEvent;
                            }
                            case "completed": {
                                const binding = bindings?.showcaseEventStreamsGenerateReport?.events?.["completed"];
                                return (binding ? { type: event.type, data: binding.parse(event.data) } : event) as ShowcaseEventStreamsGenerateReportEvent;
                            }
                            case "failed": {
                                const binding = bindings?.showcaseEventStreamsGenerateReport?.events?.["failed"];
                                return (binding ? { type: event.type, data: binding.parse(event.data) } : event) as ShowcaseEventStreamsGenerateReportEvent;
                            }
                            default:
                                return event as ShowcaseEventStreamsGenerateReportEvent;
                        }
                    };
                        router.post("/showcase/events/reports", ...generatedGuardedMiddleware([...(options?.integration?.secured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseEventStreamsGenerateReport ?? []), generatedRequestContextMiddleware(options?.integration?.secured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseEventStreamsGenerateReportInput;
                            try {
                                        const raw_apiKey = readRequestParameter(request, "header", "Authorization");
                                    const parsed_apiKey = parseParameterString(raw_apiKey, "Authorization", true);
                                    const body = Models.decodeReportRequest(parseJsonBody(request.body));
                                    decodedInput = {
                                        apiKey: parsed_apiKey,
                                        body,
                                    } as ShowcaseEventStreamsGenerateReportInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.EventStreams.GenerateReport", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseEventStreamsGenerateReport"], ShowcaseEventStreamsGenerateReportInput>;
                            try {
                                input = (bindings?.showcaseEventStreamsGenerateReport?.input ? bindings.showcaseEventStreamsGenerateReport.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseEventStreamsGenerateReport"], ShowcaseEventStreamsGenerateReportInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.EventStreams.GenerateReport", "input", error) : generatedThrownError(error));
                                return;
                            }

                                        const eventStreamController = createGeneratedEventStreamAbortController(response);
                                    if (eventStreamController.signal.aborted) {
                                        return;
                                    }
                            try {
                                const handlerOutput = await handler_showcaseEventStreamsGenerateReport(input, generatedRequestContext<GeneratedHandlerContext<Integration, "secured">>(request), eventStreamController.signal);
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseEventStreamsGenerateReport(output, response)) { return; }
                                                    await sendGeneratedEventStream(response, output, eventStreamController, eventStreamKeepAliveIntervalMs, (event: ShowcaseEventStreamsGenerateReportEvent<Bindings["showcaseEventStreamsGenerateReport"]>) => encodeEvent_showcaseEventStreamsGenerateReport(bindEvent_showcaseEventStreamsGenerateReport(event)));
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.EventStreams.GenerateReport", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseEventStreamsGenerateReport(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.EventStreams.GenerateReport", "output", failure));
                        }
                    });
    }
    if (handler_showcaseParametersEchoParts && multipartAdapter_showcaseParametersEchoParts) {
                    const sendPublicError_showcaseParametersEchoParts = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/showcase/parameters/names", ...generatedGuardedMiddleware([...(options?.integration?.secured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseParametersEchoParts ?? []), generatedRequestContextMiddleware(options?.integration?.secured), generatedUploadLimit(bodyLimits.upload), ...multipartAdapter_showcaseParametersEchoParts.middleware]), async (request: Request, response: Response, next: NextFunction) => {
                                        let multipartParts: ReadonlyMap<string, readonly GeneratedMultipartAdapterPart<Multipart["showcaseParametersEchoParts"]>[]>;
                                    try {
                                        multipartParts = await multipartAdapter_showcaseParametersEchoParts.read(request, response);
                                    } catch (error) {
                                        next(generatedThrownError(error));
                                        return;
                                    }
                                    if (response.headersSent || response.writableEnded) {
                                        return;
                                    }
                            let decodedInput: ShowcaseParametersEchoPartsInput<Multipart>;
                            try {
                                        const raw_apiKey = readRequestParameter(request, "header", "Authorization");
                                    const parsed_apiKey = parseParameterString(raw_apiKey, "Authorization", true);
                                    const body = {
                                        parts: multipartParts,
                                        required: {
                                                                    "service": generatedRequiredMultipartPart(multipartParts, "service"),
                                                                    "security": generatedRequiredMultipartPart(multipartParts, "security"),
                                                                    "eventStreams": generatedRequiredMultipartPart(multipartParts, "eventStreams")
                                        }
                                    } as GeneratedMultipartBody<GeneratedMultipartAdapterPart<Multipart["showcaseParametersEchoParts"]>, "service" | "security" | "eventStreams">;
                                    decodedInput = {
                                        apiKey: parsed_apiKey,
                                        body,
                                    } as ShowcaseParametersEchoPartsInput<Multipart>;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Parameters.EchoParts", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseParametersEchoParts"], ShowcaseParametersEchoPartsInput<Multipart>>;
                            try {
                                input = (bindings?.showcaseParametersEchoParts?.input ? bindings.showcaseParametersEchoParts.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseParametersEchoParts"], ShowcaseParametersEchoPartsInput<Multipart>>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Parameters.EchoParts", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseParametersEchoParts(input, generatedRequestContext<GeneratedHandlerContext<Integration, "secured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseParametersEchoParts(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseParametersEchoParts"], string[]>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseParametersEchoParts?.output ? bindings.showcaseParametersEchoParts.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseParametersEchoParts"], string[]>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Parameters.EchoParts", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = generatedSchema1().parse(publicOutput.map((item) => item));
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Parameters.EchoParts", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseParametersEchoParts(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Parameters.EchoParts", "output", failure));
                        }
                    });
    }
    if (handler_showcasePathsPlain) {
                    const sendPublicError_showcasePathsPlain = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/caf%C3%A9%20au%20lait", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePathsPlain ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: void;
                            try {
                                        decodedInput = undefined;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Paths.Plain", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePathsPlain"], void>;
                            try {
                                input = (bindings?.showcasePathsPlain?.input ? bindings.showcasePathsPlain.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePathsPlain"], void>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Plain", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePathsPlain(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePathsPlain(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePathsPlain"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePathsPlain?.output ? bindings.showcasePathsPlain.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePathsPlain"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Plain", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Paths.Plain", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePathsPlain(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Paths.Plain", "output", failure));
                        }
                    });
    }
    if (handler_showcasePathsEncoded) {
                    const sendPublicError_showcasePathsEncoded = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/caf%C3%A9%20noir", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePathsEncoded ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: void;
                            try {
                                        decodedInput = undefined;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Paths.Encoded", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePathsEncoded"], void>;
                            try {
                                input = (bindings?.showcasePathsEncoded?.input ? bindings.showcasePathsEncoded.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePathsEncoded"], void>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Encoded", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePathsEncoded(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePathsEncoded(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePathsEncoded"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePathsEncoded?.output ? bindings.showcasePathsEncoded.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePathsEncoded"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Encoded", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Paths.Encoded", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePathsEncoded(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Paths.Encoded", "output", failure));
                        }
                    });
    }
    if (handler_showcasePathsPunctuation) {
                    const sendPublicError_showcasePathsPunctuation = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/-._~\\!$&'\\(\\)\\*\\+,;=\\:@", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePathsPunctuation ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: void;
                            try {
                                        decodedInput = undefined;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Paths.Punctuation", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePathsPunctuation"], void>;
                            try {
                                input = (bindings?.showcasePathsPunctuation?.input ? bindings.showcasePathsPunctuation.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePathsPunctuation"], void>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Punctuation", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePathsPunctuation(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePathsPunctuation(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePathsPunctuation"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePathsPunctuation?.output ? bindings.showcasePathsPunctuation.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePathsPunctuation"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Punctuation", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Paths.Punctuation", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePathsPunctuation(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Paths.Punctuation", "output", failure));
                        }
                    });
    }
    if (handler_showcasePathsPunctuationEncoded) {
                    const sendPublicError_showcasePathsPunctuationEncoded = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/fn\\(x\\)\\+;", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePathsPunctuationEncoded ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: void;
                            try {
                                        decodedInput = undefined;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Paths.PunctuationEncoded", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePathsPunctuationEncoded"], void>;
                            try {
                                input = (bindings?.showcasePathsPunctuationEncoded?.input ? bindings.showcasePathsPunctuationEncoded.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePathsPunctuationEncoded"], void>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.PunctuationEncoded", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePathsPunctuationEncoded(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePathsPunctuationEncoded(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePathsPunctuationEncoded"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePathsPunctuationEncoded?.output ? bindings.showcasePathsPunctuationEncoded.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePathsPunctuationEncoded"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.PunctuationEncoded", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Paths.PunctuationEncoded", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePathsPunctuationEncoded(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Paths.PunctuationEncoded", "output", failure));
                        }
                    });
    }
    if (handler_showcasePathsReserved) {
                    const sendPublicError_showcasePathsReserved = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/%2F%3F%23%25%5C", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePathsReserved ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: void;
                            try {
                                        decodedInput = undefined;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Paths.Reserved", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePathsReserved"], void>;
                            try {
                                input = (bindings?.showcasePathsReserved?.input ? bindings.showcasePathsReserved.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePathsReserved"], void>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Reserved", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePathsReserved(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePathsReserved(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePathsReserved"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePathsReserved?.output ? bindings.showcasePathsReserved.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePathsReserved"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Reserved", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Paths.Reserved", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePathsReserved(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Paths.Reserved", "output", failure));
                        }
                    });
    }
    if (handler_showcasePathsQuoted) {
                    const sendPublicError_showcasePathsQuoted = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/%22%3C%3E%5B%5C%5D%5E%60%7C%7Bx%7D", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePathsQuoted ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: void;
                            try {
                                        decodedInput = undefined;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Paths.Quoted", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePathsQuoted"], void>;
                            try {
                                input = (bindings?.showcasePathsQuoted?.input ? bindings.showcasePathsQuoted.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePathsQuoted"], void>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Quoted", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePathsQuoted(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePathsQuoted(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePathsQuoted"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePathsQuoted?.output ? bindings.showcasePathsQuoted.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePathsQuoted"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Quoted", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Paths.Quoted", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePathsQuoted(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Paths.Quoted", "output", failure));
                        }
                    });
    }
    if (handler_showcasePathsPercent) {
                    const sendPublicError_showcasePathsPercent = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/100%25", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePathsPercent ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: void;
                            try {
                                        decodedInput = undefined;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Paths.Percent", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePathsPercent"], void>;
                            try {
                                input = (bindings?.showcasePathsPercent?.input ? bindings.showcasePathsPercent.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePathsPercent"], void>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Percent", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePathsPercent(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePathsPercent(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePathsPercent"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePathsPercent?.output ? bindings.showcasePathsPercent.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePathsPercent"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Percent", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Paths.Percent", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePathsPercent(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Paths.Percent", "output", failure));
                        }
                    });
    }
    if (handler_showcasePathsBatch) {
                    const sendPublicError_showcasePathsBatch = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/items\\:batch", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePathsBatch ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: void;
                            try {
                                        decodedInput = undefined;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Paths.Batch", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePathsBatch"], void>;
                            try {
                                input = (bindings?.showcasePathsBatch?.input ? bindings.showcasePathsBatch.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePathsBatch"], void>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Batch", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePathsBatch(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePathsBatch(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePathsBatch"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePathsBatch?.output ? bindings.showcasePathsBatch.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePathsBatch"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Batch", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Paths.Batch", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePathsBatch(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Paths.Batch", "output", failure));
                        }
                    });
    }
    if (handler_showcasePathsUpper) {
                    const sendPublicError_showcasePathsUpper = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/CASE", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePathsUpper ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: void;
                            try {
                                        decodedInput = undefined;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Paths.Upper", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePathsUpper"], void>;
                            try {
                                input = (bindings?.showcasePathsUpper?.input ? bindings.showcasePathsUpper.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePathsUpper"], void>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Upper", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePathsUpper(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePathsUpper(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePathsUpper"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePathsUpper?.output ? bindings.showcasePathsUpper.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePathsUpper"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Upper", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Paths.Upper", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePathsUpper(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Paths.Upper", "output", failure));
                        }
                    });
    }
    if (handler_showcasePathsLower) {
                    const sendPublicError_showcasePathsLower = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/showcase/paths/case", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcasePathsLower ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: void;
                            try {
                                        decodedInput = undefined;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Paths.Lower", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcasePathsLower"], void>;
                            try {
                                input = (bindings?.showcasePathsLower?.input ? bindings.showcasePathsLower.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcasePathsLower"], void>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Lower", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcasePathsLower(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcasePathsLower(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcasePathsLower"], Models.RouteEcho>;
                                                    try {
                                                        publicOutput = (bindings?.showcasePathsLower?.output ? bindings.showcasePathsLower.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcasePathsLower"], Models.RouteEcho>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Paths.Lower", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeRouteEcho(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Paths.Lower", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcasePathsLower(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Paths.Lower", "output", failure));
                        }
                    });
    }
    if (handler_showcaseTransportUploadMultipart && multipartAdapter_showcaseTransportUploadMultipart) {
                    const sendPublicError_showcaseTransportUploadMultipart = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/showcase/uploads/multipart", ...generatedGuardedMiddleware([...(options?.integration?.secured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseTransportUploadMultipart ?? []), generatedRequestContextMiddleware(options?.integration?.secured), generatedUploadLimit(bodyLimits.upload), ...multipartAdapter_showcaseTransportUploadMultipart.middleware]), async (request: Request, response: Response, next: NextFunction) => {
                                        let multipartParts: ReadonlyMap<string, readonly GeneratedMultipartAdapterPart<Multipart["showcaseTransportUploadMultipart"]>[]>;
                                    try {
                                        multipartParts = await multipartAdapter_showcaseTransportUploadMultipart.read(request, response);
                                    } catch (error) {
                                        next(generatedThrownError(error));
                                        return;
                                    }
                                    if (response.headersSent || response.writableEnded) {
                                        return;
                                    }
                            let decodedInput: ShowcaseTransportUploadMultipartInput<Multipart>;
                            try {
                                        const raw_compress = readRequestParameter(request, "query", "compress");
                                    const parsed_compress = parseParameterBoolean(raw_compress, "compress", false);
                                    const raw_apiKey = readRequestParameter(request, "header", "Authorization");
                                    const parsed_apiKey = parseParameterString(raw_apiKey, "Authorization", true);
                                    const body = {
                                        parts: generatedLimitedMultipartParts(multipartParts, { "attachments": 2 }),
                                        required: {
                                                                    "file": generatedRequiredMultipartPart(multipartParts, "file"),
                                                                    "metadata": generatedRequiredMultipartPart(multipartParts, "metadata")
                                        }
                                    } as GeneratedMultipartBody<GeneratedMultipartAdapterPart<Multipart["showcaseTransportUploadMultipart"]>, "file" | "metadata">;
                                    decodedInput = {
                                        compress: parsed_compress,
                                        apiKey: parsed_apiKey,
                                        body,
                                    } as ShowcaseTransportUploadMultipartInput<Multipart>;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Transport.UploadMultipart", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseTransportUploadMultipart"], ShowcaseTransportUploadMultipartInput<Multipart>>;
                            try {
                                input = (bindings?.showcaseTransportUploadMultipart?.input ? bindings.showcaseTransportUploadMultipart.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseTransportUploadMultipart"], ShowcaseTransportUploadMultipartInput<Multipart>>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Transport.UploadMultipart", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseTransportUploadMultipart(input, generatedRequestContext<GeneratedHandlerContext<Integration, "secured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200, 201]);
                                                        if (sendPublicError_showcaseTransportUploadMultipart(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseTransportUploadMultipart"], Models.UploadReceipt>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseTransportUploadMultipart?.output ? bindings.showcaseTransportUploadMultipart.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseTransportUploadMultipart"], Models.UploadReceipt>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Transport.UploadMultipart", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeUploadReceipt(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Transport.UploadMultipart", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseTransportUploadMultipart(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Transport.UploadMultipart", "output", failure));
                        }
                    });
    }
    if (handler_showcaseTransportUploadFile) {
                    const sendPublicError_showcaseTransportUploadFile = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/showcase/uploads/file", ...generatedGuardedMiddleware([...(options?.integration?.secured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseTransportUploadFile ?? []), generatedRequestContextMiddleware(options?.integration?.secured), options?.rawBodyParser ?? express.raw({ type: () => true, limit: bodyLimits.upload })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseTransportUploadFileInput;
                            try {
                                        const raw_apiKey = readRequestParameter(request, "header", "Authorization");
                                    const parsed_apiKey = parseParameterString(raw_apiKey, "Authorization", true);
                                    if (!(request.body instanceof Uint8Array)) {
                                        throw new Error("Invalid raw request body");
                                    }
                                    const body = request.body;
                                    decodedInput = {
                                        apiKey: parsed_apiKey,
                                        body,
                                    } as ShowcaseTransportUploadFileInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Transport.UploadFile", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseTransportUploadFile"], ShowcaseTransportUploadFileInput>;
                            try {
                                input = (bindings?.showcaseTransportUploadFile?.input ? bindings.showcaseTransportUploadFile.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseTransportUploadFile"], ShowcaseTransportUploadFileInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Transport.UploadFile", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseTransportUploadFile(input, generatedRequestContext<GeneratedHandlerContext<Integration, "secured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200, 201]);
                                                        if (sendPublicError_showcaseTransportUploadFile(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseTransportUploadFile"], Models.UploadReceipt>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseTransportUploadFile?.output ? bindings.showcaseTransportUploadFile.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseTransportUploadFile"], Models.UploadReceipt>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Transport.UploadFile", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeUploadReceipt(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Transport.UploadFile", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseTransportUploadFile(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Transport.UploadFile", "output", failure));
                        }
                    });
    }
    if (handler_showcaseTransportUploadBinary) {
                    const sendPublicError_showcaseTransportUploadBinary = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/showcase/uploads/binary", ...generatedGuardedMiddleware([...(options?.integration?.secured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseTransportUploadBinary ?? []), generatedRequestContextMiddleware(options?.integration?.secured), options?.rawBodyParser ?? express.raw({ type: "application/octet-stream", limit: bodyLimits.upload })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseTransportUploadBinaryInput;
                            try {
                                        const raw_contentMd5 = readRequestParameter(request, "header", "Content-MD5");
                                    const parsed_contentMd5 = parseParameterString(raw_contentMd5, "Content-MD5", false);
                                    const raw_apiKey = readRequestParameter(request, "header", "Authorization");
                                    const parsed_apiKey = parseParameterString(raw_apiKey, "Authorization", true);
                                    if (!(request.body instanceof Uint8Array)) {
                                        throw new Error("Invalid raw request body");
                                    }
                                    const body = request.body;
                                    decodedInput = {
                                        contentMd5: parsed_contentMd5,
                                        apiKey: parsed_apiKey,
                                        body,
                                    } as ShowcaseTransportUploadBinaryInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Transport.UploadBinary", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseTransportUploadBinary"], ShowcaseTransportUploadBinaryInput>;
                            try {
                                input = (bindings?.showcaseTransportUploadBinary?.input ? bindings.showcaseTransportUploadBinary.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseTransportUploadBinary"], ShowcaseTransportUploadBinaryInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Transport.UploadBinary", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseTransportUploadBinary(input, generatedRequestContext<GeneratedHandlerContext<Integration, "secured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200, 202]);
                                                        if (sendPublicError_showcaseTransportUploadBinary(output, response)) { return; }
                                                    if (!(output.value instanceof Uint8Array)) {
                                                        throw new Error("Invalid raw response body");
                                                    }

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    const contentType = output.headers["Content-Type"] ?? output.headers["content-type"] ?? "application/zip";
                                                    response.status(output.status).type(contentType).send(output.value);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Transport.UploadBinary", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseTransportUploadBinary(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Transport.UploadBinary", "output", failure));
                        }
                    });
    }
    if (handler_showcaseTransportUploadImage) {
                    const sendPublicError_showcaseTransportUploadImage = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/showcase/uploads/image", ...generatedGuardedMiddleware([...(options?.integration?.secured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseTransportUploadImage ?? []), generatedRequestContextMiddleware(options?.integration?.secured), options?.rawBodyParser ?? express.raw({ type: "image/*", limit: bodyLimits.upload })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseTransportUploadImageInput;
                            try {
                                        const raw_apiKey = readRequestParameter(request, "header", "Authorization");
                                    const parsed_apiKey = parseParameterString(raw_apiKey, "Authorization", true);
                                    if (!(request.body instanceof Uint8Array)) {
                                        throw new Error("Invalid raw request body");
                                    }
                                    const body = request.body;
                                    decodedInput = {
                                        apiKey: parsed_apiKey,
                                        body,
                                    } as ShowcaseTransportUploadImageInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Transport.UploadImage", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseTransportUploadImage"], ShowcaseTransportUploadImageInput>;
                            try {
                                input = (bindings?.showcaseTransportUploadImage?.input ? bindings.showcaseTransportUploadImage.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseTransportUploadImage"], ShowcaseTransportUploadImageInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Transport.UploadImage", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseTransportUploadImage(input, generatedRequestContext<GeneratedHandlerContext<Integration, "secured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200, 201]);
                                                        if (sendPublicError_showcaseTransportUploadImage(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseTransportUploadImage"], Models.UploadReceipt>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseTransportUploadImage?.output ? bindings.showcaseTransportUploadImage.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseTransportUploadImage"], Models.UploadReceipt>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Transport.UploadImage", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeUploadReceipt(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Transport.UploadImage", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseTransportUploadImage(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Transport.UploadImage", "output", failure));
                        }
                    });
    }
    if (handler_v1CatalogProductsListCategories) {
                    const sendPublicError_v1CatalogProductsListCategories = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/api/v1/categories", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.v1CatalogProductsListCategories ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: void;
                            try {
                                        decodedInput = undefined;
                            } catch (error) {
                                next(new GeneratedValidationError("V1Catalog.Products.ListCategories", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["v1CatalogProductsListCategories"], void>;
                            try {
                                input = (bindings?.v1CatalogProductsListCategories?.input ? bindings.v1CatalogProductsListCategories.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["v1CatalogProductsListCategories"], void>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("V1Catalog.Products.ListCategories", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_v1CatalogProductsListCategories(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_v1CatalogProductsListCategories(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["v1CatalogProductsListCategories"], Models.ProductCategory[]>;
                                                    try {
                                                        publicOutput = (bindings?.v1CatalogProductsListCategories?.output ? bindings.v1CatalogProductsListCategories.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["v1CatalogProductsListCategories"], Models.ProductCategory[]>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("V1Catalog.Products.ListCategories", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = generatedSchema2().parse(publicOutput.map((item) => Models.encodeUnvalidated_ProductCategory(item)));
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("V1Catalog.Products.ListCategories", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_v1CatalogProductsListCategories(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("V1Catalog.Products.ListCategories", "output", failure));
                        }
                    });
    }
    if (handler_v2CatalogProductsListCategories) {
                    const sendPublicError_v2CatalogProductsListCategories = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/api/v2/categories", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.v2CatalogProductsListCategories ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: void;
                            try {
                                        decodedInput = undefined;
                            } catch (error) {
                                next(new GeneratedValidationError("V2Catalog.Products.ListCategories", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["v2CatalogProductsListCategories"], void>;
                            try {
                                input = (bindings?.v2CatalogProductsListCategories?.input ? bindings.v2CatalogProductsListCategories.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["v2CatalogProductsListCategories"], void>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("V2Catalog.Products.ListCategories", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_v2CatalogProductsListCategories(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_v2CatalogProductsListCategories(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["v2CatalogProductsListCategories"], Models.ProductCategory[]>;
                                                    try {
                                                        publicOutput = (bindings?.v2CatalogProductsListCategories?.output ? bindings.v2CatalogProductsListCategories.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["v2CatalogProductsListCategories"], Models.ProductCategory[]>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("V2Catalog.Products.ListCategories", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = generatedSchema2().parse(publicOutput.map((item) => Models.encodeUnvalidated_ProductCategory(item)));
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("V2Catalog.Products.ListCategories", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_v2CatalogProductsListCategories(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("V2Catalog.Products.ListCategories", "output", failure));
                        }
                    });
    }
    if (handler_futureProfilesRawReceipts) {
                    const sendPublicError_futureProfilesRawReceipts = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/receipts/raw", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.futureProfilesRawReceipts ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured), options?.rawBodyParser ?? express.raw({ type: "multipart/form-data", limit: bodyLimits.upload })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: Uint8Array;
                            try {
                                        if (!(request.body instanceof Uint8Array)) {
                                        throw new Error("Invalid raw request body");
                                    }
                                    decodedInput = request.body;
                            } catch (error) {
                                next(new GeneratedValidationError("Future.Profiles.RawReceipts", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["futureProfilesRawReceipts"], Uint8Array>;
                            try {
                                input = (bindings?.futureProfilesRawReceipts?.input ? bindings.futureProfilesRawReceipts.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["futureProfilesRawReceipts"], Uint8Array>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Profiles.RawReceipts", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_futureProfilesRawReceipts(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_futureProfilesRawReceipts(output, response)) { return; }
                                                    if (!(output.value instanceof Uint8Array)) {
                                                        throw new Error("Invalid raw response body");
                                                    }

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    const contentType = output.headers["Content-Type"] ?? output.headers["content-type"] ?? "multipart/form-data";
                                                    response.status(output.status).type(contentType).send(output.value);
                                } catch (error) {
                                    next(new GeneratedValidationError("Future.Profiles.RawReceipts", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_futureProfilesRawReceipts(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Future.Profiles.RawReceipts", "output", failure));
                        }
                    });
    }
    if (handler_futureBodiesDrawing) {
                    const sendPublicError_futureBodiesDrawing = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/bodies/drawing", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.futureBodiesDrawing ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: Models.Drawing;
                            try {
                                        decodedInput = Models.decodeDrawing(parseJsonBody(request.body));
                            } catch (error) {
                                next(new GeneratedValidationError("Future.Bodies.Drawing", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["futureBodiesDrawing"], Models.Drawing>;
                            try {
                                input = (bindings?.futureBodiesDrawing?.input ? bindings.futureBodiesDrawing.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["futureBodiesDrawing"], Models.Drawing>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Bodies.Drawing", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_futureBodiesDrawing(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_futureBodiesDrawing(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["futureBodiesDrawing"], Models.Drawing>;
                                                    try {
                                                        publicOutput = (bindings?.futureBodiesDrawing?.output ? bindings.futureBodiesDrawing.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["futureBodiesDrawing"], Models.Drawing>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Bodies.Drawing", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeDrawing(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Future.Bodies.Drawing", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_futureBodiesDrawing(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Future.Bodies.Drawing", "output", failure));
                        }
                    });
    }
    if (handler_futureBodiesMatrix) {
                    const sendPublicError_futureBodiesMatrix = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/bodies/matrix", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.futureBodiesMatrix ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: Models.PrimitiveMatrix;
                            try {
                                        decodedInput = Models.decodePrimitiveMatrix(parseJsonBody(request.body));
                            } catch (error) {
                                next(new GeneratedValidationError("Future.Bodies.Matrix", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["futureBodiesMatrix"], Models.PrimitiveMatrix>;
                            try {
                                input = (bindings?.futureBodiesMatrix?.input ? bindings.futureBodiesMatrix.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["futureBodiesMatrix"], Models.PrimitiveMatrix>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Bodies.Matrix", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_futureBodiesMatrix(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_futureBodiesMatrix(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["futureBodiesMatrix"], Models.PrimitiveMatrix>;
                                                    try {
                                                        publicOutput = (bindings?.futureBodiesMatrix?.output ? bindings.futureBodiesMatrix.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["futureBodiesMatrix"], Models.PrimitiveMatrix>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Bodies.Matrix", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodePrimitiveMatrix(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Future.Bodies.Matrix", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_futureBodiesMatrix(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Future.Bodies.Matrix", "output", failure));
                        }
                    });
    }
    if (handler_futureBodiesNotification) {
                    const sendPublicError_futureBodiesNotification = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/bodies/notification", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.futureBodiesNotification ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: Models.NotificationEnvelope;
                            try {
                                        decodedInput = Models.decodeNotificationEnvelope(parseJsonBody(request.body));
                            } catch (error) {
                                next(new GeneratedValidationError("Future.Bodies.Notification", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["futureBodiesNotification"], Models.NotificationEnvelope>;
                            try {
                                input = (bindings?.futureBodiesNotification?.input ? bindings.futureBodiesNotification.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["futureBodiesNotification"], Models.NotificationEnvelope>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Bodies.Notification", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_futureBodiesNotification(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_futureBodiesNotification(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["futureBodiesNotification"], Models.NotificationEnvelope>;
                                                    try {
                                                        publicOutput = (bindings?.futureBodiesNotification?.output ? bindings.futureBodiesNotification.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["futureBodiesNotification"], Models.NotificationEnvelope>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Bodies.Notification", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeNotificationEnvelope(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Future.Bodies.Notification", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_futureBodiesNotification(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Future.Bodies.Notification", "output", failure));
                        }
                    });
    }
    if (handler_futureBodiesNames) {
                    const sendPublicError_futureBodiesNames = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/bodies/names", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.futureBodiesNames ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: Models.PagedResults<Models.LocalizedNamedObject>;
                            try {
                                        decodedInput = (() => { const pagedResultsObject = generatedSchema3().parse(parseJsonBody(request.body)) as { results: unknown[]; next?: string | null; count?: number | null }; return { results: pagedResultsObject.results.map((item) => Models.decodeValidated_LocalizedNamedObject(item)), next: pagedResultsObject.next, count: pagedResultsObject.count }; })();
                            } catch (error) {
                                next(new GeneratedValidationError("Future.Bodies.Names", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["futureBodiesNames"], Models.PagedResults<Models.LocalizedNamedObject>>;
                            try {
                                input = (bindings?.futureBodiesNames?.input ? bindings.futureBodiesNames.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["futureBodiesNames"], Models.PagedResults<Models.LocalizedNamedObject>>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Bodies.Names", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_futureBodiesNames(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_futureBodiesNames(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["futureBodiesNames"], Models.PagedResults<Models.LocalizedNamedObject>>;
                                                    try {
                                                        publicOutput = (bindings?.futureBodiesNames?.output ? bindings.futureBodiesNames.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["futureBodiesNames"], Models.PagedResults<Models.LocalizedNamedObject>>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Bodies.Names", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = generatedSchema3().parse({ results: publicOutput.results.map((item) => Models.encodeUnvalidated_LocalizedNamedObject(item)), next: publicOutput.next, count: publicOutput.count });
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Future.Bodies.Names", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_futureBodiesNames(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Future.Bodies.Names", "output", failure));
                        }
                    });
    }
    if (handler_futureBodiesOddNames) {
                    const sendPublicError_futureBodiesOddNames = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/bodies/oddNames", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.futureBodiesOddNames ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: Models.Null;
                            try {
                                        decodedInput = Models.decodeNull(parseJsonBody(request.body));
                            } catch (error) {
                                next(new GeneratedValidationError("Future.Bodies.OddNames", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["futureBodiesOddNames"], Models.Null>;
                            try {
                                input = (bindings?.futureBodiesOddNames?.input ? bindings.futureBodiesOddNames.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["futureBodiesOddNames"], Models.Null>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Bodies.OddNames", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_futureBodiesOddNames(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_futureBodiesOddNames(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["futureBodiesOddNames"], Models.Null>;
                                                    try {
                                                        publicOutput = (bindings?.futureBodiesOddNames?.output ? bindings.futureBodiesOddNames.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["futureBodiesOddNames"], Models.Null>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Bodies.OddNames", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeNull(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Future.Bodies.OddNames", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_futureBodiesOddNames(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Future.Bodies.OddNames", "output", failure));
                        }
                    });
    }
    if (handler_showcaseTransportDeleteWithBody) {
                    const sendPublicError_showcaseTransportDeleteWithBody = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.delete("/showcase/uploads", ...generatedGuardedMiddleware([...(options?.integration?.secured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseTransportDeleteWithBody ?? []), generatedRequestContextMiddleware(options?.integration?.secured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: ShowcaseTransportDeleteWithBodyInput;
                            try {
                                        const raw_apiKey = readRequestParameter(request, "header", "Authorization");
                                    const parsed_apiKey = parseParameterString(raw_apiKey, "Authorization", true);
                                    const body = Models.decodeDeleteReceiptRequest(parseJsonBody(request.body));
                                    decodedInput = {
                                        apiKey: parsed_apiKey,
                                        body,
                                    } as ShowcaseTransportDeleteWithBodyInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Transport.DeleteWithBody", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseTransportDeleteWithBody"], ShowcaseTransportDeleteWithBodyInput>;
                            try {
                                input = (bindings?.showcaseTransportDeleteWithBody?.input ? bindings.showcaseTransportDeleteWithBody.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseTransportDeleteWithBody"], ShowcaseTransportDeleteWithBodyInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Transport.DeleteWithBody", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseTransportDeleteWithBody(input, generatedRequestContext<GeneratedHandlerContext<Integration, "secured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200, 202]);
                                                        if (sendPublicError_showcaseTransportDeleteWithBody(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseTransportDeleteWithBody"], Models.UploadReceipt>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseTransportDeleteWithBody?.output ? bindings.showcaseTransportDeleteWithBody.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseTransportDeleteWithBody"], Models.UploadReceipt>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Transport.DeleteWithBody", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeUploadReceipt(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Transport.DeleteWithBody", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseTransportDeleteWithBody(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Transport.DeleteWithBody", "output", failure));
                        }
                    });
    }
    if (handler_showcaseNotesEchoNotes) {
                    const sendPublicError_showcaseNotesEchoNotes = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/showcase/notes", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseNotesEchoNotes ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: Models.NotePair;
                            try {
                                        decodedInput = Models.decodeNotePair(parseJsonBody(request.body));
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Notes.EchoNotes", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseNotesEchoNotes"], Models.NotePair>;
                            try {
                                input = (bindings?.showcaseNotesEchoNotes?.input ? bindings.showcaseNotesEchoNotes.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseNotesEchoNotes"], Models.NotePair>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Notes.EchoNotes", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseNotesEchoNotes(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseNotesEchoNotes(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseNotesEchoNotes"], Models.NotePair>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseNotesEchoNotes?.output ? bindings.showcaseNotesEchoNotes.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseNotesEchoNotes"], Models.NotePair>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Notes.EchoNotes", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeNotePair(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Notes.EchoNotes", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseNotesEchoNotes(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Notes.EchoNotes", "output", failure));
                        }
                    });
    }
    if (handler_showcaseAgreementsCreateAgreement) {
                    const sendPublicError_showcaseAgreementsCreateAgreement = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/showcase/agreements", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseAgreementsCreateAgreement ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: Models.Agreement;
                            try {
                                        decodedInput = Models.decodeAgreement(parseJsonBody(request.body));
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Agreements.CreateAgreement", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseAgreementsCreateAgreement"], Models.Agreement>;
                            try {
                                input = (bindings?.showcaseAgreementsCreateAgreement?.input ? bindings.showcaseAgreementsCreateAgreement.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseAgreementsCreateAgreement"], Models.Agreement>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Agreements.CreateAgreement", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseAgreementsCreateAgreement(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseAgreementsCreateAgreement(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseAgreementsCreateAgreement"], Models.Agreement>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseAgreementsCreateAgreement?.output ? bindings.showcaseAgreementsCreateAgreement.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseAgreementsCreateAgreement"], Models.Agreement>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Agreements.CreateAgreement", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeAgreement(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Agreements.CreateAgreement", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseAgreementsCreateAgreement(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Agreements.CreateAgreement", "output", failure));
                        }
                    });
    }
    if (handler_showcaseAgreementsReplaceAgreements) {
                    const sendPublicError_showcaseAgreementsReplaceAgreements = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.put("/showcase/agreements", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.showcaseAgreementsReplaceAgreements ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: Models.Agreement[];
                            try {
                                        decodedInput = (parseJsonBody(request.body) as unknown[]).map((item) => Models.decodeAgreement(item));
                            } catch (error) {
                                next(new GeneratedValidationError("Showcase.Agreements.ReplaceAgreements", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["showcaseAgreementsReplaceAgreements"], Models.Agreement[]>;
                            try {
                                input = (bindings?.showcaseAgreementsReplaceAgreements?.input ? bindings.showcaseAgreementsReplaceAgreements.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["showcaseAgreementsReplaceAgreements"], Models.Agreement[]>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Agreements.ReplaceAgreements", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_showcaseAgreementsReplaceAgreements(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_showcaseAgreementsReplaceAgreements(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["showcaseAgreementsReplaceAgreements"], Models.Agreement[]>;
                                                    try {
                                                        publicOutput = (bindings?.showcaseAgreementsReplaceAgreements?.output ? bindings.showcaseAgreementsReplaceAgreements.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["showcaseAgreementsReplaceAgreements"], Models.Agreement[]>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Showcase.Agreements.ReplaceAgreements", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = generatedSchema4().parse(publicOutput.map((item) => Models.encodeUnvalidated_Agreement(item)));
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Showcase.Agreements.ReplaceAgreements", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_showcaseAgreementsReplaceAgreements(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Showcase.Agreements.ReplaceAgreements", "output", failure));
                        }
                    });
    }
    if (handler_futureProfilesUploadProfilePhoto && multipartAdapter_futureProfilesUploadProfilePhoto) {
                    const sendPublicError_futureProfilesUploadProfilePhoto = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/profiles/:profile_id/photo", ...generatedGuardedMiddleware([...(options?.integration?.secured?.middleware ?? []), ...(options?.operationMiddleware?.futureProfilesUploadProfilePhoto ?? []), generatedRequestContextMiddleware(options?.integration?.secured), generatedUploadLimit(bodyLimits.upload), ...multipartAdapter_futureProfilesUploadProfilePhoto.middleware]), async (request: Request, response: Response, next: NextFunction) => {
                                        let multipartParts: ReadonlyMap<string, readonly GeneratedMultipartAdapterPart<Multipart["futureProfilesUploadProfilePhoto"]>[]>;
                                    try {
                                        multipartParts = await multipartAdapter_futureProfilesUploadProfilePhoto.read(request, response);
                                    } catch (error) {
                                        next(generatedThrownError(error));
                                        return;
                                    }
                                    if (response.headersSent || response.writableEnded) {
                                        return;
                                    }
                            let decodedInput: FutureProfilesUploadProfilePhotoInput<Multipart>;
                            try {
                                        const raw_profileId = readRequestParameter(request, "path", "profile_id");
                                    const parsed_profileId = parseParameterString(raw_profileId, "profile_id", true);
                                    const raw_apiKey = readRequestParameter(request, "header", "Authorization");
                                    const parsed_apiKey = parseParameterString(raw_apiKey, "Authorization", true);
                                    const body = {
                                        parts: multipartParts,
                                        required: {
                                                                    "file": generatedRequiredMultipartPart(multipartParts, "file"),
                                                                    "metadata": generatedRequiredMultipartPart(multipartParts, "metadata")
                                        }
                                    } as GeneratedMultipartBody<GeneratedMultipartAdapterPart<Multipart["futureProfilesUploadProfilePhoto"]>, "file" | "metadata">;
                                    decodedInput = {
                                        profileId: parsed_profileId,
                                        apiKey: parsed_apiKey,
                                        body,
                                    } as FutureProfilesUploadProfilePhotoInput<Multipart>;
                            } catch (error) {
                                next(new GeneratedValidationError("Future.Profiles.UploadProfilePhoto", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["futureProfilesUploadProfilePhoto"], FutureProfilesUploadProfilePhotoInput<Multipart>>;
                            try {
                                input = (bindings?.futureProfilesUploadProfilePhoto?.input ? bindings.futureProfilesUploadProfilePhoto.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["futureProfilesUploadProfilePhoto"], FutureProfilesUploadProfilePhotoInput<Multipart>>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Profiles.UploadProfilePhoto", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_futureProfilesUploadProfilePhoto(input, generatedRequestContext<GeneratedHandlerContext<Integration, "secured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 201);
                                    validateGeneratedResponseStatus(output.status, [201]);
                                                        if (sendPublicError_futureProfilesUploadProfilePhoto(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["futureProfilesUploadProfilePhoto"], Models.PhotoReceipt>;
                                                    try {
                                                        publicOutput = (bindings?.futureProfilesUploadProfilePhoto?.output ? bindings.futureProfilesUploadProfilePhoto.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["futureProfilesUploadProfilePhoto"], Models.PhotoReceipt>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Profiles.UploadProfilePhoto", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodePhotoReceipt(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Future.Profiles.UploadProfilePhoto", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_futureProfilesUploadProfilePhoto(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Future.Profiles.UploadProfilePhoto", "output", failure));
                        }
                    });
    }
    if (handler_futureProfilesProcessLedger) {
                    const sendPublicError_futureProfilesProcessLedger = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/profiles/:profile_id/ledger", ...generatedGuardedMiddleware([...(options?.integration?.secured?.middleware ?? []), ...(options?.operationMiddleware?.futureProfilesProcessLedger ?? []), generatedRequestContextMiddleware(options?.integration?.secured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: FutureProfilesProcessLedgerInput;
                            try {
                                        const raw_profileId = readRequestParameter(request, "path", "profile_id");
                                    const parsed_profileId = parseParameterString(raw_profileId, "profile_id", true);
                                    const raw_apiKey = readRequestParameter(request, "header", "Authorization");
                                    const parsed_apiKey = parseParameterString(raw_apiKey, "Authorization", true);
                                    const body = Models.decodeLedgerBatch(parseJsonBody(request.body));
                                    decodedInput = {
                                        profileId: parsed_profileId,
                                        apiKey: parsed_apiKey,
                                        body,
                                    } as FutureProfilesProcessLedgerInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Future.Profiles.ProcessLedger", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["futureProfilesProcessLedger"], FutureProfilesProcessLedgerInput>;
                            try {
                                input = (bindings?.futureProfilesProcessLedger?.input ? bindings.futureProfilesProcessLedger.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["futureProfilesProcessLedger"], FutureProfilesProcessLedgerInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Profiles.ProcessLedger", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_futureProfilesProcessLedger(input, generatedRequestContext<GeneratedHandlerContext<Integration, "secured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_futureProfilesProcessLedger(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["futureProfilesProcessLedger"], Models.LedgerBatch>;
                                                    try {
                                                        publicOutput = (bindings?.futureProfilesProcessLedger?.output ? bindings.futureProfilesProcessLedger.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["futureProfilesProcessLedger"], Models.LedgerBatch>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Profiles.ProcessLedger", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeLedgerBatch(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Future.Profiles.ProcessLedger", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_futureProfilesProcessLedger(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Future.Profiles.ProcessLedger", "output", failure));
                        }
                    });
    }
    if (handler_futureProfilesGetProfile) {
                    const sendPublicError_futureProfilesGetProfile = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/profiles/:profile_id", ...generatedGuardedMiddleware([...(options?.integration?.secured?.middleware ?? []), ...(options?.operationMiddleware?.futureProfilesGetProfile ?? []), generatedRequestContextMiddleware(options?.integration?.secured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: FutureProfilesGetProfileInput;
                            try {
                                        const raw_profileId = readRequestParameter(request, "path", "profile_id");
                                    const parsed_profileId = parseParameterString(raw_profileId, "profile_id", true);
                                    const raw_fields = readRequestParameter(request, "query", "fields");
                                    const parsed_fields = parseParameterArray(raw_fields, "fields", false)?.map((item) => parseParameterString(item, "fields", true));
                                    const raw_apiKey = readRequestParameter(request, "header", "Authorization");
                                    const parsed_apiKey = parseParameterString(raw_apiKey, "Authorization", true);

                                    decodedInput = {
                                        profileId: parsed_profileId,
                                        fields: parsed_fields,
                                        apiKey: parsed_apiKey,
                                    } as FutureProfilesGetProfileInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Future.Profiles.GetProfile", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["futureProfilesGetProfile"], FutureProfilesGetProfileInput>;
                            try {
                                input = (bindings?.futureProfilesGetProfile?.input ? bindings.futureProfilesGetProfile.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["futureProfilesGetProfile"], FutureProfilesGetProfileInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Profiles.GetProfile", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_futureProfilesGetProfile(input, generatedRequestContext<GeneratedHandlerContext<Integration, "secured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_futureProfilesGetProfile(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["futureProfilesGetProfile"], Models.Profile>;
                                                    try {
                                                        publicOutput = (bindings?.futureProfilesGetProfile?.output ? bindings.futureProfilesGetProfile.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["futureProfilesGetProfile"], Models.Profile>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Profiles.GetProfile", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeProfile(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Future.Profiles.GetProfile", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_futureProfilesGetProfile(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Future.Profiles.GetProfile", "output", failure));
                        }
                    });
    }
    if (handler_futureProfilesPatchProfile) {
                    const sendPublicError_futureProfilesPatchProfile = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.patch("/profiles/:profile_id", ...generatedGuardedMiddleware([...(options?.integration?.secured?.middleware ?? []), ...(options?.operationMiddleware?.futureProfilesPatchProfile ?? []), generatedRequestContextMiddleware(options?.integration?.secured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: FutureProfilesPatchProfileInput;
                            try {
                                        const raw_profileId = readRequestParameter(request, "path", "profile_id");
                                    const parsed_profileId = parseParameterString(raw_profileId, "profile_id", true);
                                    const raw_idempotencyKey = readRequestParameter(request, "header", "Idempotency-Key");
                                    const parsed_idempotencyKey = parseParameterString(raw_idempotencyKey, "Idempotency-Key", true);
                                    const raw_apiKey = readRequestParameter(request, "header", "Authorization");
                                    const parsed_apiKey = parseParameterString(raw_apiKey, "Authorization", true);
                                    const body = Models.decodeProfilePatch(parseJsonBody(request.body));
                                    decodedInput = {
                                        profileId: parsed_profileId,
                                        idempotencyKey: parsed_idempotencyKey,
                                        apiKey: parsed_apiKey,
                                        body,
                                    } as FutureProfilesPatchProfileInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Future.Profiles.PatchProfile", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["futureProfilesPatchProfile"], FutureProfilesPatchProfileInput>;
                            try {
                                input = (bindings?.futureProfilesPatchProfile?.input ? bindings.futureProfilesPatchProfile.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["futureProfilesPatchProfile"], FutureProfilesPatchProfileInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Profiles.PatchProfile", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_futureProfilesPatchProfile(input, generatedRequestContext<GeneratedHandlerContext<Integration, "secured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_futureProfilesPatchProfile(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["futureProfilesPatchProfile"], Models.ProfilePatch>;
                                                    try {
                                                        publicOutput = (bindings?.futureProfilesPatchProfile?.output ? bindings.futureProfilesPatchProfile.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["futureProfilesPatchProfile"], Models.ProfilePatch>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Future.Profiles.PatchProfile", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeProfilePatch(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Future.Profiles.PatchProfile", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_futureProfilesPatchProfile(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Future.Profiles.PatchProfile", "output", failure));
                        }
                    });
    }
    if (handler_adminUserUpdate) {
                    const sendPublicError_adminUserUpdate = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.put("/user/:user_id", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.adminUserUpdate ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: AdminUserUpdateInput;
                            try {
                                        const raw_userId = readRequestParameter(request, "path", "user_id");
                                    const parsed_userId = parseParameterBigInt(raw_userId, "user_id", true, -9223372036854775808n, 9223372036854775807n);
                                    const body = Models.decodeUser(parseJsonBody(request.body));
                                    decodedInput = {
                                        userId: parsed_userId,
                                        body,
                                    } as AdminUserUpdateInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Admin.User.Update", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["adminUserUpdate"], AdminUserUpdateInput>;
                            try {
                                input = (bindings?.adminUserUpdate?.input ? bindings.adminUserUpdate.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["adminUserUpdate"], AdminUserUpdateInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.User.Update", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_adminUserUpdate(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_adminUserUpdate(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["adminUserUpdate"], Models.IdUser>;
                                                    try {
                                                        publicOutput = (bindings?.adminUserUpdate?.output ? bindings.adminUserUpdate.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["adminUserUpdate"], Models.IdUser>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.User.Update", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeIdUser(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Admin.User.Update", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_adminUserUpdate(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Admin.User.Update", "output", failure));
                        }
                    });
    }
    if (handler_adminUserPatch) {
                    const sendPublicError_adminUserPatch = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.patch("/user/:user_id", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.adminUserPatch ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: AdminUserPatchInput;
                            try {
                                        const raw_userId = readRequestParameter(request, "path", "user_id");
                                    const parsed_userId = parseParameterBigInt(raw_userId, "user_id", true, -9223372036854775808n, 9223372036854775807n);
                                    const body = Models.decodePatchedUser(parseJsonBody(request.body));
                                    decodedInput = {
                                        userId: parsed_userId,
                                        body,
                                    } as AdminUserPatchInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Admin.User.Patch", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["adminUserPatch"], AdminUserPatchInput>;
                            try {
                                input = (bindings?.adminUserPatch?.input ? bindings.adminUserPatch.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["adminUserPatch"], AdminUserPatchInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.User.Patch", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_adminUserPatch(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_adminUserPatch(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["adminUserPatch"], Models.IdUser>;
                                                    try {
                                                        publicOutput = (bindings?.adminUserPatch?.output ? bindings.adminUserPatch.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["adminUserPatch"], Models.IdUser>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.User.Patch", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeIdUser(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Admin.User.Patch", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_adminUserPatch(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Admin.User.Patch", "output", failure));
                        }
                    });
    }
    if (handler_adminUserDelete) {
                    const sendPublicError_adminUserDelete = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.delete("/user/:user_id", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.adminUserDelete ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: AdminUserDeleteInput;
                            try {
                                        const raw_userId = readRequestParameter(request, "path", "user_id");
                                    const parsed_userId = parseParameterBigInt(raw_userId, "user_id", true, -9223372036854775808n, 9223372036854775807n);

                                    decodedInput = {
                                        userId: parsed_userId,
                                    } as AdminUserDeleteInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Admin.User.Delete", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["adminUserDelete"], AdminUserDeleteInput>;
                            try {
                                input = (bindings?.adminUserDelete?.input ? bindings.adminUserDelete.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["adminUserDelete"], AdminUserDeleteInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.User.Delete", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_adminUserDelete(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200, 204, 205]);
                                                        if (sendPublicError_adminUserDelete(output, response)) { return; }
                                                    if (output.value !== undefined) {
                                                        throw new Error("Bodyless response cannot include a response value");
                                                    }

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    response.status(output.status).end();
                                } catch (error) {
                                    next(new GeneratedValidationError("Admin.User.Delete", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_adminUserDelete(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Admin.User.Delete", "output", failure));
                        }
                    });
    }
    if (handler_adminUserGet) {
                    const sendPublicError_adminUserGet = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/user/:user_id", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.adminUserGet ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: AdminUserGetInput;
                            try {
                                        const raw_userId = readRequestParameter(request, "path", "user_id");
                                    const parsed_userId = parseParameterBigInt(raw_userId, "user_id", true, -9223372036854775808n, 9223372036854775807n);

                                    decodedInput = {
                                        userId: parsed_userId,
                                    } as AdminUserGetInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Admin.User.Get", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["adminUserGet"], AdminUserGetInput>;
                            try {
                                input = (bindings?.adminUserGet?.input ? bindings.adminUserGet.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["adminUserGet"], AdminUserGetInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.User.Get", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_adminUserGet(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_adminUserGet(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["adminUserGet"], Models.IdentifiedUser>;
                                                    try {
                                                        publicOutput = (bindings?.adminUserGet?.output ? bindings.adminUserGet.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["adminUserGet"], Models.IdentifiedUser>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.User.Get", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeIdentifiedUser(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Admin.User.Get", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_adminUserGet(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Admin.User.Get", "output", failure));
                        }
                    });
    }
    if (handler_adminConsentPatch) {
                    const sendPublicError_adminConsentPatch = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.patch("/consent/:consent_id", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.adminConsentPatch ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: AdminConsentPatchInput;
                            try {
                                        const raw_consentId = readRequestParameter(request, "path", "consent_id");
                                    const parsed_consentId = parseParameterString(raw_consentId, "consent_id", true);
                                    const body = Models.decodePatchedConsent(parseJsonBody(request.body));
                                    decodedInput = {
                                        consentId: parsed_consentId,
                                        body,
                                    } as AdminConsentPatchInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Admin.Consent.Patch", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["adminConsentPatch"], AdminConsentPatchInput>;
                            try {
                                input = (bindings?.adminConsentPatch?.input ? bindings.adminConsentPatch.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["adminConsentPatch"], AdminConsentPatchInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.Consent.Patch", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_adminConsentPatch(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_adminConsentPatch(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["adminConsentPatch"], Models.IdConsent>;
                                                    try {
                                                        publicOutput = (bindings?.adminConsentPatch?.output ? bindings.adminConsentPatch.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["adminConsentPatch"], Models.IdConsent>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.Consent.Patch", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeIdConsent(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Admin.Consent.Patch", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_adminConsentPatch(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Admin.Consent.Patch", "output", failure));
                        }
                    });
    }
    if (handler_adminConsentGet) {
                    const sendPublicError_adminConsentGet = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/consent/:consent_id", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.adminConsentGet ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: AdminConsentGetInput;
                            try {
                                        const raw_consentId = readRequestParameter(request, "path", "consent_id");
                                    const parsed_consentId = parseParameterString(raw_consentId, "consent_id", true);

                                    decodedInput = {
                                        consentId: parsed_consentId,
                                    } as AdminConsentGetInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Admin.Consent.Get", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["adminConsentGet"], AdminConsentGetInput>;
                            try {
                                input = (bindings?.adminConsentGet?.input ? bindings.adminConsentGet.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["adminConsentGet"], AdminConsentGetInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.Consent.Get", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_adminConsentGet(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_adminConsentGet(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["adminConsentGet"], Models.IdentifiedConsent>;
                                                    try {
                                                        publicOutput = (bindings?.adminConsentGet?.output ? bindings.adminConsentGet.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["adminConsentGet"], Models.IdentifiedConsent>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.Consent.Get", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeIdentifiedConsent(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Admin.Consent.Get", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_adminConsentGet(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Admin.Consent.Get", "output", failure));
                        }
                    });
    }
    if (handler_adminUserCreate) {
                    const sendPublicError_adminUserCreate = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/user", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.adminUserCreate ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: Models.User;
                            try {
                                        decodedInput = Models.decodeUser(parseJsonBody(request.body));
                            } catch (error) {
                                next(new GeneratedValidationError("Admin.User.Create", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["adminUserCreate"], Models.User>;
                            try {
                                input = (bindings?.adminUserCreate?.input ? bindings.adminUserCreate.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["adminUserCreate"], Models.User>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.User.Create", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_adminUserCreate(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200, 201]);
                                                        if (sendPublicError_adminUserCreate(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["adminUserCreate"], Models.IdUser>;
                                                    try {
                                                        publicOutput = (bindings?.adminUserCreate?.output ? bindings.adminUserCreate.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["adminUserCreate"], Models.IdUser>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.User.Create", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeIdUser(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Admin.User.Create", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_adminUserCreate(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Admin.User.Create", "output", failure));
                        }
                    });
    }
    if (handler_adminUserList) {
                    const sendPublicError_adminUserList = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.get("/user", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.adminUserList ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured)]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: AdminUserListInput;
                            try {
                                        const raw_text = readRequestParameter(request, "query", "text");
                                    const parsed_text = parseParameterString(raw_text, "text", false);

                                    decodedInput = {
                                        text: parsed_text,
                                    } as AdminUserListInput;
                            } catch (error) {
                                next(new GeneratedValidationError("Admin.User.List", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["adminUserList"], AdminUserListInput>;
                            try {
                                input = (bindings?.adminUserList?.input ? bindings.adminUserList.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["adminUserList"], AdminUserListInput>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.User.List", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_adminUserList(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200]);
                                                        if (sendPublicError_adminUserList(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["adminUserList"], Models.PagedResults<Models.IdentifiedUser>>;
                                                    try {
                                                        publicOutput = (bindings?.adminUserList?.output ? bindings.adminUserList.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["adminUserList"], Models.PagedResults<Models.IdentifiedUser>>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.User.List", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = generatedSchema5().parse({ results: publicOutput.results.map((item) => Models.encodeUnvalidated_IdentifiedUser(item)), next: publicOutput.next, count: publicOutput.count });
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Admin.User.List", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_adminUserList(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Admin.User.List", "output", failure));
                        }
                    });
    }
    if (handler_adminConsentCreate) {
                    const sendPublicError_adminConsentCreate = (_output: GeneratedResponse<unknown>, _response: Response): boolean => {

                        return false;
                    };

                        router.post("/consent", ...generatedGuardedMiddleware([...(options?.integration?.unsecured?.middleware ?? []), ...(options?.operationMiddleware?.adminConsentCreate ?? []), generatedRequestContextMiddleware(options?.integration?.unsecured), options?.jsonBodyParser ?? express.raw({ type: "application/json", limit: bodyLimits.json })]), async (request: Request, response: Response, next: NextFunction) => {

                            let decodedInput: Models.Consent;
                            try {
                                        decodedInput = Models.decodeConsent(parseJsonBody(request.body));
                            } catch (error) {
                                next(new GeneratedValidationError("Admin.Consent.Create", "input", error));
                                return;
                            }

                            let input: GeneratedHandlerInput<Bindings["adminConsentCreate"], Models.Consent>;
                            try {
                                input = (bindings?.adminConsentCreate?.input ? bindings.adminConsentCreate.input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["adminConsentCreate"], Models.Consent>;
                            } catch (error) {
                                next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.Consent.Create", "input", error) : generatedThrownError(error));
                                return;
                            }


                            try {
                                const handlerOutput = await handler_adminConsentCreate(input, generatedRequestContext<GeneratedHandlerContext<Integration, "unsecured">>(request));
                                try {
                                    const output = normalizeGeneratedResponse(handlerOutput, 200);
                                    validateGeneratedResponseStatus(output.status, [200, 201]);
                                                        if (sendPublicError_adminConsentCreate(output, response)) { return; }
                                                    let publicOutput: GeneratedWireOutput<Bindings["adminConsentCreate"], Models.IdConsent>;
                                                    try {
                                                        publicOutput = (bindings?.adminConsentCreate?.output ? bindings.adminConsentCreate.output.parse(output.value) : output.value) as GeneratedWireOutput<Bindings["adminConsentCreate"], Models.IdConsent>;
                                                    } catch (error) {
                                                        next(error instanceof z.ZodError ? new GeneratedValidationError("Admin.Consent.Create", "output", error) : generatedThrownError(error));
                                                        return;
                                                    }
                                                    const body = Models.encodeIdConsent(publicOutput);
                                                    const responseBody = stringifyJsonResponse(body);

                                                    setGeneratedResponseHeaders(response, output.headers);
                                                    if (!generatedResponseHasBody(output.status)) {
                                                        response.status(output.status).end();
                                                        return;
                                                    }
                                                    response.status(output.status).type("application/json").send(responseBody);
                                } catch (error) {
                                    next(new GeneratedValidationError("Admin.Consent.Create", "output", error));
                                }
                            } catch (error) {
                                next(generatedThrownError(error));
                            }
                        }, async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
                        if (response.headersSent || response.writableEnded) {
                            next(error);
                            return;
                        }
                        if (error instanceof GeneratedValidationError && error.phase === "output") {
                            next(error);
                            return;
                        }
                        if (!options?.mapError) {
                            next(error);
                            return;
                        }
                        try {
                            const mapped = await options.mapError(error);
                            if (!mapped) {
                                if (isGeneratedBodyTooLarge(error)) {
                                    next(error);
                                    return;
                                }
                                throw new Error("Unmapped operation error");
                            }
                            const output = generatedResponse(false ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                            if (!sendPublicError_adminConsentCreate(output, response)) {
                                throw new Error("Undeclared public error status");
                            }
                        } catch (failure) {
                            next(new GeneratedValidationError("Admin.Consent.Create", "output", failure));
                        }
                    });
    }
    if (handler_showcaseWebSocketsChat) { router.get("/showcase/rooms/:room_id/chat", generatedUpgradeRequired); }
    app.use((request, response, next) => {
        const target = request.url;
        request.url = generatedRequestTarget(target);
        router(request, response, (error?: unknown) => {
            request.url = target;
            next(error);
        });
    });
}

/** Leaves every request that is not a handshake to the routes after a message channel. */
const generatedHandshakeFilter: RequestHandler = (request, _response, next) => {
    if (isGeneratedHandshake(request)) {
        next();
    } else {
        next("route");
    }
};

const generatedUpgradeRequired: RequestHandler = (_request, response) => {
    response.status(426).set({ Connection: "Upgrade", Upgrade: "websocket" }).end();
};

function generatedRequestContextMiddleware(policy: GeneratedRequestPolicy | undefined): RequestHandler {
    return async (request, response, next) => {
        const context = policy ? await policy.context(request, response) : undefined;
        if (response.headersSent || response.writableEnded) {
            return;
        }
        generatedRequestContexts.set(request, context);
        next();
    };
}

function generatedRequestContext<Context>(request: Request): Context {
    return generatedRequestContexts.get(request) as Context;
}

const generatedRequestContexts = new WeakMap<Request, unknown>();

/** Makes everything `middleware` throws or rejects with end the request with an error. */
function generatedGuardedMiddleware(middleware: readonly RequestHandler[]): RequestHandler[] {
    return middleware.map((handler) => async (request, response, next) => {
        try {
            await handler(request, response, next);
        } catch (error) {
            next(generatedThrownError(error));
        }
    });
}

/**
 * The error to pass to `next` for a thrown value. Express continues with the request on an empty value, and skips the
 * route on `"route"` and `"router"`, so those become an `Error` with the thrown value as its `cause`.
 */
function generatedThrownError(error: unknown): unknown {
    return !error || error === "route" || error === "router"
        ? new Error("The request failed without an error", { cause: error })
        : error;
}

function generatedLimitedMultipartParts<Part>(
    parts: ReadonlyMap<string, readonly Part[]>,
    maxParts: Readonly<Record<string, number>>
): ReadonlyMap<string, readonly Part[]> {
    for (const [name, maximum] of Object.entries(maxParts)) {
        if ((parts.get(name)?.length ?? 0) > maximum) {
            throw new Error(`Too many multipart parts: ${name}`);
        }
    }
    return parts;
}

function generatedRequiredMultipartPart<Part>(parts: ReadonlyMap<string, readonly Part[]>, name: string): readonly [Part, ...Part[]] {
    const values = parts.get(name);
    if (!values || values.length === 0) {
        throw new Error(`Missing multipart part: ${name}`);
    }
    return values as readonly [Part, ...Part[]];
}
