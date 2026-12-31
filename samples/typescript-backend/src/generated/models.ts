// Generated code. Do not edit. Generator: TypeScriptBackendGenerator.

import { z } from "zod";
import {
    decodeValidBase64,
    dictionaryEntries,
    isValidBase64,
    isValidCalendarDate,
    isValidISODate,
    isValidLocalTime,
    isValidURL,
    isValidUUID,
    lazySchema,
    parseDouble,
    parseInteger,
    parseNarrowInteger,
    serializeDate,
    serializeURL,
    uint8ArrayToBase64
} from "./runtime.js";

export interface PagedResults<T> {
    results: T[];
    next?: string | null | undefined;
    count?: number | null | undefined;
}

export function PagedResultsWireSchema<T extends z.ZodTypeAny>(itemSchema: T) {
    return z.object({
        results: z.array(itemSchema),
        next: z.string().nullable().optional(),
        count: z.union([z.number(), z.bigint()])
            .transform((value) => Number(value))
            .refine((value) => Number.isSafeInteger(value) && value >= 0)
            .nullable()
            .optional()
    });
}

export interface ProductCategory {
    id: string;
    name: string;
}

export const ProductCategoryWireSchema = lazySchema(() => z.object({
    "id": z.string(),
    "name": z.string(),
}));

export function decodeProductCategory(value: unknown): ProductCategory {
    return decodeValidated_ProductCategory(ProductCategoryWireSchema().parse(value));
}

/** Decodes a value that `ProductCategoryWireSchema` has already parsed. */
export function decodeValidated_ProductCategory(value: unknown): ProductCategory {
    const object = value as Record<string, unknown>;
    return {
        id: object["id"] as string,
        name: object["name"] as string,
    };
}

export function encodeProductCategory(value: ProductCategory): unknown {
    return ProductCategoryWireSchema().parse(encodeUnvalidated_ProductCategory(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `ProductCategoryWireSchema`. */
export function encodeUnvalidated_ProductCategory(value: ProductCategory): Record<string, unknown> {
    return {
        "id": value.id,
        "name": value.name,
    };
}

export interface Profile {
    id: string;
    firstName: string;
    biography?: string | null | undefined;
    createdAt: Date;
}

export const ProfileWireSchema = lazySchema(() => z.object({
    "id": z.string().refine((value) => isValidUUID(value)),
    "first_name": z.string(),
    "biography": z.string().nullable().optional(),
    "created_at": z.string().refine((value) => isValidISODate(value)),
}));

export function decodeProfile(value: unknown): Profile {
    return decodeValidated_Profile(ProfileWireSchema().parse(value));
}

/** Decodes a value that `ProfileWireSchema` has already parsed. */
export function decodeValidated_Profile(value: unknown): Profile {
    const object = value as Record<string, unknown>;
    return {
        id: object["id"] as string,
        firstName: object["first_name"] as string,
        biography: (object["biography"] == null ? object["biography"] : object["biography"] as string),
        createdAt: new Date(object["created_at"] as string),
    };
}

export function encodeProfile(value: Profile): unknown {
    return ProfileWireSchema().parse(encodeUnvalidated_Profile(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `ProfileWireSchema`. */
export function encodeUnvalidated_Profile(value: Profile): Record<string, unknown> {
    return {
        "id": value.id,
        "first_name": value.firstName,
        "biography": (value.biography == null ? value.biography : value.biography),
        "created_at": serializeDate(value.createdAt),
    };
}

export interface ProfilePatch {
    firstName?: { state: "unmodified" } | { state: "modified"; value: string | null } | undefined;
    biography?: { state: "unmodified" } | { state: "modified"; value: string | null } | undefined;
}

export const ProfilePatchWireSchema = lazySchema(() => z.object({
    "first_name": z.string().nullable().optional(),
    "biography": z.string().nullable().optional(),
}));

export function decodeProfilePatch(value: unknown): ProfilePatch {
    return decodeValidated_ProfilePatch(ProfilePatchWireSchema().parse(value));
}

/** Decodes a value that `ProfilePatchWireSchema` has already parsed. */
export function decodeValidated_ProfilePatch(value: unknown): ProfilePatch {
    const object = value as Record<string, unknown>;
    return {
        firstName: (object["first_name"] === undefined ? undefined : (() => { const patchValue = object["first_name"]; return { state: "modified", value: patchValue == null ? null : patchValue as string }; })()),
        biography: (object["biography"] === undefined ? undefined : (() => { const patchValue = object["biography"]; return { state: "modified", value: patchValue == null ? null : patchValue as string }; })()),
    };
}

export function encodeProfilePatch(value: ProfilePatch): unknown {
    return ProfilePatchWireSchema().parse(encodeUnvalidated_ProfilePatch(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `ProfilePatchWireSchema`. */
export function encodeUnvalidated_ProfilePatch(value: ProfilePatch): Record<string, unknown> {
    return {
        "first_name": (value.firstName === undefined || String(value.firstName.state) === "unmodified" ? undefined : (value.firstName.state === "unmodified" ? undefined : value.firstName.value == null ? null : value.firstName.value)),
        "biography": (value.biography === undefined || String(value.biography.state) === "unmodified" ? undefined : (value.biography.state === "unmodified" ? undefined : value.biography.value == null ? null : value.biography.value)),
    };
}

export interface PhotoReceipt {
    profileId: string;
    byteCount: number;
}

export const PhotoReceiptWireSchema = lazySchema(() => z.object({
    "profile_id": z.string().refine((value) => isValidUUID(value)),
    "byte_count": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)),
}));

export function decodePhotoReceipt(value: unknown): PhotoReceipt {
    return decodeValidated_PhotoReceipt(PhotoReceiptWireSchema().parse(value));
}

/** Decodes a value that `PhotoReceiptWireSchema` has already parsed. */
export function decodeValidated_PhotoReceipt(value: unknown): PhotoReceipt {
    const object = value as Record<string, unknown>;
    return {
        profileId: object["profile_id"] as string,
        byteCount: object["byte_count"] as number,
    };
}

export function encodePhotoReceipt(value: PhotoReceipt): unknown {
    return PhotoReceiptWireSchema().parse(encodeUnvalidated_PhotoReceipt(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `PhotoReceiptWireSchema`. */
export function encodeUnvalidated_PhotoReceipt(value: PhotoReceipt): Record<string, unknown> {
    return {
        "profile_id": value.profileId,
        "byte_count": value.byteCount,
    };
}

export interface LedgerBatch {
    entries: LedgerEntry[];
    totals: Record<string, bigint>;
}

export const LedgerBatchWireSchema = lazySchema(() => z.object({
    "entries": z.array(LedgerEntryWireSchema()),
    "totals": z.record(z.string(), z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, 0n, 18446744073709551615n))),
}));

export function decodeLedgerBatch(value: unknown): LedgerBatch {
    return decodeValidated_LedgerBatch(LedgerBatchWireSchema().parse(value));
}

/** Decodes a value that `LedgerBatchWireSchema` has already parsed. */
export function decodeValidated_LedgerBatch(value: unknown): LedgerBatch {
    const object = value as Record<string, unknown>;
    return {
        entries: (object["entries"] as unknown[]).map((item) => decodeValidated_LedgerEntry(item)),
        totals: Object.fromEntries(Object.entries(object["totals"] as Record<string, unknown>).map(([key, item]) => [key, item as bigint])) as Record<string, bigint>,
    };
}

export function encodeLedgerBatch(value: LedgerBatch): unknown {
    return LedgerBatchWireSchema().parse(encodeUnvalidated_LedgerBatch(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `LedgerBatchWireSchema`. */
export function encodeUnvalidated_LedgerBatch(value: LedgerBatch): Record<string, unknown> {
    return {
        "entries": value.entries.map((item) => encodeUnvalidated_LedgerEntry(item)),
        "totals": Object.fromEntries(dictionaryEntries(value.totals).map(([key, item]) => [key, item])),
    };
}

export interface LedgerEntry {
    entryName: string;
    amount: bigint;
    capturedAt: Date;
    evidence: Uint8Array;
}

export const LedgerEntryWireSchema = lazySchema(() => z.object({
    "entry_name": z.string(),
    "amount": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n)),
    "captured_at": z.string().refine((value) => isValidISODate(value)),
    "evidence": z.string().refine((value) => isValidBase64(value)),
}));

export function decodeLedgerEntry(value: unknown): LedgerEntry {
    return decodeValidated_LedgerEntry(LedgerEntryWireSchema().parse(value));
}

/** Decodes a value that `LedgerEntryWireSchema` has already parsed. */
export function decodeValidated_LedgerEntry(value: unknown): LedgerEntry {
    const object = value as Record<string, unknown>;
    return {
        entryName: object["entry_name"] as string,
        amount: object["amount"] as bigint,
        capturedAt: new Date(object["captured_at"] as string),
        evidence: decodeValidBase64(object["evidence"] as string),
    };
}

export function encodeLedgerEntry(value: LedgerEntry): unknown {
    return LedgerEntryWireSchema().parse(encodeUnvalidated_LedgerEntry(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `LedgerEntryWireSchema`. */
export function encodeUnvalidated_LedgerEntry(value: LedgerEntry): Record<string, unknown> {
    return {
        "entry_name": value.entryName,
        "amount": value.amount,
        "captured_at": serializeDate(value.capturedAt),
        "evidence": uint8ArrayToBase64(value.evidence),
    };
}

export interface Circle {
    radius: number;
}

export const CircleWireSchema = lazySchema(() => z.object({
    "radius": z.union([z.number(), z.bigint()]).transform((value) => parseDouble(value)),
}));

export function decodeCircle(value: unknown): Circle {
    return decodeValidated_Circle(CircleWireSchema().parse(value));
}

/** Decodes a value that `CircleWireSchema` has already parsed. */
export function decodeValidated_Circle(value: unknown): Circle {
    const object = value as Record<string, unknown>;
    return {
        radius: object["radius"] as number,
    };
}

export function encodeCircle(value: Circle): unknown {
    return CircleWireSchema().parse(encodeUnvalidated_Circle(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `CircleWireSchema`. */
export function encodeUnvalidated_Circle(value: Circle): Record<string, unknown> {
    return {
        "radius": value.radius,
    };
}

export interface Polygon {
    sides: number;
    name?: string | null | undefined;
}

export const PolygonWireSchema = lazySchema(() => z.object({
    "sides": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, 0n, 255n)),
    "name": z.string().nullable().optional(),
}));

export function decodePolygon(value: unknown): Polygon {
    return decodeValidated_Polygon(PolygonWireSchema().parse(value));
}

/** Decodes a value that `PolygonWireSchema` has already parsed. */
export function decodeValidated_Polygon(value: unknown): Polygon {
    const object = value as Record<string, unknown>;
    return {
        sides: object["sides"] as number,
        name: (object["name"] == null ? object["name"] : object["name"] as string),
    };
}

export function encodePolygon(value: Polygon): unknown {
    return PolygonWireSchema().parse(encodeUnvalidated_Polygon(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `PolygonWireSchema`. */
export function encodeUnvalidated_Polygon(value: Polygon): Record<string, unknown> {
    return {
        "sides": value.sides,
        "name": (value.name == null ? value.name : value.name),
    };
}

export type Drawing =
    | { objectType: "circle"; payload: Circle;
color: string;
layer?: number | undefined; }
    | { objectType: "polygon"; payload: Polygon;
color: string;
layer?: number | undefined; };

export const DrawingWireSchema = lazySchema(() => z.discriminatedUnion("shape", [
    z.object({
        "shape": z.literal("circle"),
        "color": z.string(),
        "layer": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)).optional(),
    }).passthrough(),
    z.object({
        "shape": z.literal("polygon"),
        "color": z.string(),
        "layer": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)).optional(),
    }).passthrough()
]));

export function decodeDrawing(value: unknown): Drawing {
    const object = DrawingWireSchema().parse(value) as Record<string, unknown>;
    const objectType = object["shape"];
    switch (objectType) {
    case "circle":
        return {
            objectType: "circle",
            payload: decodeCircle(value),
            color: object["color"] as string,
            layer: (object["layer"] === undefined ? undefined : object["layer"] as number),
        };
    case "polygon":
        return {
            objectType: "polygon",
            payload: decodePolygon(value),
            color: object["color"] as string,
            layer: (object["layer"] === undefined ? undefined : object["layer"] as number),
        };
        default:
            throw new Error(`Unknown Drawing discriminator: ${String(objectType)}`);
    }
}

export function encodeDrawing(value: Drawing): unknown {
    const output: Record<string, unknown> = {};
    switch (value.objectType) {
    case "circle":
        output["shape"] = value.objectType;
        output["color"] = value.color;
        if (value.layer !== undefined) { output["layer"] = value.layer; }
        Object.assign(output, CircleWireSchema().parse(encodeUnvalidated_Circle(value.payload)));
        return DrawingWireSchema().parse(output);
    case "polygon":
        output["shape"] = value.objectType;
        output["color"] = value.color;
        if (value.layer !== undefined) { output["layer"] = value.layer; }
        Object.assign(output, PolygonWireSchema().parse(encodeUnvalidated_Polygon(value.payload)));
        return DrawingWireSchema().parse(output);
    }
}

export interface Null {
    value0: number;
    value1: number;
    value2: number;
    value3: number;
    value4: number;
    value5: number;
    value6: number;
    value7: number;
    value8: number;
}

export const NullWireSchema = lazySchema(() => z.object({
    "1.0": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)),
    "1e3": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)),
    "0x1F": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)),
    "Null": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)),
    "yes": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)),
    "2024-01-01": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)),
    "~": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)),
    "a: b #c": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)),
    "é": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)),
}));

export function decodeNull(value: unknown): Null {
    return decodeValidated_Null(NullWireSchema().parse(value));
}

/** Decodes a value that `NullWireSchema` has already parsed. */
export function decodeValidated_Null(value: unknown): Null {
    const object = value as Record<string, unknown>;
    return {
        value0: object["1.0"] as number,
        value1: object["1e3"] as number,
        value2: object["0x1F"] as number,
        value3: object["Null"] as number,
        value4: object["yes"] as number,
        value5: object["2024-01-01"] as number,
        value6: object["~"] as number,
        value7: object["a: b #c"] as number,
        value8: object["é"] as number,
    };
}

export function encodeNull(value: Null): unknown {
    return NullWireSchema().parse(encodeUnvalidated_Null(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `NullWireSchema`. */
export function encodeUnvalidated_Null(value: Null): Record<string, unknown> {
    return {
        "1.0": value.value0,
        "1e3": value.value1,
        "0x1F": value.value2,
        "Null": value.value3,
        "yes": value.value4,
        "2024-01-01": value.value5,
        "~": value.value6,
        "a: b #c": value.value7,
        "é": value.value8,
    };
}

export interface PrimitiveMatrix {
    uuid: string;
    title: string;
    count: bigint;
    largeCount: bigint;
    mediumCount: number;
    smallCount: number;
    tinyCount: number;
    unsignedCount: bigint;
    unsignedLargeCount: bigint;
    unsignedMediumCount: number;
    unsignedSmallCount: number;
    unsignedTinyCount: number;
    ratio: number;
    enabled: boolean;
    createdAt: Date;
    businessDate: string;
    businessTime: string;
    callbackUrl?: URL | null | undefined;
    payload: Uint8Array;
    metadata: Record<string, string | null>;
    aliases: string[];
    steps: bigint[];
    visibility: SampleVisibility;
    score: SampleScore;
    audit: AuditStamp;
    related: NamedObject[];
    externalWindow: unknown;
    archived: boolean;
}

export const PrimitiveMatrixWireSchema = lazySchema(() => z.object({
    "uuid": z.string().refine((value) => isValidUUID(value)),
    "title": z.string(),
    "count": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n)),
    "large_count": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n)),
    "medium_count": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)),
    "small_count": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -32768n, 32767n)),
    "tiny_count": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -128n, 127n)),
    "unsigned_count": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, 0n, 18446744073709551615n)),
    "unsigned_large_count": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, 0n, 18446744073709551615n)),
    "unsigned_medium_count": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, 0n, 4294967295n)),
    "unsigned_small_count": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, 0n, 65535n)),
    "unsigned_tiny_count": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, 0n, 255n)),
    "ratio": z.union([z.number(), z.bigint()]).transform((value) => parseDouble(value)),
    "enabled": z.boolean(),
    "created_at": z.string().refine((value) => isValidISODate(value)),
    "business_date": z.string().refine((value) => isValidCalendarDate(value)),
    "business_time": z.string().refine((value) => isValidLocalTime(value)),
    "callback_url": z.string().refine((value) => isValidURL(value)).nullable().optional(),
    "payload": z.string().refine((value) => isValidBase64(value)),
    "metadata": z.record(z.string(), z.string().nullable()),
    "aliases": z.array(z.string()),
    "steps": z.array(z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n))),
    "visibility": SampleVisibilityWireSchema(),
    "score": SampleScoreWireSchema(),
    "audit": AuditStampWireSchema(),
    "related": z.array(NamedObjectWireSchema()),
    "external_window": z.unknown(),
    "archived": z.boolean(),
}));

export function decodePrimitiveMatrix(value: unknown): PrimitiveMatrix {
    return decodeValidated_PrimitiveMatrix(PrimitiveMatrixWireSchema().parse(value));
}

/** Decodes a value that `PrimitiveMatrixWireSchema` has already parsed. */
export function decodeValidated_PrimitiveMatrix(value: unknown): PrimitiveMatrix {
    const object = value as Record<string, unknown>;
    return {
        uuid: object["uuid"] as string,
        title: object["title"] as string,
        count: object["count"] as bigint,
        largeCount: object["large_count"] as bigint,
        mediumCount: object["medium_count"] as number,
        smallCount: object["small_count"] as number,
        tinyCount: object["tiny_count"] as number,
        unsignedCount: object["unsigned_count"] as bigint,
        unsignedLargeCount: object["unsigned_large_count"] as bigint,
        unsignedMediumCount: object["unsigned_medium_count"] as number,
        unsignedSmallCount: object["unsigned_small_count"] as number,
        unsignedTinyCount: object["unsigned_tiny_count"] as number,
        ratio: object["ratio"] as number,
        enabled: object["enabled"] as boolean,
        createdAt: new Date(object["created_at"] as string),
        businessDate: object["business_date"] as string,
        businessTime: object["business_time"] as string,
        callbackUrl: (object["callback_url"] == null ? object["callback_url"] : new URL(object["callback_url"] as string)),
        payload: decodeValidBase64(object["payload"] as string),
        metadata: Object.fromEntries(Object.entries(object["metadata"] as Record<string, unknown>).map(([key, item]) => [key, (item == null ? item : item as string)])) as Record<string, string | null>,
        aliases: (object["aliases"] as unknown[]).map((item) => item as string),
        steps: (object["steps"] as unknown[]).map((item) => item as bigint),
        visibility: object["visibility"] as SampleVisibility,
        score: object["score"] as SampleScore,
        audit: decodeValidated_AuditStamp(object["audit"]),
        related: (object["related"] as unknown[]).map((item) => decodeValidated_NamedObject(item)),
        externalWindow: object["external_window"] as unknown,
        archived: object["archived"] as boolean,
    };
}

export function encodePrimitiveMatrix(value: PrimitiveMatrix): unknown {
    return PrimitiveMatrixWireSchema().parse(encodeUnvalidated_PrimitiveMatrix(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `PrimitiveMatrixWireSchema`. */
export function encodeUnvalidated_PrimitiveMatrix(value: PrimitiveMatrix): Record<string, unknown> {
    return {
        "uuid": value.uuid,
        "title": value.title,
        "count": value.count,
        "large_count": value.largeCount,
        "medium_count": value.mediumCount,
        "small_count": value.smallCount,
        "tiny_count": value.tinyCount,
        "unsigned_count": value.unsignedCount,
        "unsigned_large_count": value.unsignedLargeCount,
        "unsigned_medium_count": value.unsignedMediumCount,
        "unsigned_small_count": value.unsignedSmallCount,
        "unsigned_tiny_count": value.unsignedTinyCount,
        "ratio": value.ratio,
        "enabled": value.enabled,
        "created_at": serializeDate(value.createdAt),
        "business_date": value.businessDate,
        "business_time": value.businessTime,
        "callback_url": (value.callbackUrl == null ? value.callbackUrl : serializeURL(value.callbackUrl)),
        "payload": uint8ArrayToBase64(value.payload),
        "metadata": Object.fromEntries(dictionaryEntries(value.metadata).map(([key, item]) => [key, (item == null ? item : item)])),
        "aliases": value.aliases.map((item) => item),
        "steps": value.steps.map((item) => item),
        "visibility": value.visibility,
        "score": value.score,
        "audit": encodeUnvalidated_AuditStamp(value.audit),
        "related": value.related.map((item) => encodeUnvalidated_NamedObject(item)),
        "external_window": value.externalWindow,
        "archived": value.archived,
    };
}

export type SampleVisibility = "public" | "internal" | "private";

export const SampleVisibilityWireSchema = lazySchema(() => z.enum(["public", "internal", "private"]));

export function decodeSampleVisibility(value: unknown): SampleVisibility {
    return SampleVisibilityWireSchema().parse(value);
}

export function encodeSampleVisibility(value: SampleVisibility): unknown {
    return SampleVisibilityWireSchema().parse(value);
}

export type SampleScore = 10n | 50n | 100n;

export const SampleScoreWireSchema = lazySchema(() => z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n)).pipe(z.literal([10n, 50n, 100n])));

export function decodeSampleScore(value: unknown): SampleScore {
    return SampleScoreWireSchema().parse(value);
}

export function encodeSampleScore(value: SampleScore): unknown {
    return SampleScoreWireSchema().parse(value);
}

export interface AuditStamp {
    createdBy: string;
    createdAt: Date;
    updatedAt?: Date | null | undefined;
}

export const AuditStampWireSchema = lazySchema(() => z.object({
    "created_by": z.string().refine((value) => isValidUUID(value)),
    "created_at": z.string().refine((value) => isValidISODate(value)),
    "updated_at": z.string().refine((value) => isValidISODate(value)).nullable().optional(),
}));

export function decodeAuditStamp(value: unknown): AuditStamp {
    return decodeValidated_AuditStamp(AuditStampWireSchema().parse(value));
}

/** Decodes a value that `AuditStampWireSchema` has already parsed. */
export function decodeValidated_AuditStamp(value: unknown): AuditStamp {
    const object = value as Record<string, unknown>;
    return {
        createdBy: object["created_by"] as string,
        createdAt: new Date(object["created_at"] as string),
        updatedAt: (object["updated_at"] == null ? object["updated_at"] : new Date(object["updated_at"] as string)),
    };
}

export function encodeAuditStamp(value: AuditStamp): unknown {
    return AuditStampWireSchema().parse(encodeUnvalidated_AuditStamp(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `AuditStampWireSchema`. */
export function encodeUnvalidated_AuditStamp(value: AuditStamp): Record<string, unknown> {
    return {
        "created_by": value.createdBy,
        "created_at": serializeDate(value.createdAt),
        "updated_at": (value.updatedAt == null ? value.updatedAt : serializeDate(value.updatedAt)),
    };
}

export interface NamedObject {
    id: bigint;
    name: string;
}

export const NamedObjectWireSchema = lazySchema(() => z.object({
    "id": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n)),
    "name": z.string(),
}));

export function decodeNamedObject(value: unknown): NamedObject {
    return decodeValidated_NamedObject(NamedObjectWireSchema().parse(value));
}

/** Decodes a value that `NamedObjectWireSchema` has already parsed. */
export function decodeValidated_NamedObject(value: unknown): NamedObject {
    const object = value as Record<string, unknown>;
    return {
        id: object["id"] as bigint,
        name: object["name"] as string,
    };
}

export function encodeNamedObject(value: NamedObject): unknown {
    return NamedObjectWireSchema().parse(encodeUnvalidated_NamedObject(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `NamedObjectWireSchema`. */
export function encodeUnvalidated_NamedObject(value: NamedObject): Record<string, unknown> {
    return {
        "id": value.id,
        "name": value.name,
    };
}

export interface LocalizedNamedObject {
    id: bigint;
    name: unknown;
}

export const LocalizedNamedObjectWireSchema = lazySchema(() => z.object({
    "id": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n)),
    "name": z.unknown(),
}));

export function decodeLocalizedNamedObject(value: unknown): LocalizedNamedObject {
    return decodeValidated_LocalizedNamedObject(LocalizedNamedObjectWireSchema().parse(value));
}

/** Decodes a value that `LocalizedNamedObjectWireSchema` has already parsed. */
export function decodeValidated_LocalizedNamedObject(value: unknown): LocalizedNamedObject {
    const object = value as Record<string, unknown>;
    return {
        id: object["id"] as bigint,
        name: object["name"] as unknown,
    };
}

export function encodeLocalizedNamedObject(value: LocalizedNamedObject): unknown {
    return LocalizedNamedObjectWireSchema().parse(encodeUnvalidated_LocalizedNamedObject(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `LocalizedNamedObjectWireSchema`. */
export function encodeUnvalidated_LocalizedNamedObject(value: LocalizedNamedObject): Record<string, unknown> {
    return {
        "id": value.id,
        "name": value.name,
    };
}

export type NotificationEnvelope =
    | { objectType: "email"; payload: EmailNotification;
visibility: SampleVisibility;
sentAt?: Date | null | undefined; }
    | { objectType: "push"; payload: PushNotification;
visibility: SampleVisibility;
sentAt?: Date | null | undefined; };

export const NotificationEnvelopeWireSchema = lazySchema(() => z.discriminatedUnion("channel", [
    z.object({
        "channel": z.literal("email"),
        "payload": z.unknown().optional(),
        "data": z.unknown().optional(),
        "visibility": SampleVisibilityWireSchema(),
        "sent_at": z.string().refine((value) => isValidISODate(value)).nullable().optional(),
    }),
    z.object({
        "channel": z.literal("push"),
        "payload": z.unknown().optional(),
        "data": z.unknown().optional(),
        "visibility": SampleVisibilityWireSchema(),
        "sent_at": z.string().refine((value) => isValidISODate(value)).nullable().optional(),
    })
]));

export function decodeNotificationEnvelope(value: unknown): NotificationEnvelope {
    const object = NotificationEnvelopeWireSchema().parse(value) as Record<string, unknown>;
    const objectType = object["channel"];
    switch (objectType) {
    case "email":
        return {
            objectType: "email",
            payload: decodeEmailNotification((object["payload"] ?? object["data"])),
            visibility: object["visibility"] as SampleVisibility,
            sentAt: (object["sent_at"] == null ? object["sent_at"] : new Date(object["sent_at"] as string)),
        };
    case "push":
        return {
            objectType: "push",
            payload: decodePushNotification((object["payload"] ?? object["data"])),
            visibility: object["visibility"] as SampleVisibility,
            sentAt: (object["sent_at"] == null ? object["sent_at"] : new Date(object["sent_at"] as string)),
        };
        default:
            throw new Error(`Unknown NotificationEnvelope discriminator: ${String(objectType)}`);
    }
}

export function encodeNotificationEnvelope(value: NotificationEnvelope): unknown {
    const output: Record<string, unknown> = {};
    switch (value.objectType) {
    case "email":
        output["channel"] = value.objectType;
        output["visibility"] = value.visibility;
        if (value.sentAt !== undefined) { output["sent_at"] = value.sentAt === null ? null : serializeDate(value.sentAt); }
        output["payload"] = EmailNotificationWireSchema().parse(encodeUnvalidated_EmailNotification(value.payload));
        return NotificationEnvelopeWireSchema().parse(output);
    case "push":
        output["channel"] = value.objectType;
        output["visibility"] = value.visibility;
        if (value.sentAt !== undefined) { output["sent_at"] = value.sentAt === null ? null : serializeDate(value.sentAt); }
        output["payload"] = PushNotificationWireSchema().parse(encodeUnvalidated_PushNotification(value.payload));
        return NotificationEnvelopeWireSchema().parse(output);
    }
}

export interface EmailNotification {
    id: string;
    subject: string;
    body: string;
    recipients: string[];
}

export const EmailNotificationWireSchema = lazySchema(() => z.object({
    "id": z.string().refine((value) => isValidUUID(value)),
    "subject": z.string(),
    "body": z.string(),
    "recipients": z.array(z.string()),
}));

export function decodeEmailNotification(value: unknown): EmailNotification {
    return decodeValidated_EmailNotification(EmailNotificationWireSchema().parse(value));
}

/** Decodes a value that `EmailNotificationWireSchema` has already parsed. */
export function decodeValidated_EmailNotification(value: unknown): EmailNotification {
    const object = value as Record<string, unknown>;
    return {
        id: object["id"] as string,
        subject: object["subject"] as string,
        body: object["body"] as string,
        recipients: (object["recipients"] as unknown[]).map((item) => item as string),
    };
}

export function encodeEmailNotification(value: EmailNotification): unknown {
    return EmailNotificationWireSchema().parse(encodeUnvalidated_EmailNotification(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `EmailNotificationWireSchema`. */
export function encodeUnvalidated_EmailNotification(value: EmailNotification): Record<string, unknown> {
    return {
        "id": value.id,
        "subject": value.subject,
        "body": value.body,
        "recipients": value.recipients.map((item) => item),
    };
}

export interface PushNotification {
    id: string;
    title: string;
    body: string;
    customData: Record<string, string | null>;
}

export const PushNotificationWireSchema = lazySchema(() => z.object({
    "id": z.string().refine((value) => isValidUUID(value)),
    "title": z.string(),
    "body": z.string(),
    "custom_data": z.record(z.string(), z.string().nullable()),
}));

export function decodePushNotification(value: unknown): PushNotification {
    return decodeValidated_PushNotification(PushNotificationWireSchema().parse(value));
}

/** Decodes a value that `PushNotificationWireSchema` has already parsed. */
export function decodeValidated_PushNotification(value: unknown): PushNotification {
    const object = value as Record<string, unknown>;
    return {
        id: object["id"] as string,
        title: object["title"] as string,
        body: object["body"] as string,
        customData: Object.fromEntries(Object.entries(object["custom_data"] as Record<string, unknown>).map(([key, item]) => [key, (item == null ? item : item as string)])) as Record<string, string | null>,
    };
}

export function encodePushNotification(value: PushNotification): unknown {
    return PushNotificationWireSchema().parse(encodeUnvalidated_PushNotification(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `PushNotificationWireSchema`. */
export function encodeUnvalidated_PushNotification(value: PushNotification): Record<string, unknown> {
    return {
        "id": value.id,
        "title": value.title,
        "body": value.body,
        "custom_data": Object.fromEntries(dictionaryEntries(value.customData).map(([key, item]) => [key, (item == null ? item : item)])),
    };
}

export interface ReportRequest {
    query: string;
    rowLimit?: bigint | null | undefined;
}

export const ReportRequestWireSchema = lazySchema(() => z.object({
    "query": z.string(),
    "row_limit": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n)).nullable().optional(),
}));

export function decodeReportRequest(value: unknown): ReportRequest {
    return decodeValidated_ReportRequest(ReportRequestWireSchema().parse(value));
}

/** Decodes a value that `ReportRequestWireSchema` has already parsed. */
export function decodeValidated_ReportRequest(value: unknown): ReportRequest {
    const object = value as Record<string, unknown>;
    return {
        query: object["query"] as string,
        rowLimit: (object["row_limit"] == null ? object["row_limit"] : object["row_limit"] as bigint),
    };
}

export function encodeReportRequest(value: ReportRequest): unknown {
    return ReportRequestWireSchema().parse(encodeUnvalidated_ReportRequest(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `ReportRequestWireSchema`. */
export function encodeUnvalidated_ReportRequest(value: ReportRequest): Record<string, unknown> {
    return {
        "query": value.query,
        "row_limit": (value.rowLimit == null ? value.rowLimit : value.rowLimit),
    };
}

export interface ReportProgress {
    percent: number;
}

export const ReportProgressWireSchema = lazySchema(() => z.object({
    "percent": z.union([z.number(), z.bigint()]).transform((value) => parseDouble(value)),
}));

export function decodeReportProgress(value: unknown): ReportProgress {
    return decodeValidated_ReportProgress(ReportProgressWireSchema().parse(value));
}

/** Decodes a value that `ReportProgressWireSchema` has already parsed. */
export function decodeValidated_ReportProgress(value: unknown): ReportProgress {
    const object = value as Record<string, unknown>;
    return {
        percent: object["percent"] as number,
    };
}

export function encodeReportProgress(value: ReportProgress): unknown {
    return ReportProgressWireSchema().parse(encodeUnvalidated_ReportProgress(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `ReportProgressWireSchema`. */
export function encodeUnvalidated_ReportProgress(value: ReportProgress): Record<string, unknown> {
    return {
        "percent": value.percent,
    };
}

export interface ReportRow {
    index: bigint;
    value: string;
}

export const ReportRowWireSchema = lazySchema(() => z.object({
    "index": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n)),
    "value": z.string(),
}));

export function decodeReportRow(value: unknown): ReportRow {
    return decodeValidated_ReportRow(ReportRowWireSchema().parse(value));
}

/** Decodes a value that `ReportRowWireSchema` has already parsed. */
export function decodeValidated_ReportRow(value: unknown): ReportRow {
    const object = value as Record<string, unknown>;
    return {
        index: object["index"] as bigint,
        value: object["value"] as string,
    };
}

export function encodeReportRow(value: ReportRow): unknown {
    return ReportRowWireSchema().parse(encodeUnvalidated_ReportRow(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `ReportRowWireSchema`. */
export function encodeUnvalidated_ReportRow(value: ReportRow): Record<string, unknown> {
    return {
        "index": value.index,
        "value": value.value,
    };
}

export interface ReportSummary {
    rowCount: bigint;
    completedAt: Date;
}

export const ReportSummaryWireSchema = lazySchema(() => z.object({
    "row_count": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n)),
    "completed_at": z.string().refine((value) => isValidISODate(value)),
}));

export function decodeReportSummary(value: unknown): ReportSummary {
    return decodeValidated_ReportSummary(ReportSummaryWireSchema().parse(value));
}

/** Decodes a value that `ReportSummaryWireSchema` has already parsed. */
export function decodeValidated_ReportSummary(value: unknown): ReportSummary {
    const object = value as Record<string, unknown>;
    return {
        rowCount: object["row_count"] as bigint,
        completedAt: new Date(object["completed_at"] as string),
    };
}

export function encodeReportSummary(value: ReportSummary): unknown {
    return ReportSummaryWireSchema().parse(encodeUnvalidated_ReportSummary(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `ReportSummaryWireSchema`. */
export function encodeUnvalidated_ReportSummary(value: ReportSummary): Record<string, unknown> {
    return {
        "row_count": value.rowCount,
        "completed_at": serializeDate(value.completedAt),
    };
}

export interface ReportFailure {
    code: string;
    message: string;
}

export const ReportFailureWireSchema = lazySchema(() => z.object({
    "code": z.string(),
    "message": z.string(),
}));

export function decodeReportFailure(value: unknown): ReportFailure {
    return decodeValidated_ReportFailure(ReportFailureWireSchema().parse(value));
}

/** Decodes a value that `ReportFailureWireSchema` has already parsed. */
export function decodeValidated_ReportFailure(value: unknown): ReportFailure {
    const object = value as Record<string, unknown>;
    return {
        code: object["code"] as string,
        message: object["message"] as string,
    };
}

export function encodeReportFailure(value: ReportFailure): unknown {
    return ReportFailureWireSchema().parse(encodeUnvalidated_ReportFailure(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `ReportFailureWireSchema`. */
export function encodeUnvalidated_ReportFailure(value: ReportFailure): Record<string, unknown> {
    return {
        "code": value.code,
        "message": value.message,
    };
}

export interface ChatDraft {
    requestId: string;
    text: string;
}

export const ChatDraftWireSchema = lazySchema(() => z.object({
    "request_id": z.string(),
    "text": z.string(),
}));

export function decodeChatDraft(value: unknown): ChatDraft {
    return decodeValidated_ChatDraft(ChatDraftWireSchema().parse(value));
}

/** Decodes a value that `ChatDraftWireSchema` has already parsed. */
export function decodeValidated_ChatDraft(value: unknown): ChatDraft {
    const object = value as Record<string, unknown>;
    return {
        requestId: object["request_id"] as string,
        text: object["text"] as string,
    };
}

export function encodeChatDraft(value: ChatDraft): unknown {
    return ChatDraftWireSchema().parse(encodeUnvalidated_ChatDraft(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `ChatDraftWireSchema`. */
export function encodeUnvalidated_ChatDraft(value: ChatDraft): Record<string, unknown> {
    return {
        "request_id": value.requestId,
        "text": value.text,
    };
}

export interface ChatReceipt {
    requestId: string;
    messageId: string;
}

export const ChatReceiptWireSchema = lazySchema(() => z.object({
    "request_id": z.string(),
    "message_id": z.string(),
}));

export function decodeChatReceipt(value: unknown): ChatReceipt {
    return decodeValidated_ChatReceipt(ChatReceiptWireSchema().parse(value));
}

/** Decodes a value that `ChatReceiptWireSchema` has already parsed. */
export function decodeValidated_ChatReceipt(value: unknown): ChatReceipt {
    const object = value as Record<string, unknown>;
    return {
        requestId: object["request_id"] as string,
        messageId: object["message_id"] as string,
    };
}

export function encodeChatReceipt(value: ChatReceipt): unknown {
    return ChatReceiptWireSchema().parse(encodeUnvalidated_ChatReceipt(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `ChatReceiptWireSchema`. */
export function encodeUnvalidated_ChatReceipt(value: ChatReceipt): Record<string, unknown> {
    return {
        "request_id": value.requestId,
        "message_id": value.messageId,
    };
}

export interface ChatRejection {
    requestId: string;
    reason: string;
}

export const ChatRejectionWireSchema = lazySchema(() => z.object({
    "request_id": z.string(),
    "reason": z.string(),
}));

export function decodeChatRejection(value: unknown): ChatRejection {
    return decodeValidated_ChatRejection(ChatRejectionWireSchema().parse(value));
}

/** Decodes a value that `ChatRejectionWireSchema` has already parsed. */
export function decodeValidated_ChatRejection(value: unknown): ChatRejection {
    const object = value as Record<string, unknown>;
    return {
        requestId: object["request_id"] as string,
        reason: object["reason"] as string,
    };
}

export function encodeChatRejection(value: ChatRejection): unknown {
    return ChatRejectionWireSchema().parse(encodeUnvalidated_ChatRejection(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `ChatRejectionWireSchema`. */
export function encodeUnvalidated_ChatRejection(value: ChatRejection): Record<string, unknown> {
    return {
        "request_id": value.requestId,
        "reason": value.reason,
    };
}

export interface ChatMessage {
    messageId: string;
    author: string;
    text: string;
    sentAt: Date;
}

export const ChatMessageWireSchema = lazySchema(() => z.object({
    "message_id": z.string(),
    "author": z.string(),
    "text": z.string(),
    "sent_at": z.string().refine((value) => isValidISODate(value)),
}));

export function decodeChatMessage(value: unknown): ChatMessage {
    return decodeValidated_ChatMessage(ChatMessageWireSchema().parse(value));
}

/** Decodes a value that `ChatMessageWireSchema` has already parsed. */
export function decodeValidated_ChatMessage(value: unknown): ChatMessage {
    const object = value as Record<string, unknown>;
    return {
        messageId: object["message_id"] as string,
        author: object["author"] as string,
        text: object["text"] as string,
        sentAt: new Date(object["sent_at"] as string),
    };
}

export function encodeChatMessage(value: ChatMessage): unknown {
    return ChatMessageWireSchema().parse(encodeUnvalidated_ChatMessage(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `ChatMessageWireSchema`. */
export function encodeUnvalidated_ChatMessage(value: ChatMessage): Record<string, unknown> {
    return {
        "message_id": value.messageId,
        "author": value.author,
        "text": value.text,
        "sent_at": serializeDate(value.sentAt),
    };
}

export interface ChatMember {
    nickname: string;
}

export const ChatMemberWireSchema = lazySchema(() => z.object({
    "nickname": z.string(),
}));

export function decodeChatMember(value: unknown): ChatMember {
    return decodeValidated_ChatMember(ChatMemberWireSchema().parse(value));
}

/** Decodes a value that `ChatMemberWireSchema` has already parsed. */
export function decodeValidated_ChatMember(value: unknown): ChatMember {
    const object = value as Record<string, unknown>;
    return {
        nickname: object["nickname"] as string,
    };
}

export function encodeChatMember(value: ChatMember): unknown {
    return ChatMemberWireSchema().parse(encodeUnvalidated_ChatMember(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `ChatMemberWireSchema`. */
export function encodeUnvalidated_ChatMember(value: ChatMember): Record<string, unknown> {
    return {
        "nickname": value.nickname,
    };
}

export interface DateEcho {
    dates: Date[];
}

export const DateEchoWireSchema = lazySchema(() => z.object({
    "dates": z.array(z.string().refine((value) => isValidISODate(value))),
}));

export function decodeDateEcho(value: unknown): DateEcho {
    return decodeValidated_DateEcho(DateEchoWireSchema().parse(value));
}

/** Decodes a value that `DateEchoWireSchema` has already parsed. */
export function decodeValidated_DateEcho(value: unknown): DateEcho {
    const object = value as Record<string, unknown>;
    return {
        dates: (object["dates"] as unknown[]).map((item) => new Date(item as string)),
    };
}

export function encodeDateEcho(value: DateEcho): unknown {
    return DateEchoWireSchema().parse(encodeUnvalidated_DateEcho(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `DateEchoWireSchema`. */
export function encodeUnvalidated_DateEcho(value: DateEcho): Record<string, unknown> {
    return {
        "dates": value.dates.map((item) => serializeDate(item)),
    };
}

export interface ValueEcho {
    pathNumbers: bigint[];
    count: number;
    signed?: number | null | undefined;
    unsigned?: number | null | undefined;
    wide?: bigint | null | undefined;
    whole?: bigint | null | undefined;
    flag?: boolean | null | undefined;
    visibility?: SampleVisibility | null | undefined;
    text?: string | null | undefined;
    filterName?: string | null | undefined;
    numbers?: bigint[] | null | undefined;
    unsignedNumbers?: number[] | null | undefined;
    texts?: string[] | null | undefined;
    defaulted?: string[] | null | undefined;
    headerNumber?: number | null | undefined;
    headerText?: string | null | undefined;
    headerNumbers?: bigint[] | null | undefined;
    headerTexts?: string[] | null | undefined;
    cookieNumber?: number | null | undefined;
    cookieNumbers?: bigint[] | null | undefined;
}

export const ValueEchoWireSchema = lazySchema(() => z.object({
    "path_numbers": z.array(z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n))),
    "count": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)),
    "signed": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)).nullable().optional(),
    "unsigned": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, 0n, 4294967295n)).nullable().optional(),
    "wide": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, 0n, 18446744073709551615n)).nullable().optional(),
    "whole": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n)).nullable().optional(),
    "flag": z.boolean().nullable().optional(),
    "visibility": SampleVisibilityWireSchema().nullable().optional(),
    "text": z.string().nullable().optional(),
    "filter_name": z.string().nullable().optional(),
    "numbers": z.array(z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n))).nullable().optional(),
    "unsigned_numbers": z.array(z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, 0n, 4294967295n))).nullable().optional(),
    "texts": z.array(z.string()).nullable().optional(),
    "defaulted": z.array(z.string()).nullable().optional(),
    "header_number": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)).nullable().optional(),
    "header_text": z.string().nullable().optional(),
    "header_numbers": z.array(z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n))).nullable().optional(),
    "header_texts": z.array(z.string()).nullable().optional(),
    "cookie_number": z.union([z.number(), z.bigint()]).transform((value) => parseNarrowInteger(value, -2147483648n, 2147483647n)).nullable().optional(),
    "cookie_numbers": z.array(z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n))).nullable().optional(),
}));

export function decodeValueEcho(value: unknown): ValueEcho {
    return decodeValidated_ValueEcho(ValueEchoWireSchema().parse(value));
}

/** Decodes a value that `ValueEchoWireSchema` has already parsed. */
export function decodeValidated_ValueEcho(value: unknown): ValueEcho {
    const object = value as Record<string, unknown>;
    return {
        pathNumbers: (object["path_numbers"] as unknown[]).map((item) => item as bigint),
        count: object["count"] as number,
        signed: (object["signed"] == null ? object["signed"] : object["signed"] as number),
        unsigned: (object["unsigned"] == null ? object["unsigned"] : object["unsigned"] as number),
        wide: (object["wide"] == null ? object["wide"] : object["wide"] as bigint),
        whole: (object["whole"] == null ? object["whole"] : object["whole"] as bigint),
        flag: (object["flag"] == null ? object["flag"] : object["flag"] as boolean),
        visibility: (object["visibility"] == null ? object["visibility"] : object["visibility"] as SampleVisibility),
        text: (object["text"] == null ? object["text"] : object["text"] as string),
        filterName: (object["filter_name"] == null ? object["filter_name"] : object["filter_name"] as string),
        numbers: (object["numbers"] == null ? object["numbers"] : (object["numbers"] as unknown[]).map((item) => item as bigint)),
        unsignedNumbers: (object["unsigned_numbers"] == null ? object["unsigned_numbers"] : (object["unsigned_numbers"] as unknown[]).map((item) => item as number)),
        texts: (object["texts"] == null ? object["texts"] : (object["texts"] as unknown[]).map((item) => item as string)),
        defaulted: (object["defaulted"] == null ? object["defaulted"] : (object["defaulted"] as unknown[]).map((item) => item as string)),
        headerNumber: (object["header_number"] == null ? object["header_number"] : object["header_number"] as number),
        headerText: (object["header_text"] == null ? object["header_text"] : object["header_text"] as string),
        headerNumbers: (object["header_numbers"] == null ? object["header_numbers"] : (object["header_numbers"] as unknown[]).map((item) => item as bigint)),
        headerTexts: (object["header_texts"] == null ? object["header_texts"] : (object["header_texts"] as unknown[]).map((item) => item as string)),
        cookieNumber: (object["cookie_number"] == null ? object["cookie_number"] : object["cookie_number"] as number),
        cookieNumbers: (object["cookie_numbers"] == null ? object["cookie_numbers"] : (object["cookie_numbers"] as unknown[]).map((item) => item as bigint)),
    };
}

export function encodeValueEcho(value: ValueEcho): unknown {
    return ValueEchoWireSchema().parse(encodeUnvalidated_ValueEcho(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `ValueEchoWireSchema`. */
export function encodeUnvalidated_ValueEcho(value: ValueEcho): Record<string, unknown> {
    return {
        "path_numbers": value.pathNumbers.map((item) => item),
        "count": value.count,
        "signed": (value.signed == null ? value.signed : value.signed),
        "unsigned": (value.unsigned == null ? value.unsigned : value.unsigned),
        "wide": (value.wide == null ? value.wide : value.wide),
        "whole": (value.whole == null ? value.whole : value.whole),
        "flag": (value.flag == null ? value.flag : value.flag),
        "visibility": (value.visibility == null ? value.visibility : value.visibility),
        "text": (value.text == null ? value.text : value.text),
        "filter_name": (value.filterName == null ? value.filterName : value.filterName),
        "numbers": (value.numbers == null ? value.numbers : value.numbers.map((item) => item)),
        "unsigned_numbers": (value.unsignedNumbers == null ? value.unsignedNumbers : value.unsignedNumbers.map((item) => item)),
        "texts": (value.texts == null ? value.texts : value.texts.map((item) => item)),
        "defaulted": (value.defaulted == null ? value.defaulted : value.defaulted.map((item) => item)),
        "header_number": (value.headerNumber == null ? value.headerNumber : value.headerNumber),
        "header_text": (value.headerText == null ? value.headerText : value.headerText),
        "header_numbers": (value.headerNumbers == null ? value.headerNumbers : value.headerNumbers.map((item) => item)),
        "header_texts": (value.headerTexts == null ? value.headerTexts : value.headerTexts.map((item) => item)),
        "cookie_number": (value.cookieNumber == null ? value.cookieNumber : value.cookieNumber),
        "cookie_numbers": (value.cookieNumbers == null ? value.cookieNumbers : value.cookieNumbers.map((item) => item)),
    };
}

export interface TimeEcho {
    days: string[];
    times: string[];
}

export const TimeEchoWireSchema = lazySchema(() => z.object({
    "days": z.array(z.string().refine((value) => isValidCalendarDate(value))),
    "times": z.array(z.string().refine((value) => isValidLocalTime(value))),
}));

export function decodeTimeEcho(value: unknown): TimeEcho {
    return decodeValidated_TimeEcho(TimeEchoWireSchema().parse(value));
}

/** Decodes a value that `TimeEchoWireSchema` has already parsed. */
export function decodeValidated_TimeEcho(value: unknown): TimeEcho {
    const object = value as Record<string, unknown>;
    return {
        days: (object["days"] as unknown[]).map((item) => item as string),
        times: (object["times"] as unknown[]).map((item) => item as string),
    };
}

export function encodeTimeEcho(value: TimeEcho): unknown {
    return TimeEchoWireSchema().parse(encodeUnvalidated_TimeEcho(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `TimeEchoWireSchema`. */
export function encodeUnvalidated_TimeEcho(value: TimeEcho): Record<string, unknown> {
    return {
        "days": value.days.map((item) => item),
        "times": value.times.map((item) => item),
    };
}

export interface RouteEcho {
    operation: string;
    values: string[];
}

export const RouteEchoWireSchema = lazySchema(() => z.object({
    "operation": z.string(),
    "values": z.array(z.string()),
}));

export function decodeRouteEcho(value: unknown): RouteEcho {
    return decodeValidated_RouteEcho(RouteEchoWireSchema().parse(value));
}

/** Decodes a value that `RouteEchoWireSchema` has already parsed. */
export function decodeValidated_RouteEcho(value: unknown): RouteEcho {
    const object = value as Record<string, unknown>;
    return {
        operation: object["operation"] as string,
        values: (object["values"] as unknown[]).map((item) => item as string),
    };
}

export function encodeRouteEcho(value: RouteEcho): unknown {
    return RouteEchoWireSchema().parse(encodeUnvalidated_RouteEcho(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `RouteEchoWireSchema`. */
export function encodeUnvalidated_RouteEcho(value: RouteEcho): Record<string, unknown> {
    return {
        "operation": value.operation,
        "values": value.values.map((item) => item),
    };
}

export interface UploadReceipt {
    uploadId: string;
    bytes: bigint;
    state: UploadState;
}

export const UploadReceiptWireSchema = lazySchema(() => z.object({
    "upload_id": z.string().refine((value) => isValidUUID(value)),
    "bytes": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n)),
    "state": UploadStateWireSchema(),
}));

export function decodeUploadReceipt(value: unknown): UploadReceipt {
    return decodeValidated_UploadReceipt(UploadReceiptWireSchema().parse(value));
}

/** Decodes a value that `UploadReceiptWireSchema` has already parsed. */
export function decodeValidated_UploadReceipt(value: unknown): UploadReceipt {
    const object = value as Record<string, unknown>;
    return {
        uploadId: object["upload_id"] as string,
        bytes: object["bytes"] as bigint,
        state: object["state"] as UploadState,
    };
}

export function encodeUploadReceipt(value: UploadReceipt): unknown {
    return UploadReceiptWireSchema().parse(encodeUnvalidated_UploadReceipt(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `UploadReceiptWireSchema`. */
export function encodeUnvalidated_UploadReceipt(value: UploadReceipt): Record<string, unknown> {
    return {
        "upload_id": value.uploadId,
        "bytes": value.bytes,
        "state": value.state,
    };
}

export type UploadState = "queued" | "stored" | "scanned";

export const UploadStateWireSchema = lazySchema(() => z.enum(["queued", "stored", "scanned"]));

export function decodeUploadState(value: unknown): UploadState {
    return UploadStateWireSchema().parse(value);
}

export function encodeUploadState(value: UploadState): unknown {
    return UploadStateWireSchema().parse(value);
}

export interface DeleteReceiptRequest {
    uploadIds: string[];
    reason?: string | null | undefined;
}

export const DeleteReceiptRequestWireSchema = lazySchema(() => z.object({
    "upload_ids": z.array(z.string().refine((value) => isValidUUID(value))),
    "reason": z.string().nullable().optional(),
}));

export function decodeDeleteReceiptRequest(value: unknown): DeleteReceiptRequest {
    return decodeValidated_DeleteReceiptRequest(DeleteReceiptRequestWireSchema().parse(value));
}

/** Decodes a value that `DeleteReceiptRequestWireSchema` has already parsed. */
export function decodeValidated_DeleteReceiptRequest(value: unknown): DeleteReceiptRequest {
    const object = value as Record<string, unknown>;
    return {
        uploadIds: (object["upload_ids"] as unknown[]).map((item) => item as string),
        reason: (object["reason"] == null ? object["reason"] : object["reason"] as string),
    };
}

export function encodeDeleteReceiptRequest(value: DeleteReceiptRequest): unknown {
    return DeleteReceiptRequestWireSchema().parse(encodeUnvalidated_DeleteReceiptRequest(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `DeleteReceiptRequestWireSchema`. */
export function encodeUnvalidated_DeleteReceiptRequest(value: DeleteReceiptRequest): Record<string, unknown> {
    return {
        "upload_ids": value.uploadIds.map((item) => item),
        "reason": (value.reason == null ? value.reason : value.reason),
    };
}

export interface NoteText {
    text: string;
}

export const NoteTextWireSchema = lazySchema(() => z.object({
    "text": z.string(),
}));

export function decodeNoteText(value: unknown): NoteText {
    return decodeValidated_NoteText(NoteTextWireSchema().parse(value));
}

/** Decodes a value that `NoteTextWireSchema` has already parsed. */
export function decodeValidated_NoteText(value: unknown): NoteText {
    const object = value as Record<string, unknown>;
    return {
        text: object["text"] as string,
    };
}

export function encodeNoteText(value: NoteText): unknown {
    return NoteTextWireSchema().parse(encodeUnvalidated_NoteText(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `NoteTextWireSchema`. */
export function encodeUnvalidated_NoteText(value: NoteText): Record<string, unknown> {
    return {
        "text": value.text,
    };
}

export type ExtraNote =
    | { objectType: "text"; payload: NoteText; };

export const ExtraNoteWireSchema = lazySchema(() => z.object({
    "kind": z.literal("text"),
    "extra": z.unknown().optional(),
}));

export function decodeExtraNote(value: unknown): ExtraNote {
    const object = ExtraNoteWireSchema().parse(value) as Record<string, unknown>;
    const objectType = object["kind"];
    switch (objectType) {
    case "text":
        return {
            objectType: "text",
            payload: decodeNoteText((object["extra"] ?? object["extra"])),

        };
        default:
            throw new Error(`Unknown ExtraNote discriminator: ${String(objectType)}`);
    }
}

export function encodeExtraNote(value: ExtraNote): unknown {
    const output: Record<string, unknown> = {};
    switch (value.objectType) {
    case "text":
        output["kind"] = value.objectType;

        output["extra"] = NoteTextWireSchema().parse(encodeUnvalidated_NoteText(value.payload));
        return ExtraNoteWireSchema().parse(output);
    }
}

export type SameNote =
    | { objectType: "text"; payload: NoteText;
author: string; };

export const SameNoteWireSchema = lazySchema(() => z.object({
    "kind": z.literal("text"),
    "data": z.unknown().optional(),
    "author": z.string(),
}));

export function decodeSameNote(value: unknown): SameNote {
    const object = SameNoteWireSchema().parse(value) as Record<string, unknown>;
    const objectType = object["kind"];
    switch (objectType) {
    case "text":
        return {
            objectType: "text",
            payload: decodeNoteText((object["data"] ?? object["data"])),
            author: object["author"] as string,
        };
        default:
            throw new Error(`Unknown SameNote discriminator: ${String(objectType)}`);
    }
}

export function encodeSameNote(value: SameNote): unknown {
    const output: Record<string, unknown> = {};
    switch (value.objectType) {
    case "text":
        output["kind"] = value.objectType;
        output["author"] = value.author;
        output["data"] = NoteTextWireSchema().parse(encodeUnvalidated_NoteText(value.payload));
        return SameNoteWireSchema().parse(output);
    }
}

export interface NotePair {
    extra: ExtraNote;
    same: SameNote;
}

export const NotePairWireSchema = lazySchema(() => z.object({
    "extra": ExtraNoteWireSchema(),
    "same": SameNoteWireSchema(),
}));

export function decodeNotePair(value: unknown): NotePair {
    return decodeValidated_NotePair(NotePairWireSchema().parse(value));
}

/** Decodes a value that `NotePairWireSchema` has already parsed. */
export function decodeValidated_NotePair(value: unknown): NotePair {
    const object = value as Record<string, unknown>;
    return {
        extra: decodeExtraNote(object["extra"]),
        same: decodeSameNote(object["same"]),
    };
}

export function encodeNotePair(value: NotePair): unknown {
    return NotePairWireSchema().parse(encodeUnvalidated_NotePair(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `NotePairWireSchema`. */
export function encodeUnvalidated_NotePair(value: NotePair): Record<string, unknown> {
    return {
        "extra": encodeExtraNote(value.extra),
        "same": encodeSameNote(value.same),
    };
}

export interface AgreementClause {
    accepted: boolean;
}

export const AgreementClauseWireSchema = lazySchema(() => z.object({
    "accepted": z.literal(true),
}));

export function decodeAgreementClause(value: unknown): AgreementClause {
    return decodeValidated_AgreementClause(AgreementClauseWireSchema().parse(value));
}

/** Decodes a value that `AgreementClauseWireSchema` has already parsed. */
export function decodeValidated_AgreementClause(value: unknown): AgreementClause {
    const object = value as Record<string, unknown>;
    return {
        accepted: object["accepted"] as boolean,
    };
}

export function encodeAgreementClause(value: AgreementClause): unknown {
    return AgreementClauseWireSchema().parse(encodeUnvalidated_AgreementClause(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `AgreementClauseWireSchema`. */
export function encodeUnvalidated_AgreementClause(value: AgreementClause): Record<string, unknown> {
    return {
        "accepted": value.accepted,
    };
}

export type AgreementSignature =
    | { objectType: "digital"; payload: AgreementClause;
legal: boolean;
expired?: boolean | null | undefined; };

export const AgreementSignatureWireSchema = lazySchema(() => z.object({
    "kind": z.literal("digital"),
    "clause": z.unknown().optional(),
    "extra": z.unknown().optional(),
    "legal": z.literal(true),
    "expired": z.literal(false).nullable().optional(),
}));

export function decodeAgreementSignature(value: unknown): AgreementSignature {
    const object = AgreementSignatureWireSchema().parse(value) as Record<string, unknown>;
    const objectType = object["kind"];
    switch (objectType) {
    case "digital":
        return {
            objectType: "digital",
            payload: decodeAgreementClause((object["clause"] ?? object["extra"])),
            legal: object["legal"] as boolean,
            expired: (object["expired"] == null ? object["expired"] : object["expired"] as boolean),
        };
        default:
            throw new Error(`Unknown AgreementSignature discriminator: ${String(objectType)}`);
    }
}

export function encodeAgreementSignature(value: AgreementSignature): unknown {
    const output: Record<string, unknown> = {};
    switch (value.objectType) {
    case "digital":
        output["kind"] = value.objectType;
        output["legal"] = value.legal;
        if (value.expired !== undefined) { output["expired"] = value.expired === null ? null : value.expired; }
        output["clause"] = AgreementClauseWireSchema().parse(encodeUnvalidated_AgreementClause(value.payload));
        return AgreementSignatureWireSchema().parse(output);
    }
}

export interface Agreement {
    termsAccepted: boolean;
    withdrawn?: boolean | null | undefined;
    clause?: AgreementClause | null | undefined;
    clauses?: AgreementClause[] | null | undefined;
    signature?: AgreementSignature | null | undefined;
}

export const AgreementWireSchema = lazySchema(() => z.object({
    "terms_accepted": z.literal(true),
    "withdrawn": z.literal(false).nullable().optional(),
    "clause": AgreementClauseWireSchema().nullable().optional(),
    "clauses": z.array(AgreementClauseWireSchema()).nullable().optional(),
    "signature": AgreementSignatureWireSchema().nullable().optional(),
}));

export function decodeAgreement(value: unknown): Agreement {
    return decodeValidated_Agreement(AgreementWireSchema().parse(value));
}

/** Decodes a value that `AgreementWireSchema` has already parsed. */
export function decodeValidated_Agreement(value: unknown): Agreement {
    const object = value as Record<string, unknown>;
    return {
        termsAccepted: object["terms_accepted"] as boolean,
        withdrawn: (object["withdrawn"] == null ? object["withdrawn"] : object["withdrawn"] as boolean),
        clause: (object["clause"] == null ? object["clause"] : decodeValidated_AgreementClause(object["clause"])),
        clauses: (object["clauses"] == null ? object["clauses"] : (object["clauses"] as unknown[]).map((item) => decodeValidated_AgreementClause(item))),
        signature: (object["signature"] == null ? object["signature"] : decodeAgreementSignature(object["signature"])),
    };
}

export function encodeAgreement(value: Agreement): unknown {
    return AgreementWireSchema().parse(encodeUnvalidated_Agreement(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `AgreementWireSchema`. */
export function encodeUnvalidated_Agreement(value: Agreement): Record<string, unknown> {
    return {
        "terms_accepted": value.termsAccepted,
        "withdrawn": (value.withdrawn == null ? value.withdrawn : value.withdrawn),
        "clause": (value.clause == null ? value.clause : encodeUnvalidated_AgreementClause(value.clause)),
        "clauses": (value.clauses == null ? value.clauses : value.clauses.map((item) => encodeUnvalidated_AgreementClause(item))),
        "signature": (value.signature == null ? value.signature : encodeAgreementSignature(value.signature)),
    };
}

export interface User {
    firstName: string;
    lastName: string;
    username: string;
    email?: string | null | undefined;
    phone?: string | null | undefined;
    hireDate?: Date | null | undefined;
    birthDate?: Date | null | undefined;
    picture?: URL | null | undefined;
}

export const UserWireSchema = lazySchema(() => z.object({
    "first_name": z.string(),
    "last_name": z.string(),
    "username": z.string(),
    "email": z.string().nullable().optional(),
    "phone": z.string().nullable().optional(),
    "hire_date": z.string().refine((value) => isValidISODate(value)).nullable().optional(),
    "birth_date": z.string().refine((value) => isValidISODate(value)).nullable().optional(),
    "picture": z.string().refine((value) => isValidURL(value)).nullable().optional(),
}));

export function decodeUser(value: unknown): User {
    return decodeValidated_User(UserWireSchema().parse(value));
}

/** Decodes a value that `UserWireSchema` has already parsed. */
export function decodeValidated_User(value: unknown): User {
    const object = value as Record<string, unknown>;
    return {
        firstName: object["first_name"] as string,
        lastName: object["last_name"] as string,
        username: object["username"] as string,
        email: (object["email"] == null ? object["email"] : object["email"] as string),
        phone: (object["phone"] == null ? object["phone"] : object["phone"] as string),
        hireDate: (object["hire_date"] == null ? object["hire_date"] : new Date(object["hire_date"] as string)),
        birthDate: (object["birth_date"] == null ? object["birth_date"] : new Date(object["birth_date"] as string)),
        picture: (object["picture"] == null ? object["picture"] : new URL(object["picture"] as string)),
    };
}

export function encodeUser(value: User): unknown {
    return UserWireSchema().parse(encodeUnvalidated_User(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `UserWireSchema`. */
export function encodeUnvalidated_User(value: User): Record<string, unknown> {
    return {
        "first_name": value.firstName,
        "last_name": value.lastName,
        "username": value.username,
        "email": (value.email == null ? value.email : value.email),
        "phone": (value.phone == null ? value.phone : value.phone),
        "hire_date": (value.hireDate == null ? value.hireDate : serializeDate(value.hireDate)),
        "birth_date": (value.birthDate == null ? value.birthDate : serializeDate(value.birthDate)),
        "picture": (value.picture == null ? value.picture : serializeURL(value.picture)),
    };
}

export interface IdentifiedUser {
    id: bigint;
    firstName: string;
    lastName: string;
    username: string;
    email?: string | null | undefined;
    phone?: string | null | undefined;
    hireDate?: Date | null | undefined;
    birthDate?: Date | null | undefined;
    picture?: URL | null | undefined;
    creationDate: Date;
    lastUpdateDate: Date;
}

export const IdentifiedUserWireSchema = lazySchema(() => z.object({
    "id": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n)),
    "first_name": z.string(),
    "last_name": z.string(),
    "username": z.string(),
    "email": z.string().nullable().optional(),
    "phone": z.string().nullable().optional(),
    "hire_date": z.string().refine((value) => isValidISODate(value)).nullable().optional(),
    "birth_date": z.string().refine((value) => isValidISODate(value)).nullable().optional(),
    "picture": z.string().refine((value) => isValidURL(value)).nullable().optional(),
    "creation_date": z.string().refine((value) => isValidISODate(value)),
    "last_update_date": z.string().refine((value) => isValidISODate(value)),
}));

export function decodeIdentifiedUser(value: unknown): IdentifiedUser {
    return decodeValidated_IdentifiedUser(IdentifiedUserWireSchema().parse(value));
}

/** Decodes a value that `IdentifiedUserWireSchema` has already parsed. */
export function decodeValidated_IdentifiedUser(value: unknown): IdentifiedUser {
    const object = value as Record<string, unknown>;
    return {
        id: object["id"] as bigint,
        firstName: object["first_name"] as string,
        lastName: object["last_name"] as string,
        username: object["username"] as string,
        email: (object["email"] == null ? object["email"] : object["email"] as string),
        phone: (object["phone"] == null ? object["phone"] : object["phone"] as string),
        hireDate: (object["hire_date"] == null ? object["hire_date"] : new Date(object["hire_date"] as string)),
        birthDate: (object["birth_date"] == null ? object["birth_date"] : new Date(object["birth_date"] as string)),
        picture: (object["picture"] == null ? object["picture"] : new URL(object["picture"] as string)),
        creationDate: new Date(object["creation_date"] as string),
        lastUpdateDate: new Date(object["last_update_date"] as string),
    };
}

export function encodeIdentifiedUser(value: IdentifiedUser): unknown {
    return IdentifiedUserWireSchema().parse(encodeUnvalidated_IdentifiedUser(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `IdentifiedUserWireSchema`. */
export function encodeUnvalidated_IdentifiedUser(value: IdentifiedUser): Record<string, unknown> {
    return {
        "id": value.id,
        "first_name": value.firstName,
        "last_name": value.lastName,
        "username": value.username,
        "email": (value.email == null ? value.email : value.email),
        "phone": (value.phone == null ? value.phone : value.phone),
        "hire_date": (value.hireDate == null ? value.hireDate : serializeDate(value.hireDate)),
        "birth_date": (value.birthDate == null ? value.birthDate : serializeDate(value.birthDate)),
        "picture": (value.picture == null ? value.picture : serializeURL(value.picture)),
        "creation_date": serializeDate(value.creationDate),
        "last_update_date": serializeDate(value.lastUpdateDate),
    };
}

export interface IdUser {
    id: bigint;
}

export const IdUserWireSchema = lazySchema(() => z.object({
    "id": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n)),
}));

export function decodeIdUser(value: unknown): IdUser {
    return decodeValidated_IdUser(IdUserWireSchema().parse(value));
}

/** Decodes a value that `IdUserWireSchema` has already parsed. */
export function decodeValidated_IdUser(value: unknown): IdUser {
    const object = value as Record<string, unknown>;
    return {
        id: object["id"] as bigint,
    };
}

export function encodeIdUser(value: IdUser): unknown {
    return IdUserWireSchema().parse(encodeUnvalidated_IdUser(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `IdUserWireSchema`. */
export function encodeUnvalidated_IdUser(value: IdUser): Record<string, unknown> {
    return {
        "id": value.id,
    };
}

export interface PatchedUser {
    firstName?: { state: "unmodified" } | { state: "modified"; value: string | null } | undefined;
    lastName?: { state: "unmodified" } | { state: "modified"; value: string | null } | undefined;
    username?: { state: "unmodified" } | { state: "modified"; value: string | null } | undefined;
    email?: { state: "unmodified" } | { state: "modified"; value: string | null } | undefined;
    phone?: { state: "unmodified" } | { state: "modified"; value: string | null } | undefined;
    hireDate?: { state: "unmodified" } | { state: "modified"; value: Date | null } | undefined;
    birthDate?: { state: "unmodified" } | { state: "modified"; value: Date | null } | undefined;
    picture?: { state: "unmodified" } | { state: "modified"; value: URL | null } | undefined;
}

export const PatchedUserWireSchema = lazySchema(() => z.object({
    "first_name": z.string().nullable().optional(),
    "last_name": z.string().nullable().optional(),
    "username": z.string().nullable().optional(),
    "email": z.string().nullable().optional(),
    "phone": z.string().nullable().optional(),
    "hire_date": z.string().refine((value) => isValidISODate(value)).nullable().optional(),
    "birth_date": z.string().refine((value) => isValidISODate(value)).nullable().optional(),
    "picture": z.string().refine((value) => isValidURL(value)).nullable().optional(),
}));

export function decodePatchedUser(value: unknown): PatchedUser {
    return decodeValidated_PatchedUser(PatchedUserWireSchema().parse(value));
}

/** Decodes a value that `PatchedUserWireSchema` has already parsed. */
export function decodeValidated_PatchedUser(value: unknown): PatchedUser {
    const object = value as Record<string, unknown>;
    return {
        firstName: (object["first_name"] === undefined ? undefined : (() => { const patchValue = object["first_name"]; return { state: "modified", value: patchValue == null ? null : patchValue as string }; })()),
        lastName: (object["last_name"] === undefined ? undefined : (() => { const patchValue = object["last_name"]; return { state: "modified", value: patchValue == null ? null : patchValue as string }; })()),
        username: (object["username"] === undefined ? undefined : (() => { const patchValue = object["username"]; return { state: "modified", value: patchValue == null ? null : patchValue as string }; })()),
        email: (object["email"] === undefined ? undefined : (() => { const patchValue = object["email"]; return { state: "modified", value: patchValue == null ? null : patchValue as string }; })()),
        phone: (object["phone"] === undefined ? undefined : (() => { const patchValue = object["phone"]; return { state: "modified", value: patchValue == null ? null : patchValue as string }; })()),
        hireDate: (object["hire_date"] === undefined ? undefined : (() => { const patchValue = object["hire_date"]; return { state: "modified", value: patchValue == null ? null : new Date(patchValue as string) }; })()),
        birthDate: (object["birth_date"] === undefined ? undefined : (() => { const patchValue = object["birth_date"]; return { state: "modified", value: patchValue == null ? null : new Date(patchValue as string) }; })()),
        picture: (object["picture"] === undefined ? undefined : (() => { const patchValue = object["picture"]; return { state: "modified", value: patchValue == null ? null : new URL(patchValue as string) }; })()),
    };
}

export function encodePatchedUser(value: PatchedUser): unknown {
    return PatchedUserWireSchema().parse(encodeUnvalidated_PatchedUser(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `PatchedUserWireSchema`. */
export function encodeUnvalidated_PatchedUser(value: PatchedUser): Record<string, unknown> {
    return {
        "first_name": (value.firstName === undefined || String(value.firstName.state) === "unmodified" ? undefined : (value.firstName.state === "unmodified" ? undefined : value.firstName.value == null ? null : value.firstName.value)),
        "last_name": (value.lastName === undefined || String(value.lastName.state) === "unmodified" ? undefined : (value.lastName.state === "unmodified" ? undefined : value.lastName.value == null ? null : value.lastName.value)),
        "username": (value.username === undefined || String(value.username.state) === "unmodified" ? undefined : (value.username.state === "unmodified" ? undefined : value.username.value == null ? null : value.username.value)),
        "email": (value.email === undefined || String(value.email.state) === "unmodified" ? undefined : (value.email.state === "unmodified" ? undefined : value.email.value == null ? null : value.email.value)),
        "phone": (value.phone === undefined || String(value.phone.state) === "unmodified" ? undefined : (value.phone.state === "unmodified" ? undefined : value.phone.value == null ? null : value.phone.value)),
        "hire_date": (value.hireDate === undefined || String(value.hireDate.state) === "unmodified" ? undefined : (value.hireDate.state === "unmodified" ? undefined : value.hireDate.value == null ? null : serializeDate(value.hireDate.value))),
        "birth_date": (value.birthDate === undefined || String(value.birthDate.state) === "unmodified" ? undefined : (value.birthDate.state === "unmodified" ? undefined : value.birthDate.value == null ? null : serializeDate(value.birthDate.value))),
        "picture": (value.picture === undefined || String(value.picture.state) === "unmodified" ? undefined : (value.picture.state === "unmodified" ? undefined : value.picture.value == null ? null : serializeURL(value.picture.value))),
    };
}

export interface Consent {
    email: string;
    accepted: boolean;
    nickname?: string | undefined;
    comment?: string | null | undefined;
}

export const ConsentWireSchema = lazySchema(() => z.object({
    "email": z.string(),
    "accepted": z.literal(true),
    "nickname": z.string().optional(),
    "comment": z.string().nullable().optional(),
}));

export function decodeConsent(value: unknown): Consent {
    return decodeValidated_Consent(ConsentWireSchema().parse(value));
}

/** Decodes a value that `ConsentWireSchema` has already parsed. */
export function decodeValidated_Consent(value: unknown): Consent {
    const object = value as Record<string, unknown>;
    return {
        email: object["email"] as string,
        accepted: object["accepted"] as boolean,
        nickname: (object["nickname"] === undefined ? undefined : object["nickname"] as string),
        comment: (object["comment"] == null ? object["comment"] : object["comment"] as string),
    };
}

export function encodeConsent(value: Consent): unknown {
    return ConsentWireSchema().parse(encodeUnvalidated_Consent(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `ConsentWireSchema`. */
export function encodeUnvalidated_Consent(value: Consent): Record<string, unknown> {
    return {
        "email": value.email,
        "accepted": value.accepted,
        "nickname": (value.nickname === undefined ? undefined : value.nickname),
        "comment": (value.comment == null ? value.comment : value.comment),
    };
}

export interface IdentifiedConsent {
    consentKey: string;
    email: string;
    accepted: boolean;
    nickname?: string | undefined;
    comment?: string | null | undefined;
}

export const IdentifiedConsentWireSchema = lazySchema(() => z.object({
    "consent_key": z.string(),
    "email": z.string(),
    "accepted": z.literal(true),
    "nickname": z.string().optional(),
    "comment": z.string().nullable().optional(),
}));

export function decodeIdentifiedConsent(value: unknown): IdentifiedConsent {
    return decodeValidated_IdentifiedConsent(IdentifiedConsentWireSchema().parse(value));
}

/** Decodes a value that `IdentifiedConsentWireSchema` has already parsed. */
export function decodeValidated_IdentifiedConsent(value: unknown): IdentifiedConsent {
    const object = value as Record<string, unknown>;
    return {
        consentKey: object["consent_key"] as string,
        email: object["email"] as string,
        accepted: object["accepted"] as boolean,
        nickname: (object["nickname"] === undefined ? undefined : object["nickname"] as string),
        comment: (object["comment"] == null ? object["comment"] : object["comment"] as string),
    };
}

export function encodeIdentifiedConsent(value: IdentifiedConsent): unknown {
    return IdentifiedConsentWireSchema().parse(encodeUnvalidated_IdentifiedConsent(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `IdentifiedConsentWireSchema`. */
export function encodeUnvalidated_IdentifiedConsent(value: IdentifiedConsent): Record<string, unknown> {
    return {
        "consent_key": value.consentKey,
        "email": value.email,
        "accepted": value.accepted,
        "nickname": (value.nickname === undefined ? undefined : value.nickname),
        "comment": (value.comment == null ? value.comment : value.comment),
    };
}

export interface IdConsent {
    consentKey: string;
}

export const IdConsentWireSchema = lazySchema(() => z.object({
    "consent_key": z.string(),
}));

export function decodeIdConsent(value: unknown): IdConsent {
    return decodeValidated_IdConsent(IdConsentWireSchema().parse(value));
}

/** Decodes a value that `IdConsentWireSchema` has already parsed. */
export function decodeValidated_IdConsent(value: unknown): IdConsent {
    const object = value as Record<string, unknown>;
    return {
        consentKey: object["consent_key"] as string,
    };
}

export function encodeIdConsent(value: IdConsent): unknown {
    return IdConsentWireSchema().parse(encodeUnvalidated_IdConsent(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `IdConsentWireSchema`. */
export function encodeUnvalidated_IdConsent(value: IdConsent): Record<string, unknown> {
    return {
        "consent_key": value.consentKey,
    };
}

export interface PatchedConsent {
    email?: { state: "unmodified" } | { state: "modified"; value: string | null } | undefined;
    accepted?: { state: "unmodified" } | { state: "modified"; value: boolean | null } | undefined;
    nickname?: { state: "unmodified" } | { state: "modified"; value: string | null } | undefined;
    comment?: { state: "unmodified" } | { state: "modified"; value: string | null } | undefined;
}

export const PatchedConsentWireSchema = lazySchema(() => z.object({
    "email": z.string().nullable().optional(),
    "accepted": z.literal(true).optional(),
    "nickname": z.string().optional(),
    "comment": z.string().nullable().optional(),
}));

export function decodePatchedConsent(value: unknown): PatchedConsent {
    return decodeValidated_PatchedConsent(PatchedConsentWireSchema().parse(value));
}

/** Decodes a value that `PatchedConsentWireSchema` has already parsed. */
export function decodeValidated_PatchedConsent(value: unknown): PatchedConsent {
    const object = value as Record<string, unknown>;
    return {
        email: (object["email"] === undefined ? undefined : (() => { const patchValue = object["email"]; return { state: "modified", value: patchValue == null ? null : patchValue as string }; })()),
        accepted: (object["accepted"] === undefined ? undefined : (() => { const patchValue = object["accepted"]; return { state: "modified", value: patchValue == null ? null : patchValue as boolean }; })()),
        nickname: (object["nickname"] === undefined ? undefined : (() => { const patchValue = object["nickname"]; return { state: "modified", value: patchValue == null ? null : patchValue as string }; })()),
        comment: (object["comment"] === undefined ? undefined : (() => { const patchValue = object["comment"]; return { state: "modified", value: patchValue == null ? null : patchValue as string }; })()),
    };
}

export function encodePatchedConsent(value: PatchedConsent): unknown {
    return PatchedConsentWireSchema().parse(encodeUnvalidated_PatchedConsent(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `PatchedConsentWireSchema`. */
export function encodeUnvalidated_PatchedConsent(value: PatchedConsent): Record<string, unknown> {
    return {
        "email": (value.email === undefined || String(value.email.state) === "unmodified" ? undefined : (value.email.state === "unmodified" ? undefined : value.email.value == null ? null : value.email.value)),
        "accepted": (value.accepted === undefined || String(value.accepted.state) === "unmodified" ? undefined : (value.accepted.state === "unmodified" ? undefined : value.accepted.value == null ? null : value.accepted.value)),
        "nickname": (value.nickname === undefined || String(value.nickname.state) === "unmodified" ? undefined : (value.nickname.state === "unmodified" ? undefined : value.nickname.value == null ? null : value.nickname.value)),
        "comment": (value.comment === undefined || String(value.comment.state) === "unmodified" ? undefined : (value.comment.state === "unmodified" ? undefined : value.comment.value == null ? null : value.comment.value)),
    };
}

export interface V1CatalogProduct {
    id: string;
    name: string;
    priceCents: bigint;
}

export const V1CatalogProductWireSchema = lazySchema(() => z.object({
    "id": z.string(),
    "name": z.string(),
    "price_cents": z.union([z.number(), z.bigint()]).transform((value) => parseInteger(value, -9223372036854775808n, 9223372036854775807n)),
}));

export function decodeV1CatalogProduct(value: unknown): V1CatalogProduct {
    return decodeValidated_V1CatalogProduct(V1CatalogProductWireSchema().parse(value));
}

/** Decodes a value that `V1CatalogProductWireSchema` has already parsed. */
export function decodeValidated_V1CatalogProduct(value: unknown): V1CatalogProduct {
    const object = value as Record<string, unknown>;
    return {
        id: object["id"] as string,
        name: object["name"] as string,
        priceCents: object["price_cents"] as bigint,
    };
}

export function encodeV1CatalogProduct(value: V1CatalogProduct): unknown {
    return V1CatalogProductWireSchema().parse(encodeUnvalidated_V1CatalogProduct(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `V1CatalogProductWireSchema`. */
export function encodeUnvalidated_V1CatalogProduct(value: V1CatalogProduct): Record<string, unknown> {
    return {
        "id": value.id,
        "name": value.name,
        "price_cents": value.priceCents,
    };
}

export interface V2CatalogProduct {
    id: string;
    title: string;
    price: Money;
}

export const V2CatalogProductWireSchema = lazySchema(() => z.object({
    "id": z.string(),
    "title": z.string(),
    "price": MoneyWireSchema(),
}));

export function decodeV2CatalogProduct(value: unknown): V2CatalogProduct {
    return decodeValidated_V2CatalogProduct(V2CatalogProductWireSchema().parse(value));
}

/** Decodes a value that `V2CatalogProductWireSchema` has already parsed. */
export function decodeValidated_V2CatalogProduct(value: unknown): V2CatalogProduct {
    const object = value as Record<string, unknown>;
    return {
        id: object["id"] as string,
        title: object["title"] as string,
        price: decodeValidated_Money(object["price"]),
    };
}

export function encodeV2CatalogProduct(value: V2CatalogProduct): unknown {
    return V2CatalogProductWireSchema().parse(encodeUnvalidated_V2CatalogProduct(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `V2CatalogProductWireSchema`. */
export function encodeUnvalidated_V2CatalogProduct(value: V2CatalogProduct): Record<string, unknown> {
    return {
        "id": value.id,
        "title": value.title,
        "price": encodeUnvalidated_Money(value.price),
    };
}

export interface Money {
    amount: string;
    currency: string;
}

export const MoneyWireSchema = lazySchema(() => z.object({
    "amount": z.string(),
    "currency": z.string(),
}));

export function decodeMoney(value: unknown): Money {
    return decodeValidated_Money(MoneyWireSchema().parse(value));
}

/** Decodes a value that `MoneyWireSchema` has already parsed. */
export function decodeValidated_Money(value: unknown): Money {
    const object = value as Record<string, unknown>;
    return {
        amount: object["amount"] as string,
        currency: object["currency"] as string,
    };
}

export function encodeMoney(value: Money): unknown {
    return MoneyWireSchema().parse(encodeUnvalidated_Money(value));
}

/** Encodes without validating; the caller must parse the result with a schema containing `MoneyWireSchema`. */
export function encodeUnvalidated_Money(value: Money): Record<string, unknown> {
    return {
        "amount": value.amount,
        "currency": value.currency,
    };
}
