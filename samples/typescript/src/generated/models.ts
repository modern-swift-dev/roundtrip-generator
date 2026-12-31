// Generated code. Do not edit. Generator: TypeScriptApiGenerator.

import type { DateInterval, LocalizedData, PatchableValue } from "./runtime.js";
import * as runtime from "./runtime.js";

export interface IdObject {
    id: number;
}

export function decodeIdObject(value: unknown): IdObject {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: Number(object["id"]),
    };
}

export function encodeIdObject(value: IdObject): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    return output;
}

export interface NamedObject {
    id: number;
    name: string;
}

export function decodeNamedObject(value: unknown): NamedObject {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: Number(object["id"]),
        name: String(object["name"]),
    };
}

export function encodeNamedObject(value: NamedObject): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    output["name"] = runtime.encodeJsonValue(value.name);
    return output;
}

export interface LocalizedNamedObject {
    id: number;
    name: LocalizedData<string>;
}

export function decodeLocalizedNamedObject(value: unknown): LocalizedNamedObject {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: Number(object["id"]),
        name: runtime.decodeLocalizedData(object["name"], (item) => String(item)),
    };
}

export function encodeLocalizedNamedObject(value: LocalizedNamedObject): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    output["name"] = runtime.encodeLocalizedData(value.name, (item) => runtime.encodeJsonValue(item));
    return output;
}

export type StructureType = "plant" | "production_line" | "workstation" | "equipment" | "__garbage__";

export function decodeStructureType(value: unknown): StructureType {
    const rawValue = String(value);
    switch (rawValue) {
        case "plant":
        case "production_line":
        case "workstation":
        case "equipment":
            return rawValue as StructureType;
        default:
            return "__garbage__";
    }
}

export function encodeStructureType(value: StructureType): unknown {
    return value;
}

export interface AuditStamp {
    createdBy: string;
    createdAt: Date;
    updatedAt?: Date | null | undefined;
}

export function decodeAuditStamp(value: unknown): AuditStamp {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        createdBy: String(object["created_by"]),
        createdAt: runtime.decodeDate(object["created_at"]),
        updatedAt: object["updated_at"] == null ? null : runtime.decodeDate(object["updated_at"]),
    };
}

export function encodeAuditStamp(value: AuditStamp): unknown {
    const output: Record<string, unknown> = {};
    output["created_by"] = runtime.encodeJsonValue(value.createdBy);
    output["created_at"] = runtime.encodeJsonValue(value.createdAt);
    if (value.updatedAt !== undefined) {
        output["updated_at"] = value.updatedAt === null ? null : runtime.encodeJsonValue(value.updatedAt);
    }
    return output;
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

export function decodeUser(value: unknown): User {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        firstName: String(object["first_name"]),
        lastName: String(object["last_name"]),
        username: String(object["username"]),
        email: object["email"] == null ? null : String(object["email"]),
        phone: object["phone"] == null ? null : String(object["phone"]),
        hireDate: object["hire_date"] == null ? null : runtime.decodeDate(object["hire_date"]),
        birthDate: object["birth_date"] == null ? null : runtime.decodeDate(object["birth_date"]),
        picture: object["picture"] == null ? null : runtime.decodeUrl(object["picture"]),
    };
}

export function encodeUser(value: User): unknown {
    const output: Record<string, unknown> = {};
    output["first_name"] = runtime.encodeJsonValue(value.firstName);
    output["last_name"] = runtime.encodeJsonValue(value.lastName);
    output["username"] = runtime.encodeJsonValue(value.username);
    if (value.email !== undefined) {
        output["email"] = value.email === null ? null : runtime.encodeJsonValue(value.email);
    }
    if (value.phone !== undefined) {
        output["phone"] = value.phone === null ? null : runtime.encodeJsonValue(value.phone);
    }
    if (value.hireDate !== undefined) {
        output["hire_date"] = value.hireDate === null ? null : runtime.encodeJsonValue(value.hireDate);
    }
    if (value.birthDate !== undefined) {
        output["birth_date"] = value.birthDate === null ? null : runtime.encodeJsonValue(value.birthDate);
    }
    if (value.picture !== undefined) {
        output["picture"] = value.picture === null ? null : runtime.encodeJsonValue(value.picture);
    }
    return output;
}

export interface IdentifiedUser {
    id: number;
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

export function decodeIdentifiedUser(value: unknown): IdentifiedUser {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: Number(object["id"]),
        firstName: String(object["first_name"]),
        lastName: String(object["last_name"]),
        username: String(object["username"]),
        email: object["email"] == null ? null : String(object["email"]),
        phone: object["phone"] == null ? null : String(object["phone"]),
        hireDate: object["hire_date"] == null ? null : runtime.decodeDate(object["hire_date"]),
        birthDate: object["birth_date"] == null ? null : runtime.decodeDate(object["birth_date"]),
        picture: object["picture"] == null ? null : runtime.decodeUrl(object["picture"]),
        creationDate: runtime.decodeDate(object["creation_date"]),
        lastUpdateDate: runtime.decodeDate(object["last_update_date"]),
    };
}

export function encodeIdentifiedUser(value: IdentifiedUser): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    output["first_name"] = runtime.encodeJsonValue(value.firstName);
    output["last_name"] = runtime.encodeJsonValue(value.lastName);
    output["username"] = runtime.encodeJsonValue(value.username);
    if (value.email !== undefined) {
        output["email"] = value.email === null ? null : runtime.encodeJsonValue(value.email);
    }
    if (value.phone !== undefined) {
        output["phone"] = value.phone === null ? null : runtime.encodeJsonValue(value.phone);
    }
    if (value.hireDate !== undefined) {
        output["hire_date"] = value.hireDate === null ? null : runtime.encodeJsonValue(value.hireDate);
    }
    if (value.birthDate !== undefined) {
        output["birth_date"] = value.birthDate === null ? null : runtime.encodeJsonValue(value.birthDate);
    }
    if (value.picture !== undefined) {
        output["picture"] = value.picture === null ? null : runtime.encodeJsonValue(value.picture);
    }
    output["creation_date"] = runtime.encodeJsonValue(value.creationDate);
    output["last_update_date"] = runtime.encodeJsonValue(value.lastUpdateDate);
    return output;
}

export interface IdUser {
    id: number;
}

export function decodeIdUser(value: unknown): IdUser {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: Number(object["id"]),
    };
}

export function encodeIdUser(value: IdUser): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    return output;
}

export interface PatchedUser {
    firstName: PatchableValue<string>;
    lastName: PatchableValue<string>;
    username: PatchableValue<string>;
    email?: PatchableValue<string> | null | undefined;
    phone?: PatchableValue<string> | null | undefined;
    hireDate?: PatchableValue<Date> | null | undefined;
    birthDate?: PatchableValue<Date> | null | undefined;
    picture?: PatchableValue<URL> | null | undefined;
}

export function decodePatchedUser(value: unknown): PatchedUser {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        firstName: runtime.decodePatchableValue(object["first_name"], (item) => String(item)),
        lastName: runtime.decodePatchableValue(object["last_name"], (item) => String(item)),
        username: runtime.decodePatchableValue(object["username"], (item) => String(item)),
        email: runtime.decodePatchableValue(object["email"], (item) => String(item)),
        phone: runtime.decodePatchableValue(object["phone"], (item) => String(item)),
        hireDate: runtime.decodePatchableValue(object["hire_date"], (item) => runtime.decodeDate(item)),
        birthDate: runtime.decodePatchableValue(object["birth_date"], (item) => runtime.decodeDate(item)),
        picture: runtime.decodePatchableValue(object["picture"], (item) => runtime.decodeUrl(item)),
    };
}

export function encodePatchedUser(value: PatchedUser): unknown {
    const output: Record<string, unknown> = {};
    if (value.firstName !== undefined && value.firstName?.state !== "unmodified") {
        output["first_name"] = runtime.encodePatchableValue(value.firstName, (item) => runtime.encodeJsonValue(item));
    }
    if (value.lastName !== undefined && value.lastName?.state !== "unmodified") {
        output["last_name"] = runtime.encodePatchableValue(value.lastName, (item) => runtime.encodeJsonValue(item));
    }
    if (value.username !== undefined && value.username?.state !== "unmodified") {
        output["username"] = runtime.encodePatchableValue(value.username, (item) => runtime.encodeJsonValue(item));
    }
    if (value.email !== undefined && value.email?.state !== "unmodified") {
        output["email"] = value.email === null ? null : runtime.encodePatchableValue(value.email, (item) => runtime.encodeJsonValue(item));
    }
    if (value.phone !== undefined && value.phone?.state !== "unmodified") {
        output["phone"] = value.phone === null ? null : runtime.encodePatchableValue(value.phone, (item) => runtime.encodeJsonValue(item));
    }
    if (value.hireDate !== undefined && value.hireDate?.state !== "unmodified") {
        output["hire_date"] = value.hireDate === null ? null : runtime.encodePatchableValue(value.hireDate, (item) => runtime.encodeJsonValue(item));
    }
    if (value.birthDate !== undefined && value.birthDate?.state !== "unmodified") {
        output["birth_date"] = value.birthDate === null ? null : runtime.encodePatchableValue(value.birthDate, (item) => runtime.encodeJsonValue(item));
    }
    if (value.picture !== undefined && value.picture?.state !== "unmodified") {
        output["picture"] = value.picture === null ? null : runtime.encodePatchableValue(value.picture, (item) => runtime.encodeJsonValue(item));
    }
    return output;
}

export interface Role {
    name: string;
}

export function decodeRole(value: unknown): Role {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        name: String(object["name"]),
    };
}

export function encodeRole(value: Role): unknown {
    const output: Record<string, unknown> = {};
    output["name"] = runtime.encodeJsonValue(value.name);
    return output;
}

export interface IdentifiedRole {
    id: number;
    name: string;
    creationDate: Date;
    lastUpdateDate: Date;
}

export function decodeIdentifiedRole(value: unknown): IdentifiedRole {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: Number(object["id"]),
        name: String(object["name"]),
        creationDate: runtime.decodeDate(object["creation_date"]),
        lastUpdateDate: runtime.decodeDate(object["last_update_date"]),
    };
}

export function encodeIdentifiedRole(value: IdentifiedRole): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    output["name"] = runtime.encodeJsonValue(value.name);
    output["creation_date"] = runtime.encodeJsonValue(value.creationDate);
    output["last_update_date"] = runtime.encodeJsonValue(value.lastUpdateDate);
    return output;
}

export interface IdRole {
    id: number;
}

export function decodeIdRole(value: unknown): IdRole {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: Number(object["id"]),
    };
}

export function encodeIdRole(value: IdRole): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    return output;
}

export interface PatchedRole {
    name: PatchableValue<string>;
}

export function decodePatchedRole(value: unknown): PatchedRole {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        name: runtime.decodePatchableValue(object["name"], (item) => String(item)),
    };
}

export function encodePatchedRole(value: PatchedRole): unknown {
    const output: Record<string, unknown> = {};
    if (value.name !== undefined && value.name?.state !== "unmodified") {
        output["name"] = runtime.encodePatchableValue(value.name, (item) => runtime.encodeJsonValue(item));
    }
    return output;
}

export interface Group {
    name: string;
}

export function decodeGroup(value: unknown): Group {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        name: String(object["name"]),
    };
}

export function encodeGroup(value: Group): unknown {
    const output: Record<string, unknown> = {};
    output["name"] = runtime.encodeJsonValue(value.name);
    return output;
}

export interface IdentifiedGroup {
    id: number;
    name: string;
    creationDate: Date;
    lastUpdateDate: Date;
}

export function decodeIdentifiedGroup(value: unknown): IdentifiedGroup {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: Number(object["id"]),
        name: String(object["name"]),
        creationDate: runtime.decodeDate(object["creation_date"]),
        lastUpdateDate: runtime.decodeDate(object["last_update_date"]),
    };
}

export function encodeIdentifiedGroup(value: IdentifiedGroup): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    output["name"] = runtime.encodeJsonValue(value.name);
    output["creation_date"] = runtime.encodeJsonValue(value.creationDate);
    output["last_update_date"] = runtime.encodeJsonValue(value.lastUpdateDate);
    return output;
}

export interface IdGroup {
    id: number;
}

export function decodeIdGroup(value: unknown): IdGroup {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: Number(object["id"]),
    };
}

export function encodeIdGroup(value: IdGroup): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    return output;
}

export interface PatchedGroup {
    name: PatchableValue<string>;
}

export function decodePatchedGroup(value: unknown): PatchedGroup {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        name: runtime.decodePatchableValue(object["name"], (item) => String(item)),
    };
}

export function encodePatchedGroup(value: PatchedGroup): unknown {
    const output: Record<string, unknown> = {};
    if (value.name !== undefined && value.name?.state !== "unmodified") {
        output["name"] = runtime.encodePatchableValue(value.name, (item) => runtime.encodeJsonValue(item));
    }
    return output;
}

export interface Consent {
    email: string;
    accepted: boolean;
    nickname?: string | undefined;
    comment?: string | null | undefined;
}

export function decodeConsent(value: unknown): Consent {
    const object = (value ?? {}) as Record<string, unknown>;
    if (object["nickname"] === null) throw new TypeError("nickname cannot be null");
    return {
        email: String(object["email"]),
        accepted: Boolean(object["accepted"]),
        nickname: object["nickname"] === undefined ? undefined : String(object["nickname"]),
        comment: object["comment"] == null ? null : String(object["comment"]),
    };
}

export function encodeConsent(value: Consent): unknown {
    const output: Record<string, unknown> = {};
    output["email"] = runtime.encodeJsonValue(value.email);
    output["accepted"] = runtime.encodeJsonValue(value.accepted);
    if (value.nickname !== undefined) {
        if (value.nickname === null) throw new TypeError("nickname cannot be null");
        output["nickname"] = runtime.encodeJsonValue(value.nickname);
    }
    if (value.comment !== undefined) {
        output["comment"] = value.comment === null ? null : runtime.encodeJsonValue(value.comment);
    }
    return output;
}

export interface IdentifiedConsent {
    consentKey: string;
    email: string;
    accepted: boolean;
    nickname?: string | undefined;
    comment?: string | null | undefined;
}

export function decodeIdentifiedConsent(value: unknown): IdentifiedConsent {
    const object = (value ?? {}) as Record<string, unknown>;
    if (object["nickname"] === null) throw new TypeError("nickname cannot be null");
    return {
        consentKey: String(object["consent_key"]),
        email: String(object["email"]),
        accepted: Boolean(object["accepted"]),
        nickname: object["nickname"] === undefined ? undefined : String(object["nickname"]),
        comment: object["comment"] == null ? null : String(object["comment"]),
    };
}

export function encodeIdentifiedConsent(value: IdentifiedConsent): unknown {
    const output: Record<string, unknown> = {};
    output["consent_key"] = runtime.encodeJsonValue(value.consentKey);
    output["email"] = runtime.encodeJsonValue(value.email);
    output["accepted"] = runtime.encodeJsonValue(value.accepted);
    if (value.nickname !== undefined) {
        if (value.nickname === null) throw new TypeError("nickname cannot be null");
        output["nickname"] = runtime.encodeJsonValue(value.nickname);
    }
    if (value.comment !== undefined) {
        output["comment"] = value.comment === null ? null : runtime.encodeJsonValue(value.comment);
    }
    return output;
}

export interface IdConsent {
    consentKey: string;
}

export function decodeIdConsent(value: unknown): IdConsent {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        consentKey: String(object["consent_key"]),
    };
}

export function encodeIdConsent(value: IdConsent): unknown {
    const output: Record<string, unknown> = {};
    output["consent_key"] = runtime.encodeJsonValue(value.consentKey);
    return output;
}

export interface PatchedConsent {
    email: PatchableValue<string>;
    accepted: PatchableValue<boolean>;
    nickname?: PatchableValue<string> | undefined;
    comment?: PatchableValue<string> | null | undefined;
}

export function decodePatchedConsent(value: unknown): PatchedConsent {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        email: runtime.decodePatchableValue(object["email"], (item) => String(item)),
        accepted: runtime.decodePatchableValue(object["accepted"], (item) => Boolean(item)),
        nickname: runtime.decodePatchableValue(object["nickname"], (item) => String(item)),
        comment: runtime.decodePatchableValue(object["comment"], (item) => String(item)),
    };
}

export function encodePatchedConsent(value: PatchedConsent): unknown {
    const output: Record<string, unknown> = {};
    if (value.email !== undefined && value.email?.state !== "unmodified") {
        output["email"] = runtime.encodePatchableValue(value.email, (item) => runtime.encodeJsonValue(item));
    }
    if (value.accepted !== undefined && value.accepted?.state !== "unmodified") {
        output["accepted"] = runtime.encodePatchableValue(value.accepted, (item) => runtime.encodeJsonValue(item));
    }
    if (value.nickname !== undefined && value.nickname?.state !== "unmodified") {
        if (value.nickname === null) throw new TypeError("nickname cannot be null");
        output["nickname"] = runtime.encodePatchableValue(value.nickname, (item) => runtime.encodeJsonValue(item));
    }
    if (value.comment !== undefined && value.comment?.state !== "unmodified") {
        output["comment"] = value.comment === null ? null : runtime.encodePatchableValue(value.comment, (item) => runtime.encodeJsonValue(item));
    }
    return output;
}

export interface Structure {
    name: string;
    type_: StructureType;
}

export function decodeStructure(value: unknown): Structure {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        name: String(object["name"]),
        type_: decodeStructureType(object["type"]),
    };
}

export function encodeStructure(value: Structure): unknown {
    const output: Record<string, unknown> = {};
    output["name"] = runtime.encodeJsonValue(value.name);
    output["type"] = encodeStructureType(value.type_);
    return output;
}

export interface IdentifiedStructure {
    id: number;
    name: string;
    type_: StructureType;
    creationDate: Date;
    lastUpdateDate: Date;
}

export function decodeIdentifiedStructure(value: unknown): IdentifiedStructure {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: Number(object["id"]),
        name: String(object["name"]),
        type_: decodeStructureType(object["type"]),
        creationDate: runtime.decodeDate(object["creation_date"]),
        lastUpdateDate: runtime.decodeDate(object["last_update_date"]),
    };
}

export function encodeIdentifiedStructure(value: IdentifiedStructure): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    output["name"] = runtime.encodeJsonValue(value.name);
    output["type"] = encodeStructureType(value.type_);
    output["creation_date"] = runtime.encodeJsonValue(value.creationDate);
    output["last_update_date"] = runtime.encodeJsonValue(value.lastUpdateDate);
    return output;
}

export interface IdStructure {
    id: number;
}

export function decodeIdStructure(value: unknown): IdStructure {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: Number(object["id"]),
    };
}

export function encodeIdStructure(value: IdStructure): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    return output;
}

export interface PatchedStructure {
    name: PatchableValue<string>;
    type_: PatchableValue<StructureType>;
}

export function decodePatchedStructure(value: unknown): PatchedStructure {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        name: runtime.decodePatchableValue(object["name"], (item) => String(item)),
        type_: runtime.decodePatchableValue(object["type"], (item) => decodeStructureType(item)),
    };
}

export function encodePatchedStructure(value: PatchedStructure): unknown {
    const output: Record<string, unknown> = {};
    if (value.name !== undefined && value.name?.state !== "unmodified") {
        output["name"] = runtime.encodePatchableValue(value.name, (item) => runtime.encodeJsonValue(item));
    }
    if (value.type_ !== undefined && value.type_?.state !== "unmodified") {
        output["type"] = runtime.encodePatchableValue(value.type_, (item) => encodeStructureType(item));
    }
    return output;
}

export type SampleVisibility = "public" | "internal" | "private" | "__garbage__";

export function decodeSampleVisibility(value: unknown): SampleVisibility {
    const rawValue = String(value);
    switch (rawValue) {
        case "public":
        case "internal":
        case "private":
            return rawValue as SampleVisibility;
        default:
            return "__garbage__";
    }
}

export function encodeSampleVisibility(value: SampleVisibility): unknown {
    return value;
}

export interface EmailNotification {
    id: string;
    subject: string;
    body: string;
    recipients: string[];
}

export function decodeEmailNotification(value: unknown): EmailNotification {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: String(object["id"]),
        subject: String(object["subject"]),
        body: String(object["body"]),
        recipients: ((object["recipients"] ?? []) as unknown[]).map((item) => String(item)),
    };
}

export function encodeEmailNotification(value: EmailNotification): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    output["subject"] = runtime.encodeJsonValue(value.subject);
    output["body"] = runtime.encodeJsonValue(value.body);
    output["recipients"] = value.recipients.map((item) => runtime.encodeJsonValue(item));
    return output;
}

export function checkEmailNotification(value: unknown, path: string): void {
    runtime.checkJsonObject(value, path, {
        "id": runtime.checkJsonString,
        "subject": runtime.checkJsonString,
        "body": runtime.checkJsonString,
        "recipients": runtime.checkJsonArray(runtime.checkJsonString),
    });
}

export interface PushNotification {
    id: string;
    title: string;
    body: string;
    customData: Record<string, string | null>;
}

export function decodePushNotification(value: unknown): PushNotification {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: String(object["id"]),
        title: String(object["title"]),
        body: String(object["body"]),
        customData: Object.fromEntries(Object.entries((object["custom_data"] ?? {}) as Record<string, unknown>).map(([key, item]) => [key, item == null ? null : String(item)])),
    };
}

export function encodePushNotification(value: PushNotification): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    output["title"] = runtime.encodeJsonValue(value.title);
    output["body"] = runtime.encodeJsonValue(value.body);
    output["custom_data"] = Object.fromEntries(Object.entries(value.customData).map(([key, item]) => [key, item == null ? null : runtime.encodeJsonValue(item)]));
    return output;
}

export function checkPushNotification(value: unknown, path: string): void {
    runtime.checkJsonObject(value, path, {
        "id": runtime.checkJsonString,
        "title": runtime.checkJsonString,
        "body": runtime.checkJsonString,
        "custom_data": runtime.checkJsonMap(runtime.checkJsonNullable(runtime.checkJsonString)),
    });
}

export type NotificationEnvelope =
    | { objectType: "email"; payload: EmailNotification;
visibility: SampleVisibility;
sentAt?: Date | null | undefined; }
    | { objectType: "push"; payload: PushNotification;
visibility: SampleVisibility;
sentAt?: Date | null | undefined; }
    | { objectType: "__garbage__"; rawValue: unknown };

export function decodeNotificationEnvelope(value: unknown): NotificationEnvelope {
    checkNotificationEnvelope(value, "NotificationEnvelope");
    const object = (value ?? {}) as Record<string, unknown>;
    const objectType = object["channel"];
    switch (objectType) {
    case "email":

        return {
            objectType: "email",
            payload: decodeEmailNotification((object["payload"] ?? object["data"])),
            visibility: decodeSampleVisibility(object["visibility"]),
            sentAt: object["sent_at"] == null ? null : runtime.decodeDate(object["sent_at"]),
        };
    case "push":

        return {
            objectType: "push",
            payload: decodePushNotification((object["payload"] ?? object["data"])),
            visibility: decodeSampleVisibility(object["visibility"]),
            sentAt: object["sent_at"] == null ? null : runtime.decodeDate(object["sent_at"]),
        };
        default:
            if (typeof objectType !== "string") {
                throw new Error("NotificationEnvelope has no text discriminator");
            }
            return { objectType: "__garbage__", rawValue: value };
    }
}

export function encodeNotificationEnvelope(value: NotificationEnvelope): unknown {
    if (value.objectType === "__garbage__") {
        return value.rawValue;
    }
    const output: Record<string, unknown> = {};
    switch (value.objectType) {
    case "email":
        output["channel"] = value.objectType;
        output["visibility"] = encodeSampleVisibility(value.visibility);
        if (value.sentAt !== undefined) {
            output["sent_at"] = value.sentAt === null ? null : runtime.encodeJsonValue(value.sentAt);
        }
        output["payload"] = encodeEmailNotification(value.payload);
        return output;
    case "push":
        output["channel"] = value.objectType;
        output["visibility"] = encodeSampleVisibility(value.visibility);
        if (value.sentAt !== undefined) {
            output["sent_at"] = value.sentAt === null ? null : runtime.encodeJsonValue(value.sentAt);
        }
        output["payload"] = encodePushNotification(value.payload);
        return output;
    }
}

export function checkNotificationEnvelope(value: unknown, path: string): void {
    const object = runtime.checkJsonObject(value, path, {});
    switch (object["channel"]) {
        case "email":
            checkEmailNotification(object["payload"] ?? object["data"], path + ".payload");
            break;
        case "push":
            checkPushNotification(object["payload"] ?? object["data"], path + ".payload");
            break;
        default:
            // Unknown discriminators are left to the decoder.
            return;
    }
    runtime.checkJsonObject(value, path, {
        "visibility": runtime.checkJsonString,
        "sent_at": runtime.checkJsonNullable(runtime.checkJsonString),
    });
}

export interface PrimitiveMatrix {
    uuid: string;
    title: string;
    count: number;
    largeCount: number;
    mediumCount: number;
    smallCount: number;
    tinyCount: number;
    unsignedCount: number;
    unsignedLargeCount: number;
    unsignedMediumCount: number;
    unsignedSmallCount: number;
    unsignedTinyCount: number;
    ratio: number;
    enabled: boolean;
    createdAt: Date;
    businessDate: string;
    businessTime: string;
    callbackUrl?: URL | null | undefined;
    payload: ArrayBuffer;
    metadata: Record<string, string | null>;
    aliases: string[];
    steps: number[];
    visibility: SampleVisibility;
    score: SampleScore;
    audit: AuditStamp;
    related: NamedObject[];
    externalWindow: DateInterval;
    archived: boolean;
}

export function decodePrimitiveMatrix(value: unknown): PrimitiveMatrix {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        uuid: String(object["uuid"]),
        title: String(object["title"]),
        count: Number(object["count"]),
        largeCount: Number(object["large_count"]),
        mediumCount: Number(object["medium_count"]),
        smallCount: Number(object["small_count"]),
        tinyCount: Number(object["tiny_count"]),
        unsignedCount: Number(object["unsigned_count"]),
        unsignedLargeCount: Number(object["unsigned_large_count"]),
        unsignedMediumCount: Number(object["unsigned_medium_count"]),
        unsignedSmallCount: Number(object["unsigned_small_count"]),
        unsignedTinyCount: Number(object["unsigned_tiny_count"]),
        ratio: Number(object["ratio"]),
        enabled: Boolean(object["enabled"]),
        createdAt: runtime.decodeDate(object["created_at"]),
        businessDate: String(object["business_date"]),
        businessTime: String(object["business_time"]),
        callbackUrl: object["callback_url"] == null ? null : runtime.decodeUrl(object["callback_url"]),
        payload: runtime.decodeArrayBuffer(object["payload"]),
        metadata: Object.fromEntries(Object.entries((object["metadata"] ?? {}) as Record<string, unknown>).map(([key, item]) => [key, item == null ? null : String(item)])),
        aliases: ((object["aliases"] ?? []) as unknown[]).map((item) => String(item)),
        steps: ((object["steps"] ?? []) as unknown[]).map((item) => Number(item)),
        visibility: decodeSampleVisibility(object["visibility"]),
        score: decodeSampleScore(object["score"]),
        audit: decodeAuditStamp(object["audit"]),
        related: ((object["related"] ?? []) as unknown[]).map((item) => decodeNamedObject(item)),
        externalWindow: object["external_window"] as DateInterval,
        archived: Boolean(object["archived"]),
    };
}

export function encodePrimitiveMatrix(value: PrimitiveMatrix): unknown {
    const output: Record<string, unknown> = {};
    output["uuid"] = runtime.encodeJsonValue(value.uuid);
    output["title"] = runtime.encodeJsonValue(value.title);
    output["count"] = runtime.encodeJsonValue(value.count);
    output["large_count"] = runtime.encodeJsonValue(value.largeCount);
    output["medium_count"] = runtime.encodeJsonValue(value.mediumCount);
    output["small_count"] = runtime.encodeJsonValue(value.smallCount);
    output["tiny_count"] = runtime.encodeJsonValue(value.tinyCount);
    output["unsigned_count"] = runtime.encodeJsonValue(value.unsignedCount);
    output["unsigned_large_count"] = runtime.encodeJsonValue(value.unsignedLargeCount);
    output["unsigned_medium_count"] = runtime.encodeJsonValue(value.unsignedMediumCount);
    output["unsigned_small_count"] = runtime.encodeJsonValue(value.unsignedSmallCount);
    output["unsigned_tiny_count"] = runtime.encodeJsonValue(value.unsignedTinyCount);
    output["ratio"] = runtime.encodeJsonValue(value.ratio);
    output["enabled"] = runtime.encodeJsonValue(value.enabled);
    output["created_at"] = runtime.encodeJsonValue(value.createdAt);
    output["business_date"] = runtime.encodeJsonValue(value.businessDate);
    output["business_time"] = runtime.encodeJsonValue(value.businessTime);
    if (value.callbackUrl !== undefined) {
        output["callback_url"] = value.callbackUrl === null ? null : runtime.encodeJsonValue(value.callbackUrl);
    }
    output["payload"] = runtime.encodeJsonValue(value.payload);
    output["metadata"] = Object.fromEntries(Object.entries(value.metadata).map(([key, item]) => [key, item == null ? null : runtime.encodeJsonValue(item)]));
    output["aliases"] = value.aliases.map((item) => runtime.encodeJsonValue(item));
    output["steps"] = value.steps.map((item) => runtime.encodeJsonValue(item));
    output["visibility"] = encodeSampleVisibility(value.visibility);
    output["score"] = encodeSampleScore(value.score);
    output["audit"] = encodeAuditStamp(value.audit);
    output["related"] = value.related.map((item) => encodeNamedObject(item));
    output["external_window"] = value.externalWindow;
    output["archived"] = runtime.encodeJsonValue(value.archived);
    return output;
}

export type SampleScore = 10 | 50 | 100;

export function decodeSampleScore(value: unknown): SampleScore {
    const rawValue = Number(value);
    switch (rawValue) {
        case 10:
        case 50:
        case 100:
            return rawValue as SampleScore;
        default:
            throw new Error(`Unknown SampleScore value: ${String(value)}`);
    }
}

export function encodeSampleScore(value: SampleScore): unknown {
    return value;
}

export interface UploadReceipt {
    uploadId: string;
    bytes: number;
    state: UploadState;
}

export function decodeUploadReceipt(value: unknown): UploadReceipt {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        uploadId: String(object["upload_id"]),
        bytes: Number(object["bytes"]),
        state: decodeUploadState(object["state"]),
    };
}

export function encodeUploadReceipt(value: UploadReceipt): unknown {
    const output: Record<string, unknown> = {};
    output["upload_id"] = runtime.encodeJsonValue(value.uploadId);
    output["bytes"] = runtime.encodeJsonValue(value.bytes);
    output["state"] = encodeUploadState(value.state);
    return output;
}

export type UploadState = "queued" | "stored" | "scanned";

export function decodeUploadState(value: unknown): UploadState {
    const rawValue = String(value);
    switch (rawValue) {
        case "queued":
        case "stored":
        case "scanned":
            return rawValue as UploadState;
        default:
            throw new Error(`Unknown UploadState value: ${String(value)}`);
    }
}

export function encodeUploadState(value: UploadState): unknown {
    return value;
}

export interface DeleteReceiptRequest {
    uploadIds: string[];
    reason?: string | null | undefined;
}

export function decodeDeleteReceiptRequest(value: unknown): DeleteReceiptRequest {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        uploadIds: ((object["upload_ids"] ?? []) as unknown[]).map((item) => String(item)),
        reason: object["reason"] == null ? null : String(object["reason"]),
    };
}

export function encodeDeleteReceiptRequest(value: DeleteReceiptRequest): unknown {
    const output: Record<string, unknown> = {};
    output["upload_ids"] = value.uploadIds.map((item) => runtime.encodeJsonValue(item));
    if (value.reason !== undefined) {
        output["reason"] = value.reason === null ? null : runtime.encodeJsonValue(value.reason);
    }
    return output;
}

export interface ReportRequest {
    query: string;
    rowLimit?: number | null | undefined;
}

export function decodeReportRequest(value: unknown): ReportRequest {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        query: String(object["query"]),
        rowLimit: object["row_limit"] == null ? null : Number(object["row_limit"]),
    };
}

export function encodeReportRequest(value: ReportRequest): unknown {
    const output: Record<string, unknown> = {};
    output["query"] = runtime.encodeJsonValue(value.query);
    if (value.rowLimit !== undefined) {
        output["row_limit"] = value.rowLimit === null ? null : runtime.encodeJsonValue(value.rowLimit);
    }
    return output;
}

export interface ReportProgress {
    percent: number;
}

export function decodeReportProgress(value: unknown): ReportProgress {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        percent: Number(object["percent"]),
    };
}

export function encodeReportProgress(value: ReportProgress): unknown {
    const output: Record<string, unknown> = {};
    output["percent"] = runtime.encodeJsonValue(value.percent);
    return output;
}

export function checkReportProgress(value: unknown, path: string): void {
    runtime.checkJsonObject(value, path, {
        "percent": runtime.checkJsonNumber,
    });
}

export interface ReportRow {
    index: number;
    value: string;
}

export function decodeReportRow(value: unknown): ReportRow {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        index: Number(object["index"]),
        value: String(object["value"]),
    };
}

export function encodeReportRow(value: ReportRow): unknown {
    const output: Record<string, unknown> = {};
    output["index"] = runtime.encodeJsonValue(value.index);
    output["value"] = runtime.encodeJsonValue(value.value);
    return output;
}

export function checkReportRow(value: unknown, path: string): void {
    runtime.checkJsonObject(value, path, {
        "index": runtime.checkJsonNumber,
        "value": runtime.checkJsonString,
    });
}

export interface ReportSummary {
    rowCount: number;
    completedAt: Date;
}

export function decodeReportSummary(value: unknown): ReportSummary {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        rowCount: Number(object["row_count"]),
        completedAt: runtime.decodeDate(object["completed_at"]),
    };
}

export function encodeReportSummary(value: ReportSummary): unknown {
    const output: Record<string, unknown> = {};
    output["row_count"] = runtime.encodeJsonValue(value.rowCount);
    output["completed_at"] = runtime.encodeJsonValue(value.completedAt);
    return output;
}

export function checkReportSummary(value: unknown, path: string): void {
    runtime.checkJsonObject(value, path, {
        "row_count": runtime.checkJsonNumber,
        "completed_at": runtime.checkJsonString,
    });
}

export interface ReportFailure {
    code: string;
    message: string;
}

export function decodeReportFailure(value: unknown): ReportFailure {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        code: String(object["code"]),
        message: String(object["message"]),
    };
}

export function encodeReportFailure(value: ReportFailure): unknown {
    const output: Record<string, unknown> = {};
    output["code"] = runtime.encodeJsonValue(value.code);
    output["message"] = runtime.encodeJsonValue(value.message);
    return output;
}

export function checkReportFailure(value: unknown, path: string): void {
    runtime.checkJsonObject(value, path, {
        "code": runtime.checkJsonString,
        "message": runtime.checkJsonString,
    });
}

export interface ChatDraft {
    requestId: string;
    text: string;
}

export function decodeChatDraft(value: unknown): ChatDraft {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        requestId: String(object["request_id"]),
        text: String(object["text"]),
    };
}

export function encodeChatDraft(value: ChatDraft): unknown {
    const output: Record<string, unknown> = {};
    output["request_id"] = runtime.encodeJsonValue(value.requestId);
    output["text"] = runtime.encodeJsonValue(value.text);
    return output;
}

export interface ChatReceipt {
    requestId: string;
    messageId: string;
}

export function decodeChatReceipt(value: unknown): ChatReceipt {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        requestId: String(object["request_id"]),
        messageId: String(object["message_id"]),
    };
}

export function encodeChatReceipt(value: ChatReceipt): unknown {
    const output: Record<string, unknown> = {};
    output["request_id"] = runtime.encodeJsonValue(value.requestId);
    output["message_id"] = runtime.encodeJsonValue(value.messageId);
    return output;
}

export function checkChatReceipt(value: unknown, path: string): void {
    runtime.checkJsonObject(value, path, {
        "request_id": runtime.checkJsonString,
        "message_id": runtime.checkJsonString,
    });
}

export interface ChatRejection {
    requestId: string;
    reason: string;
}

export function decodeChatRejection(value: unknown): ChatRejection {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        requestId: String(object["request_id"]),
        reason: String(object["reason"]),
    };
}

export function encodeChatRejection(value: ChatRejection): unknown {
    const output: Record<string, unknown> = {};
    output["request_id"] = runtime.encodeJsonValue(value.requestId);
    output["reason"] = runtime.encodeJsonValue(value.reason);
    return output;
}

export function checkChatRejection(value: unknown, path: string): void {
    runtime.checkJsonObject(value, path, {
        "request_id": runtime.checkJsonString,
        "reason": runtime.checkJsonString,
    });
}

export interface ChatMessage {
    messageId: string;
    author: string;
    text: string;
    sentAt: Date;
}

export function decodeChatMessage(value: unknown): ChatMessage {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        messageId: String(object["message_id"]),
        author: String(object["author"]),
        text: String(object["text"]),
        sentAt: runtime.decodeDate(object["sent_at"]),
    };
}

export function encodeChatMessage(value: ChatMessage): unknown {
    const output: Record<string, unknown> = {};
    output["message_id"] = runtime.encodeJsonValue(value.messageId);
    output["author"] = runtime.encodeJsonValue(value.author);
    output["text"] = runtime.encodeJsonValue(value.text);
    output["sent_at"] = runtime.encodeJsonValue(value.sentAt);
    return output;
}

export function checkChatMessage(value: unknown, path: string): void {
    runtime.checkJsonObject(value, path, {
        "message_id": runtime.checkJsonString,
        "author": runtime.checkJsonString,
        "text": runtime.checkJsonString,
        "sent_at": runtime.checkJsonString,
    });
}

export interface ChatMember {
    nickname: string;
}

export function decodeChatMember(value: unknown): ChatMember {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        nickname: String(object["nickname"]),
    };
}

export function encodeChatMember(value: ChatMember): unknown {
    const output: Record<string, unknown> = {};
    output["nickname"] = runtime.encodeJsonValue(value.nickname);
    return output;
}

export function checkChatMember(value: unknown, path: string): void {
    runtime.checkJsonObject(value, path, {
        "nickname": runtime.checkJsonString,
    });
}

export interface DateEcho {
    dates: Date[];
}

export function decodeDateEcho(value: unknown): DateEcho {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        dates: ((object["dates"] ?? []) as unknown[]).map((item) => runtime.decodeDate(item)),
    };
}

export function encodeDateEcho(value: DateEcho): unknown {
    const output: Record<string, unknown> = {};
    output["dates"] = value.dates.map((item) => runtime.encodeJsonValue(item));
    return output;
}

export interface ValueEcho {
    pathNumbers: number[];
    count: number;
    signed?: number | null | undefined;
    unsigned?: number | null | undefined;
    wide?: number | null | undefined;
    whole?: number | null | undefined;
    flag?: boolean | null | undefined;
    visibility?: SampleVisibility | null | undefined;
    text?: string | null | undefined;
    filterName?: string | null | undefined;
    numbers?: number[] | null | undefined;
    unsignedNumbers?: number[] | null | undefined;
    texts?: string[] | null | undefined;
    defaulted?: string[] | null | undefined;
    headerNumber?: number | null | undefined;
    headerText?: string | null | undefined;
    headerNumbers?: number[] | null | undefined;
    headerTexts?: string[] | null | undefined;
    cookieNumber?: number | null | undefined;
    cookieNumbers?: number[] | null | undefined;
}

export function decodeValueEcho(value: unknown): ValueEcho {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        pathNumbers: ((object["path_numbers"] ?? []) as unknown[]).map((item) => Number(item)),
        count: Number(object["count"]),
        signed: object["signed"] == null ? null : Number(object["signed"]),
        unsigned: object["unsigned"] == null ? null : Number(object["unsigned"]),
        wide: object["wide"] == null ? null : Number(object["wide"]),
        whole: object["whole"] == null ? null : Number(object["whole"]),
        flag: object["flag"] == null ? null : Boolean(object["flag"]),
        visibility: object["visibility"] == null ? null : decodeSampleVisibility(object["visibility"]),
        text: object["text"] == null ? null : String(object["text"]),
        filterName: object["filter_name"] == null ? null : String(object["filter_name"]),
        numbers: object["numbers"] == null ? null : ((object["numbers"] ?? []) as unknown[]).map((item) => Number(item)),
        unsignedNumbers: object["unsigned_numbers"] == null ? null : ((object["unsigned_numbers"] ?? []) as unknown[]).map((item) => Number(item)),
        texts: object["texts"] == null ? null : ((object["texts"] ?? []) as unknown[]).map((item) => String(item)),
        defaulted: object["defaulted"] == null ? null : ((object["defaulted"] ?? []) as unknown[]).map((item) => String(item)),
        headerNumber: object["header_number"] == null ? null : Number(object["header_number"]),
        headerText: object["header_text"] == null ? null : String(object["header_text"]),
        headerNumbers: object["header_numbers"] == null ? null : ((object["header_numbers"] ?? []) as unknown[]).map((item) => Number(item)),
        headerTexts: object["header_texts"] == null ? null : ((object["header_texts"] ?? []) as unknown[]).map((item) => String(item)),
        cookieNumber: object["cookie_number"] == null ? null : Number(object["cookie_number"]),
        cookieNumbers: object["cookie_numbers"] == null ? null : ((object["cookie_numbers"] ?? []) as unknown[]).map((item) => Number(item)),
    };
}

export function encodeValueEcho(value: ValueEcho): unknown {
    const output: Record<string, unknown> = {};
    output["path_numbers"] = value.pathNumbers.map((item) => runtime.encodeJsonValue(item));
    output["count"] = runtime.encodeJsonValue(value.count);
    if (value.signed !== undefined) {
        output["signed"] = value.signed === null ? null : runtime.encodeJsonValue(value.signed);
    }
    if (value.unsigned !== undefined) {
        output["unsigned"] = value.unsigned === null ? null : runtime.encodeJsonValue(value.unsigned);
    }
    if (value.wide !== undefined) {
        output["wide"] = value.wide === null ? null : runtime.encodeJsonValue(value.wide);
    }
    if (value.whole !== undefined) {
        output["whole"] = value.whole === null ? null : runtime.encodeJsonValue(value.whole);
    }
    if (value.flag !== undefined) {
        output["flag"] = value.flag === null ? null : runtime.encodeJsonValue(value.flag);
    }
    if (value.visibility !== undefined) {
        output["visibility"] = value.visibility === null ? null : encodeSampleVisibility(value.visibility);
    }
    if (value.text !== undefined) {
        output["text"] = value.text === null ? null : runtime.encodeJsonValue(value.text);
    }
    if (value.filterName !== undefined) {
        output["filter_name"] = value.filterName === null ? null : runtime.encodeJsonValue(value.filterName);
    }
    if (value.numbers !== undefined) {
        output["numbers"] = value.numbers === null ? null : value.numbers.map((item) => runtime.encodeJsonValue(item));
    }
    if (value.unsignedNumbers !== undefined) {
        output["unsigned_numbers"] = value.unsignedNumbers === null ? null : value.unsignedNumbers.map((item) => runtime.encodeJsonValue(item));
    }
    if (value.texts !== undefined) {
        output["texts"] = value.texts === null ? null : value.texts.map((item) => runtime.encodeJsonValue(item));
    }
    if (value.defaulted !== undefined) {
        output["defaulted"] = value.defaulted === null ? null : value.defaulted.map((item) => runtime.encodeJsonValue(item));
    }
    if (value.headerNumber !== undefined) {
        output["header_number"] = value.headerNumber === null ? null : runtime.encodeJsonValue(value.headerNumber);
    }
    if (value.headerText !== undefined) {
        output["header_text"] = value.headerText === null ? null : runtime.encodeJsonValue(value.headerText);
    }
    if (value.headerNumbers !== undefined) {
        output["header_numbers"] = value.headerNumbers === null ? null : value.headerNumbers.map((item) => runtime.encodeJsonValue(item));
    }
    if (value.headerTexts !== undefined) {
        output["header_texts"] = value.headerTexts === null ? null : value.headerTexts.map((item) => runtime.encodeJsonValue(item));
    }
    if (value.cookieNumber !== undefined) {
        output["cookie_number"] = value.cookieNumber === null ? null : runtime.encodeJsonValue(value.cookieNumber);
    }
    if (value.cookieNumbers !== undefined) {
        output["cookie_numbers"] = value.cookieNumbers === null ? null : value.cookieNumbers.map((item) => runtime.encodeJsonValue(item));
    }
    return output;
}

export interface TimeEcho {
    days: string[];
    times: string[];
}

export function decodeTimeEcho(value: unknown): TimeEcho {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        days: ((object["days"] ?? []) as unknown[]).map((item) => String(item)),
        times: ((object["times"] ?? []) as unknown[]).map((item) => String(item)),
    };
}

export function encodeTimeEcho(value: TimeEcho): unknown {
    const output: Record<string, unknown> = {};
    output["days"] = value.days.map((item) => runtime.encodeJsonValue(item));
    output["times"] = value.times.map((item) => runtime.encodeJsonValue(item));
    return output;
}

export interface RouteEcho {
    operation: string;
    values: string[];
}

export function decodeRouteEcho(value: unknown): RouteEcho {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        operation: String(object["operation"]),
        values: ((object["values"] ?? []) as unknown[]).map((item) => String(item)),
    };
}

export function encodeRouteEcho(value: RouteEcho): unknown {
    const output: Record<string, unknown> = {};
    output["operation"] = runtime.encodeJsonValue(value.operation);
    output["values"] = value.values.map((item) => runtime.encodeJsonValue(item));
    return output;
}

export interface NoteText {
    text: string;
}

export function decodeNoteText(value: unknown): NoteText {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        text: String(object["text"]),
    };
}

export function encodeNoteText(value: NoteText): unknown {
    const output: Record<string, unknown> = {};
    output["text"] = runtime.encodeJsonValue(value.text);
    return output;
}

export function checkNoteText(value: unknown, path: string): void {
    runtime.checkJsonObject(value, path, {
        "text": runtime.checkJsonString,
    });
}

export type ExtraNote =
    | { objectType: "text"; payload: NoteText; }
    | { objectType: "__garbage__"; rawValue: unknown };

export function decodeExtraNote(value: unknown): ExtraNote {
    checkExtraNote(value, "ExtraNote");
    const object = (value ?? {}) as Record<string, unknown>;
    const objectType = object["kind"];
    switch (objectType) {
    case "text":

        return {
            objectType: "text",
            payload: decodeNoteText((object["extra"] ?? object["extra"])),

        };
        default:
            if (typeof objectType !== "string") {
                throw new Error("ExtraNote has no text discriminator");
            }
            return { objectType: "__garbage__", rawValue: value };
    }
}

export function encodeExtraNote(value: ExtraNote): unknown {
    if (value.objectType === "__garbage__") {
        return value.rawValue;
    }
    const output: Record<string, unknown> = {};
    switch (value.objectType) {
    case "text":
        output["kind"] = value.objectType;

        output["extra"] = encodeNoteText(value.payload);
        return output;
    }
}

export function checkExtraNote(value: unknown, path: string): void {
    const object = runtime.checkJsonObject(value, path, {});
    switch (object["kind"]) {
        case "text":
            checkNoteText(object["extra"] ?? object["extra"], path + ".extra");
            break;
        default:
            // Unknown discriminators are left to the decoder.
            return;
    }
}

export type SameNote =
    | { objectType: "text"; payload: NoteText;
author: string; };

export function decodeSameNote(value: unknown): SameNote {
    checkSameNote(value, "SameNote");
    const object = (value ?? {}) as Record<string, unknown>;
    const objectType = object["kind"];
    switch (objectType) {
    case "text":

        return {
            objectType: "text",
            payload: decodeNoteText((object["data"] ?? object["data"])),
            author: String(object["author"]),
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
        output["author"] = runtime.encodeJsonValue(value.author);
        output["data"] = encodeNoteText(value.payload);
        return output;
    }
}

export function checkSameNote(value: unknown, path: string): void {
    const object = runtime.checkJsonObject(value, path, {});
    switch (object["kind"]) {
        case "text":
            checkNoteText(object["data"] ?? object["data"], path + ".data");
            break;
        default:
            // Unknown discriminators are left to the decoder.
            return;
    }
    runtime.checkJsonObject(value, path, {
        "author": runtime.checkJsonString,
    });
}

export interface NotePair {
    extra: ExtraNote;
    same: SameNote;
}

export function decodeNotePair(value: unknown): NotePair {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        extra: decodeExtraNote(object["extra"]),
        same: decodeSameNote(object["same"]),
    };
}

export function encodeNotePair(value: NotePair): unknown {
    const output: Record<string, unknown> = {};
    output["extra"] = encodeExtraNote(value.extra);
    output["same"] = encodeSameNote(value.same);
    return output;
}

export interface AgreementClause {
    accepted: boolean;
}

export function decodeAgreementClause(value: unknown): AgreementClause {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        accepted: Boolean(object["accepted"]),
    };
}

export function encodeAgreementClause(value: AgreementClause): unknown {
    const output: Record<string, unknown> = {};
    output["accepted"] = runtime.encodeJsonValue(value.accepted);
    return output;
}

export function checkAgreementClause(value: unknown, path: string): void {
    runtime.checkJsonObject(value, path, {
        "accepted": runtime.checkJsonBoolean,
    });
}

export type AgreementSignature =
    | { objectType: "digital"; payload: AgreementClause;
legal: boolean;
expired?: boolean | null | undefined; }
    | { objectType: "__garbage__"; rawValue: unknown };

export function decodeAgreementSignature(value: unknown): AgreementSignature {
    checkAgreementSignature(value, "AgreementSignature");
    const object = (value ?? {}) as Record<string, unknown>;
    const objectType = object["kind"];
    switch (objectType) {
    case "digital":

        return {
            objectType: "digital",
            payload: decodeAgreementClause((object["clause"] ?? object["extra"])),
            legal: Boolean(object["legal"]),
            expired: object["expired"] == null ? null : Boolean(object["expired"]),
        };
        default:
            if (typeof objectType !== "string") {
                throw new Error("AgreementSignature has no text discriminator");
            }
            return { objectType: "__garbage__", rawValue: value };
    }
}

export function encodeAgreementSignature(value: AgreementSignature): unknown {
    if (value.objectType === "__garbage__") {
        return value.rawValue;
    }
    const output: Record<string, unknown> = {};
    switch (value.objectType) {
    case "digital":
        output["kind"] = value.objectType;
        output["legal"] = runtime.encodeJsonValue(value.legal);
        if (value.expired !== undefined) {
            output["expired"] = value.expired === null ? null : runtime.encodeJsonValue(value.expired);
        }
        output["clause"] = encodeAgreementClause(value.payload);
        return output;
    }
}

export function checkAgreementSignature(value: unknown, path: string): void {
    const object = runtime.checkJsonObject(value, path, {});
    switch (object["kind"]) {
        case "digital":
            checkAgreementClause(object["clause"] ?? object["extra"], path + ".clause");
            break;
        default:
            // Unknown discriminators are left to the decoder.
            return;
    }
    runtime.checkJsonObject(value, path, {
        "legal": runtime.checkJsonBoolean,
        "expired": runtime.checkJsonNullable(runtime.checkJsonBoolean),
    });
}

export interface Agreement {
    termsAccepted: boolean;
    withdrawn?: boolean | null | undefined;
    clause?: AgreementClause | null | undefined;
    clauses?: AgreementClause[] | null | undefined;
    signature?: AgreementSignature | null | undefined;
}

export function decodeAgreement(value: unknown): Agreement {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        termsAccepted: Boolean(object["terms_accepted"]),
        withdrawn: object["withdrawn"] == null ? null : Boolean(object["withdrawn"]),
        clause: object["clause"] == null ? null : decodeAgreementClause(object["clause"]),
        clauses: object["clauses"] == null ? null : ((object["clauses"] ?? []) as unknown[]).map((item) => decodeAgreementClause(item)),
        signature: object["signature"] == null ? null : decodeAgreementSignature(object["signature"]),
    };
}

export function encodeAgreement(value: Agreement): unknown {
    const output: Record<string, unknown> = {};
    output["terms_accepted"] = runtime.encodeJsonValue(value.termsAccepted);
    if (value.withdrawn !== undefined) {
        output["withdrawn"] = value.withdrawn === null ? null : runtime.encodeJsonValue(value.withdrawn);
    }
    if (value.clause !== undefined) {
        output["clause"] = value.clause === null ? null : encodeAgreementClause(value.clause);
    }
    if (value.clauses !== undefined) {
        output["clauses"] = value.clauses === null ? null : value.clauses.map((item) => encodeAgreementClause(item));
    }
    if (value.signature !== undefined) {
        output["signature"] = value.signature === null ? null : encodeAgreementSignature(value.signature);
    }
    return output;
}

export interface ApiMeta {
    majors: number[];
}

export function decodeApiMeta(value: unknown): ApiMeta {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        majors: ((object["majors"] ?? []) as unknown[]).map((item) => Number(item)),
    };
}

export function encodeApiMeta(value: ApiMeta): unknown {
    const output: Record<string, unknown> = {};
    output["majors"] = value.majors.map((item) => runtime.encodeJsonValue(item));
    return output;
}

export interface ProductCategory {
    id: string;
    name: string;
}

export function decodeProductCategory(value: unknown): ProductCategory {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: String(object["id"]),
        name: String(object["name"]),
    };
}

export function encodeProductCategory(value: ProductCategory): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    output["name"] = runtime.encodeJsonValue(value.name);
    return output;
}

export interface Product {
    id: string;
    title: string;
    price: Money;
}

export function decodeProduct(value: unknown): Product {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: String(object["id"]),
        title: String(object["title"]),
        price: decodeMoney(object["price"]),
    };
}

export function encodeProduct(value: Product): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    output["title"] = runtime.encodeJsonValue(value.title);
    output["price"] = encodeMoney(value.price);
    return output;
}

export interface Money {
    amount: string;
    currency: string;
}

export function decodeMoney(value: unknown): Money {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        amount: String(object["amount"]),
        currency: String(object["currency"]),
    };
}

export function encodeMoney(value: Money): unknown {
    const output: Record<string, unknown> = {};
    output["amount"] = runtime.encodeJsonValue(value.amount);
    output["currency"] = runtime.encodeJsonValue(value.currency);
    return output;
}

export type TenantStatus = "trial" | "active" | "suspended" | "__garbage__";

export function decodeTenantStatus(value: unknown): TenantStatus {
    const rawValue = String(value);
    switch (rawValue) {
        case "trial":
        case "active":
        case "suspended":
            return rawValue as TenantStatus;
        default:
            return "__garbage__";
    }
}

export function encodeTenantStatus(value: TenantStatus): unknown {
    return value;
}

export interface PatchedProject {
    name: PatchableValue<string>;
    status: PatchableValue<TenantStatus>;
    owners: PatchableValue<NamedObject[]>;
    labels: PatchableValue<Record<string, string | null>>;
}

export function decodePatchedProject(value: unknown): PatchedProject {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        name: runtime.decodePatchableValue(object["name"], (item) => String(item)),
        status: runtime.decodePatchableValue(object["status"], (item) => decodeTenantStatus(item)),
        owners: runtime.decodePatchableValue(object["owners"], (item) => ((item ?? []) as unknown[]).map((item) => decodeNamedObject(item))),
        labels: runtime.decodePatchableValue(object["labels"], (item) => Object.fromEntries(Object.entries((item ?? {}) as Record<string, unknown>).map(([key, item]) => [key, item == null ? null : String(item)]))),
    };
}

export function encodePatchedProject(value: PatchedProject): unknown {
    const output: Record<string, unknown> = {};
    if (value.name !== undefined && value.name?.state !== "unmodified") {
        output["name"] = runtime.encodePatchableValue(value.name, (item) => runtime.encodeJsonValue(item));
    }
    if (value.status !== undefined && value.status?.state !== "unmodified") {
        output["status"] = runtime.encodePatchableValue(value.status, (item) => encodeTenantStatus(item));
    }
    if (value.owners !== undefined && value.owners?.state !== "unmodified") {
        output["owners"] = runtime.encodePatchableValue(value.owners, (item) => item.map((item) => encodeNamedObject(item)));
    }
    if (value.labels !== undefined && value.labels?.state !== "unmodified") {
        output["labels"] = runtime.encodePatchableValue(value.labels, (item) => Object.fromEntries(Object.entries(item).map(([key, item]) => [key, item == null ? null : runtime.encodeJsonValue(item)])));
    }
    return output;
}

export interface Project {
    name: string;
    status: TenantStatus;
    owners: NamedObject[];
    labels: Record<string, string | null>;
}

export function decodeProject(value: unknown): Project {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        name: String(object["name"]),
        status: decodeTenantStatus(object["status"]),
        owners: ((object["owners"] ?? []) as unknown[]).map((item) => decodeNamedObject(item)),
        labels: Object.fromEntries(Object.entries((object["labels"] ?? {}) as Record<string, unknown>).map(([key, item]) => [key, item == null ? null : String(item)])),
    };
}

export function encodeProject(value: Project): unknown {
    const output: Record<string, unknown> = {};
    output["name"] = runtime.encodeJsonValue(value.name);
    output["status"] = encodeTenantStatus(value.status);
    output["owners"] = value.owners.map((item) => encodeNamedObject(item));
    output["labels"] = Object.fromEntries(Object.entries(value.labels).map(([key, item]) => [key, item == null ? null : runtime.encodeJsonValue(item)]));
    return output;
}

export interface IdentifiedProject {
    id: string;
    name: string;
    status: TenantStatus;
    owners: NamedObject[];
    labels: Record<string, string | null>;
    creationDate: Date;
    lastUpdateDate: Date;
}

export function decodeIdentifiedProject(value: unknown): IdentifiedProject {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: String(object["id"]),
        name: String(object["name"]),
        status: decodeTenantStatus(object["status"]),
        owners: ((object["owners"] ?? []) as unknown[]).map((item) => decodeNamedObject(item)),
        labels: Object.fromEntries(Object.entries((object["labels"] ?? {}) as Record<string, unknown>).map(([key, item]) => [key, item == null ? null : String(item)])),
        creationDate: runtime.decodeDate(object["creation_date"]),
        lastUpdateDate: runtime.decodeDate(object["last_update_date"]),
    };
}

export function encodeIdentifiedProject(value: IdentifiedProject): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    output["name"] = runtime.encodeJsonValue(value.name);
    output["status"] = encodeTenantStatus(value.status);
    output["owners"] = value.owners.map((item) => encodeNamedObject(item));
    output["labels"] = Object.fromEntries(Object.entries(value.labels).map(([key, item]) => [key, item == null ? null : runtime.encodeJsonValue(item)]));
    output["creation_date"] = runtime.encodeJsonValue(value.creationDate);
    output["last_update_date"] = runtime.encodeJsonValue(value.lastUpdateDate);
    return output;
}

export interface IdProject {
    id: string;
}

export function decodeIdProject(value: unknown): IdProject {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: String(object["id"]),
    };
}

export function encodeIdProject(value: IdProject): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    return output;
}

export interface Task {
    title: string;
    details?: string | null | undefined;
    dueAt?: Date | null | undefined;
    done: boolean;
}

export function decodeTask(value: unknown): Task {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        title: String(object["title"]),
        details: object["details"] == null ? null : String(object["details"]),
        dueAt: object["due_at"] == null ? null : runtime.decodeDate(object["due_at"]),
        done: Boolean(object["done"]),
    };
}

export function encodeTask(value: Task): unknown {
    const output: Record<string, unknown> = {};
    output["title"] = runtime.encodeJsonValue(value.title);
    if (value.details !== undefined) {
        output["details"] = value.details === null ? null : runtime.encodeJsonValue(value.details);
    }
    if (value.dueAt !== undefined) {
        output["due_at"] = value.dueAt === null ? null : runtime.encodeJsonValue(value.dueAt);
    }
    output["done"] = runtime.encodeJsonValue(value.done);
    return output;
}

export interface IdentifiedTask {
    id: string;
    title: string;
    details?: string | null | undefined;
    dueAt?: Date | null | undefined;
    done: boolean;
    creationDate: Date;
    lastUpdateDate: Date;
}

export function decodeIdentifiedTask(value: unknown): IdentifiedTask {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: String(object["id"]),
        title: String(object["title"]),
        details: object["details"] == null ? null : String(object["details"]),
        dueAt: object["due_at"] == null ? null : runtime.decodeDate(object["due_at"]),
        done: Boolean(object["done"]),
        creationDate: runtime.decodeDate(object["creation_date"]),
        lastUpdateDate: runtime.decodeDate(object["last_update_date"]),
    };
}

export function encodeIdentifiedTask(value: IdentifiedTask): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    output["title"] = runtime.encodeJsonValue(value.title);
    if (value.details !== undefined) {
        output["details"] = value.details === null ? null : runtime.encodeJsonValue(value.details);
    }
    if (value.dueAt !== undefined) {
        output["due_at"] = value.dueAt === null ? null : runtime.encodeJsonValue(value.dueAt);
    }
    output["done"] = runtime.encodeJsonValue(value.done);
    output["creation_date"] = runtime.encodeJsonValue(value.creationDate);
    output["last_update_date"] = runtime.encodeJsonValue(value.lastUpdateDate);
    return output;
}

export interface IdTask {
    id: string;
}

export function decodeIdTask(value: unknown): IdTask {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: String(object["id"]),
    };
}

export function encodeIdTask(value: IdTask): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    return output;
}

export interface PatchedTask {
    title: PatchableValue<string>;
    details?: PatchableValue<string> | null | undefined;
    dueAt?: PatchableValue<Date> | null | undefined;
    done: PatchableValue<boolean>;
}

export function decodePatchedTask(value: unknown): PatchedTask {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        title: runtime.decodePatchableValue(object["title"], (item) => String(item)),
        details: runtime.decodePatchableValue(object["details"], (item) => String(item)),
        dueAt: runtime.decodePatchableValue(object["due_at"], (item) => runtime.decodeDate(item)),
        done: runtime.decodePatchableValue(object["done"], (item) => Boolean(item)),
    };
}

export function encodePatchedTask(value: PatchedTask): unknown {
    const output: Record<string, unknown> = {};
    if (value.title !== undefined && value.title?.state !== "unmodified") {
        output["title"] = runtime.encodePatchableValue(value.title, (item) => runtime.encodeJsonValue(item));
    }
    if (value.details !== undefined && value.details?.state !== "unmodified") {
        output["details"] = value.details === null ? null : runtime.encodePatchableValue(value.details, (item) => runtime.encodeJsonValue(item));
    }
    if (value.dueAt !== undefined && value.dueAt?.state !== "unmodified") {
        output["due_at"] = value.dueAt === null ? null : runtime.encodePatchableValue(value.dueAt, (item) => runtime.encodeJsonValue(item));
    }
    if (value.done !== undefined && value.done?.state !== "unmodified") {
        output["done"] = runtime.encodePatchableValue(value.done, (item) => runtime.encodeJsonValue(item));
    }
    return output;
}

export interface CompleteTaskRequest {
    completedAt: Date;
}

export function decodeCompleteTaskRequest(value: unknown): CompleteTaskRequest {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        completedAt: runtime.decodeDate(object["completed_at"]),
    };
}

export function encodeCompleteTaskRequest(value: CompleteTaskRequest): unknown {
    const output: Record<string, unknown> = {};
    output["completed_at"] = runtime.encodeJsonValue(value.completedAt);
    return output;
}
