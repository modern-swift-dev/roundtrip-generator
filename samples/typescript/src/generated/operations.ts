// Generated code. Do not edit. Generator: TypeScriptApiGenerator.

import type {
    ApiClient,
    ApiOperationResult,
    ApiRequest,
    ApiResponse,
    ChannelMessageEnvelope,
    MessageChannel,
    MultipartBody,
    PagedResults,
    ServerSentEvent,
    StreamMessage
} from "./runtime.js";
import {
    appendQueryParameter,
    checkChannelMessageData,
    checkJsonArray,
    checkJsonString,
    decodePagedResults,
    decodeStreamMessage,
    encodeFormValue,
    encodePathValue,
    makeCookieHeader,
    parseEventData
} from "./runtime.js";
import type * as Models from "./models.js";
import * as ModelCodecs from "./models.js";

export interface AdminUserCreateRequest {
    body: Models.User;
}

export interface AdminUserUpdateRequest {
    userId: number;
    body: Models.User;
}

export interface AdminUserPatchRequest {
    userId: number;
    body: Models.PatchedUser;
}

export interface AdminUserDeleteRequest {
    userId: number;
}

export interface AdminUserListRequest {
    text?: string | null | undefined;
}

export interface AdminUserGetRequest {
    userId: number;
}

export interface AdminRoleCreateRequest {
    body: Models.Role;
}

export interface AdminRoleUpdateRequest {
    roleId: number;
    body: Models.Role;
}

export interface AdminRolePatchRequest {
    roleId: number;
    body: Models.PatchedRole;
}

export interface AdminRoleDeleteRequest {
    roleId: number;
}

export interface AdminRoleListRequest {
    text?: string | null | undefined;
}

export interface AdminRoleGetRequest {
    roleId: number;
}

export interface AdminGroupCreateRequest {
    body: Models.Group;
}

export interface AdminGroupUpdateRequest {
    groupId: number;
    body: Models.Group;
}

export interface AdminGroupPatchRequest {
    groupId: number;
    body: Models.PatchedGroup;
}

export interface AdminGroupDeleteRequest {
    groupId: number;
}

export interface AdminGroupListRequest {
    text?: string | null | undefined;
}

export interface AdminGroupGetRequest {
    groupId: number;
}

export interface AdminConsentCreateRequest {
    body: Models.Consent;
}

export interface AdminConsentPatchRequest {
    consentId: string;
    body: Models.PatchedConsent;
}

export interface AdminConsentGetRequest {
    consentId: string;
}

export interface LocationStructureCreateRequest {
    body: Models.Structure;
}

export interface LocationStructureUpdateRequest {
    structureId: number;
    body: Models.Structure;
}

export interface LocationStructurePatchRequest {
    structureId: number;
    body: Models.PatchedStructure;
}

export interface LocationStructureDeleteRequest {
    structureId: number;
}

export interface LocationStructureListRequest {
    text?: string | null | undefined;
    type_: Models.StructureType[];
}

export interface LocationStructureGetRequest {
    structureId: number;
}

export interface ShowcaseSampleModelsGetMatrixRequest {
    matrixId: string;
    visible?: boolean | null | undefined;
    visibility?: Models.SampleVisibility | null | undefined;
    scores?: Models.SampleScore[] | null | undefined;
    traceId?: string | null | undefined;
    sampleSession?: string | null | undefined;
    apiKey?: string | null | undefined;
}

export interface ShowcaseSampleModelsCreateNotificationRequest {
    idempotencyKey?: string | null | undefined;
    apiKey?: string | null | undefined;
    body: Models.NotificationEnvelope;
}

export interface ShowcaseSampleModelsFollowRuntimeUrlRequest {
    requestUrl: string | URL;
    traceId?: string | null | undefined;
    sampleSession?: string | null | undefined;
    apiKey?: string | null | undefined;
}

export interface ShowcaseTransportUploadMultipartRequest {
    compress?: boolean | null | undefined;
    apiKey?: string | null | undefined;
    body: MultipartBody;
}

export interface ShowcaseTransportUploadFileRequest {
    apiKey?: string | null | undefined;
    body: Blob | File;
}

export interface ShowcaseTransportUploadBinaryRequest {
    contentMd5?: string | null | undefined;
    apiKey?: string | null | undefined;
    body: ArrayBuffer;
}

export interface ShowcaseTransportUploadImageRequest {
    apiKey?: string | null | undefined;
    contentType: `image/${string}`;
    body: ArrayBuffer;
}

export interface ShowcaseTransportDeleteWithBodyRequest {
    apiKey?: string | null | undefined;
    body: Models.DeleteReceiptRequest;
}

export interface ShowcaseEventStreamsWatchNotificationsRequest {
    channel?: string | null | undefined;
    lastEventId?: string | null | undefined;
}

export interface ShowcaseEventStreamsGenerateReportRequest {
    apiKey?: string | null | undefined;
    body: Models.ReportRequest;
}

export interface ShowcaseWebSocketsChatRequest {
    roomId: string;
    nickname?: string | null | undefined;
    clientVersion?: string | null | undefined;
    apiKey?: string | null | undefined;
}

export interface ShowcaseParametersEchoDatesRequest {
    pathDay: string;
    pathInstant: Date;
    queryDay: string;
    queryInstant?: Date | null | undefined;
    headerDay?: string | null | undefined;
    headerInstant: Date;
    cookieDay: string;
    cookieInstant?: Date | null | undefined;
}

export interface ShowcaseParametersEchoValuesRequest {
    pathNumbers: number[];
    count: number;
    signed?: number | null | undefined;
    unsigned?: number | null | undefined;
    wide?: number | null | undefined;
    whole?: number | null | undefined;
    flag?: boolean | null | undefined;
    visibility?: Models.SampleVisibility | null | undefined;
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

export interface ShowcaseParametersEchoTimesRequest {
    pathTime: string;
    queryTime: string;
    headerTime: string;
    cookieTime?: string | null | undefined;
    body: Models.TimeEcho;
}

export interface ShowcaseParametersEchoNamesRequest {
    service: string;
    values: string[];
    security: string;
    request?: string | null | undefined;
    eventStreams: string;
    client?: string | null | undefined;
    cookies: string;
    headers?: string | null | undefined;
    apiKey?: string | null | undefined;
}

export interface ShowcaseParametersEchoPartsRequest {
    apiKey?: string | null | undefined;
    body: MultipartBody;
}

export interface ShowcaseRoutesGetUserRequest {
    id: string;
}

export interface ShowcaseRoutesDeleteUserRequest {
    userId: string;
}

export interface ShowcaseRoutesListPostsRequest {
    userId: string;
}

export interface ShowcaseRoutesGetPostRequest {
    owner: string;
    id: string;
}

export interface ShowcaseRoutesGetMeRequest {

}

export interface ShowcaseRoutesGetMyTeamSectionRequest {
    section: string;
}

export interface ShowcaseRoutesGetTeamEntryRequest {
    team: string;
    kind: string;
    entry: string;
}

export interface ShowcasePathsPlainRequest {

}

export interface ShowcasePathsEncodedRequest {

}

export interface ShowcasePathsPunctuationRequest {

}

export interface ShowcasePathsPunctuationEncodedRequest {

}

export interface ShowcasePathsReservedRequest {

}

export interface ShowcasePathsQuotedRequest {

}

export interface ShowcasePathsPercentRequest {

}

export interface ShowcasePathsWildcardsRequest {

}

export interface ShowcasePathsBatchRequest {

}

export interface ShowcasePathsUpperRequest {

}

export interface ShowcasePathsLowerRequest {

}

export interface ShowcasePathsHyphenRequest {
    userId: string;
}

export interface ShowcasePathsSymbolsRequest {
    groupId: string;
}

export interface ShowcasePartialPathsItemRequest {
    id: string;
}

export interface ShowcasePartialPathsItemCancelRequest {
    id: string;
}

export interface ShowcasePartialPathsFileRequest {
    name: string;
}

export interface ShowcasePartialPathsPriceRequest {
    amount: string;
}

export interface ShowcasePartialPathsRangeRequest {
    low: string;
    high: string;
}

export interface ShowcaseNotesEchoNotesRequest {
    body: Models.NotePair;
}

export interface ShowcaseAgreementsCreateAgreementRequest {
    body: Models.Agreement;
}

export interface ShowcaseAgreementsReplaceAgreementsRequest {
    body: Models.Agreement[];
}

export interface MetaInfoGetRequest {

}

export interface CatalogProductsListCategoriesRequest {

}

export interface CatalogProductsGetRequest {
    productId: string;
}

export interface TenantProjectCreateRequest {
    tenantId: string;
    body: Models.Project;
}

export interface TenantProjectUpdateRequest {
    tenantId: string;
    projectId: string;
    body: Models.Project;
}

export interface TenantProjectDeleteRequest {
    tenantId: string;
    projectId: string;
}

export interface TenantProjectListRequest {
    tenantId: string;
    status?: Models.TenantStatus[] | null | undefined;
    includeArchived?: boolean | null | undefined;
}

export interface TenantProjectGetRequest {
    tenantId: string;
    projectId: string;
}

export interface TenantProjectArchiveRequest {
    tenantId: string;
    projectId: string;
    cascade?: boolean | null | undefined;
    idempotencyKey: string;
    apiKey?: string | null | undefined;
}

export interface TenantProjectTaskCreateRequest {
    tenantId: string;
    projectId: string;
    body: Models.Task;
}

export interface TenantProjectTaskPatchRequest {
    tenantId: string;
    projectId: string;
    taskId: string;
    body: Models.PatchedTask;
}

export interface TenantProjectTaskListRequest {
    tenantId: string;
    projectId: string;
    done?: boolean | null | undefined;
}

export interface TenantProjectTaskGetRequest {
    tenantId: string;
    projectId: string;
    taskId: string;
}

export interface TenantProjectTaskCompleteRequest {
    tenantId: string;
    projectId: string;
    taskId: string;
    notify?: boolean | null | undefined;
    apiKey?: string | null | undefined;
    body: Models.CompleteTaskRequest;
}

export function buildAdminUserCreateRequest(request: AdminUserCreateRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/user" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodeUser(request.body);
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildAdminUserUpdateRequest(request: AdminUserUpdateRequest): ApiRequest {
    let requestPath = "/user/{user_id}";
    requestPath = requestPath.replace(
        "{user_id}",
        encodePathValue(encodeFormValue(request.userId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodeUser(request.body);
    return {
        method: "PUT",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildAdminUserPatchRequest(request: AdminUserPatchRequest): ApiRequest {
    let requestPath = "/user/{user_id}";
    requestPath = requestPath.replace(
        "{user_id}",
        encodePathValue(encodeFormValue(request.userId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodePatchedUser(request.body);
    return {
        method: "PATCH",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildAdminUserDeleteRequest(request: AdminUserDeleteRequest): ApiRequest {
    let requestPath = "/user/{user_id}";
    requestPath = requestPath.replace(
        "{user_id}",
        encodePathValue(encodeFormValue(request.userId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "DELETE",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "*/*"
    };
}

export function buildAdminUserListRequest(request: AdminUserListRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/user" };
    const queryParameters: Record<string, string> = {};
    if (request.text !== undefined && request.text !== null) {
        appendQueryParameter(queryParameters, "text", request.text);
    }
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildAdminUserGetRequest(request: AdminUserGetRequest): ApiRequest {
    let requestPath = "/user/{user_id}";
    requestPath = requestPath.replace(
        "{user_id}",
        encodePathValue(encodeFormValue(request.userId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildAdminRoleCreateRequest(request: AdminRoleCreateRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/role" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodeRole(request.body);
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildAdminRoleUpdateRequest(request: AdminRoleUpdateRequest): ApiRequest {
    let requestPath = "/role/{role_id}";
    requestPath = requestPath.replace(
        "{role_id}",
        encodePathValue(encodeFormValue(request.roleId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodeRole(request.body);
    return {
        method: "PUT",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildAdminRolePatchRequest(request: AdminRolePatchRequest): ApiRequest {
    let requestPath = "/role/{role_id}";
    requestPath = requestPath.replace(
        "{role_id}",
        encodePathValue(encodeFormValue(request.roleId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodePatchedRole(request.body);
    return {
        method: "PATCH",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildAdminRoleDeleteRequest(request: AdminRoleDeleteRequest): ApiRequest {
    let requestPath = "/role/{role_id}";
    requestPath = requestPath.replace(
        "{role_id}",
        encodePathValue(encodeFormValue(request.roleId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "DELETE",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "*/*"
    };
}

export function buildAdminRoleListRequest(request: AdminRoleListRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/role" };
    const queryParameters: Record<string, string> = {};
    if (request.text !== undefined && request.text !== null) {
        appendQueryParameter(queryParameters, "text", request.text);
    }
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildAdminRoleGetRequest(request: AdminRoleGetRequest): ApiRequest {
    let requestPath = "/role/{role_id}";
    requestPath = requestPath.replace(
        "{role_id}",
        encodePathValue(encodeFormValue(request.roleId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildAdminGroupCreateRequest(request: AdminGroupCreateRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/group" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodeGroup(request.body);
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildAdminGroupUpdateRequest(request: AdminGroupUpdateRequest): ApiRequest {
    let requestPath = "/group/{group_id}";
    requestPath = requestPath.replace(
        "{group_id}",
        encodePathValue(encodeFormValue(request.groupId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodeGroup(request.body);
    return {
        method: "PUT",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildAdminGroupPatchRequest(request: AdminGroupPatchRequest): ApiRequest {
    let requestPath = "/group/{group_id}";
    requestPath = requestPath.replace(
        "{group_id}",
        encodePathValue(encodeFormValue(request.groupId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodePatchedGroup(request.body);
    return {
        method: "PATCH",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildAdminGroupDeleteRequest(request: AdminGroupDeleteRequest): ApiRequest {
    let requestPath = "/group/{group_id}";
    requestPath = requestPath.replace(
        "{group_id}",
        encodePathValue(encodeFormValue(request.groupId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "DELETE",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "*/*"
    };
}

export function buildAdminGroupListRequest(request: AdminGroupListRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/group" };
    const queryParameters: Record<string, string> = {};
    if (request.text !== undefined && request.text !== null) {
        appendQueryParameter(queryParameters, "text", request.text);
    }
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildAdminGroupGetRequest(request: AdminGroupGetRequest): ApiRequest {
    let requestPath = "/group/{group_id}";
    requestPath = requestPath.replace(
        "{group_id}",
        encodePathValue(encodeFormValue(request.groupId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildAdminConsentCreateRequest(request: AdminConsentCreateRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/consent" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodeConsent(request.body);
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildAdminConsentPatchRequest(request: AdminConsentPatchRequest): ApiRequest {
    let requestPath = "/consent/{consent_id}";
    requestPath = requestPath.replace(
        "{consent_id}",
        encodePathValue(encodeFormValue(request.consentId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodePatchedConsent(request.body);
    return {
        method: "PATCH",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildAdminConsentGetRequest(request: AdminConsentGetRequest): ApiRequest {
    let requestPath = "/consent/{consent_id}";
    requestPath = requestPath.replace(
        "{consent_id}",
        encodePathValue(encodeFormValue(request.consentId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildLocationStructureCreateRequest(request: LocationStructureCreateRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/structure" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodeStructure(request.body);
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildLocationStructureUpdateRequest(request: LocationStructureUpdateRequest): ApiRequest {
    let requestPath = "/structure/{structure_id}";
    requestPath = requestPath.replace(
        "{structure_id}",
        encodePathValue(encodeFormValue(request.structureId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodeStructure(request.body);
    return {
        method: "PUT",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildLocationStructurePatchRequest(request: LocationStructurePatchRequest): ApiRequest {
    let requestPath = "/structure/{structure_id}";
    requestPath = requestPath.replace(
        "{structure_id}",
        encodePathValue(encodeFormValue(request.structureId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodePatchedStructure(request.body);
    return {
        method: "PATCH",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildLocationStructureDeleteRequest(request: LocationStructureDeleteRequest): ApiRequest {
    let requestPath = "/structure/{structure_id}";
    requestPath = requestPath.replace(
        "{structure_id}",
        encodePathValue(encodeFormValue(request.structureId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "DELETE",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "*/*"
    };
}

export function buildLocationStructureListRequest(request: LocationStructureListRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/structure" };
    const queryParameters: Record<string, string> = {};
    if (request.text !== undefined && request.text !== null) {
        appendQueryParameter(queryParameters, "text", request.text);
    }
    appendQueryParameter(queryParameters, "type", request.type_);
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildLocationStructureGetRequest(request: LocationStructureGetRequest): ApiRequest {
    let requestPath = "/structure/{structure_id}";
    requestPath = requestPath.replace(
        "{structure_id}",
        encodePathValue(encodeFormValue(request.structureId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcaseSampleModelsGetMatrixRequest(request: ShowcaseSampleModelsGetMatrixRequest): ApiRequest {
    let requestPath = "/showcase/matrix/{matrix_id}";
    requestPath = requestPath.replace(
        "{matrix_id}",
        encodePathValue(encodeFormValue(request.matrixId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    appendQueryParameter(queryParameters, "visible", (request.visible ?? true));
    appendQueryParameter(queryParameters, "visibility", (request.visibility ?? "public"));
    if ((request.scores ?? [100]) !== undefined && (request.scores ?? [100]) !== null) {
        appendQueryParameter(queryParameters, "scores", (request.scores ?? [100]));
    }
    const headers: Record<string, string> = {};
    if (request.traceId !== undefined && request.traceId !== null) {
        appendQueryParameter(headers, "X-Trace-Id", request.traceId);
    }
    if ((request.apiKey ?? undefined) !== undefined && (request.apiKey ?? undefined) !== null) {
        appendQueryParameter(headers, "Authorization", (request.apiKey ?? undefined));
    }
    const cookies: Record<string, string> = {};
    if (request.sampleSession !== undefined && request.sampleSession !== null) {
        appendQueryParameter(cookies, "sample_session", request.sampleSession);
    }
    const cookieHeader = makeCookieHeader(cookies);
    if (cookieHeader) {
        headers["Cookie"] = cookieHeader;
    }
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcaseSampleModelsCreateNotificationRequest(request: ShowcaseSampleModelsCreateNotificationRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/notifications" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    if (request.idempotencyKey !== undefined && request.idempotencyKey !== null) {
        appendQueryParameter(headers, "Idempotency-Key", request.idempotencyKey);
    }
    appendQueryParameter(headers, "Authorization", (request.apiKey ?? undefined));
    const body = ModelCodecs.encodeNotificationEnvelope(request.body);
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildShowcaseSampleModelsFollowRuntimeUrlRequest(request: ShowcaseSampleModelsFollowRuntimeUrlRequest): ApiRequest {
    const path = { kind: "runtime" as const, requestUrl: request.requestUrl };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    if (request.traceId !== undefined && request.traceId !== null) {
        appendQueryParameter(headers, "X-Trace-Id", request.traceId);
    }
    if ((request.apiKey ?? undefined) !== undefined && (request.apiKey ?? undefined) !== null) {
        appendQueryParameter(headers, "Authorization", (request.apiKey ?? undefined));
    }
    const cookies: Record<string, string> = {};
    if (request.sampleSession !== undefined && request.sampleSession !== null) {
        appendQueryParameter(cookies, "sample_session", request.sampleSession);
    }
    const cookieHeader = makeCookieHeader(cookies);
    if (cookieHeader) {
        headers["Cookie"] = cookieHeader;
    }
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcaseTransportUploadMultipartRequest(request: ShowcaseTransportUploadMultipartRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/uploads/multipart" };
    const queryParameters: Record<string, string> = {};
    if ((request.compress ?? false) !== undefined && (request.compress ?? false) !== null) {
        appendQueryParameter(queryParameters, "compress", (request.compress ?? false));
    }
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "Authorization", (request.apiKey ?? undefined));
    const body = request.body;
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcaseTransportUploadFileRequest(request: ShowcaseTransportUploadFileRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/uploads/file" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "Authorization", (request.apiKey ?? undefined));
    const body = request.body;
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: request.body.type || "application/octet-stream",
        accept: "application/json"
    };
}

export function buildShowcaseTransportUploadBinaryRequest(request: ShowcaseTransportUploadBinaryRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/uploads/binary" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    if (request.contentMd5 !== undefined && request.contentMd5 !== null) {
        appendQueryParameter(headers, "Content-MD5", request.contentMd5);
    }
    appendQueryParameter(headers, "Authorization", (request.apiKey ?? undefined));
    const body = request.body;
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/octet-stream",
        accept: "application/zip"
    };
}

export function buildShowcaseTransportUploadImageRequest(request: ShowcaseTransportUploadImageRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/uploads/image" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "Authorization", (request.apiKey ?? undefined));
    const body = request.body;
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: request.contentType,
        accept: "application/json"
    };
}

export function buildShowcaseTransportDeleteWithBodyRequest(request: ShowcaseTransportDeleteWithBodyRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/uploads" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "Authorization", (request.apiKey ?? undefined));
    const body = ModelCodecs.encodeDeleteReceiptRequest(request.body);
    return {
        method: "DELETE",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildShowcaseEventStreamsWatchNotificationsRequest(request: ShowcaseEventStreamsWatchNotificationsRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/events/notifications" };
    const queryParameters: Record<string, string> = {};
    if (request.channel !== undefined && request.channel !== null) {
        appendQueryParameter(queryParameters, "channel", request.channel);
    }
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "Last-Event-ID", request.lastEventId || undefined);
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "text/event-stream"
    };
}

export function buildShowcaseEventStreamsGenerateReportRequest(request: ShowcaseEventStreamsGenerateReportRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/events/reports" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "Authorization", (request.apiKey ?? undefined));
    const body = ModelCodecs.encodeReportRequest(request.body);
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "text/event-stream"
    };
}

export function buildShowcaseWebSocketsChatRequest(request: ShowcaseWebSocketsChatRequest): ApiRequest {
    let requestPath = "/showcase/rooms/{room_id}/chat";
    requestPath = requestPath.replace(
        "{room_id}",
        encodePathValue(encodeFormValue(request.roomId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    if (request.nickname !== undefined && request.nickname !== null) {
        appendQueryParameter(queryParameters, "nickname", request.nickname);
    }
    const headers: Record<string, string> = {};
    if (request.clientVersion !== undefined && request.clientVersion !== null) {
        appendQueryParameter(headers, "X-Client-Version", request.clientVersion);
    }
    appendQueryParameter(headers, "Authorization", (request.apiKey ?? undefined));
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "*/*"
    };
}

export function buildShowcaseParametersEchoDatesRequest(request: ShowcaseParametersEchoDatesRequest): ApiRequest {
    let requestPath = "/showcase/parameters/dates/{path_day}/{path_instant}";
    requestPath = requestPath.replace(
        "{path_day}",
        encodePathValue(encodeFormValue(request.pathDay))
    );
    requestPath = requestPath.replace(
        "{path_instant}",
        encodePathValue(encodeFormValue(request.pathInstant))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    appendQueryParameter(queryParameters, "query_day", request.queryDay);
    if (request.queryInstant !== undefined && request.queryInstant !== null) {
        appendQueryParameter(queryParameters, "query_instant", request.queryInstant);
    }
    const headers: Record<string, string> = {};
    if (request.headerDay !== undefined && request.headerDay !== null) {
        appendQueryParameter(headers, "X-Day", request.headerDay);
    }
    appendQueryParameter(headers, "X-Instant", request.headerInstant);
    const cookies: Record<string, string> = {};
    appendQueryParameter(cookies, "cookie_day", request.cookieDay);
    if (request.cookieInstant !== undefined && request.cookieInstant !== null) {
        appendQueryParameter(cookies, "cookie_instant", request.cookieInstant);
    }
    const cookieHeader = makeCookieHeader(cookies);
    if (cookieHeader) {
        headers["Cookie"] = cookieHeader;
    }
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcaseParametersEchoValuesRequest(request: ShowcaseParametersEchoValuesRequest): ApiRequest {
    let requestPath = "/showcase/parameters/values/{path_numbers}";
    requestPath = requestPath.replace(
        "{path_numbers}",
        encodePathValue(encodeFormValue(request.pathNumbers))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    appendQueryParameter(queryParameters, "count", request.count);
    if (request.signed !== undefined && request.signed !== null) {
        appendQueryParameter(queryParameters, "signed", request.signed);
    }
    if (request.unsigned !== undefined && request.unsigned !== null) {
        appendQueryParameter(queryParameters, "unsigned", request.unsigned);
    }
    if (request.wide !== undefined && request.wide !== null) {
        appendQueryParameter(queryParameters, "wide", request.wide);
    }
    if (request.whole !== undefined && request.whole !== null) {
        appendQueryParameter(queryParameters, "whole", request.whole);
    }
    if (request.flag !== undefined && request.flag !== null) {
        appendQueryParameter(queryParameters, "flag", request.flag);
    }
    if (request.visibility !== undefined && request.visibility !== null) {
        appendQueryParameter(queryParameters, "visibility", request.visibility);
    }
    if (request.text !== undefined && request.text !== null) {
        appendQueryParameter(queryParameters, "text", request.text);
    }
    if (request.filterName !== undefined && request.filterName !== null) {
        appendQueryParameter(queryParameters, "filter[name]", request.filterName);
    }
    if (request.numbers !== undefined && request.numbers !== null) {
        appendQueryParameter(queryParameters, "numbers", request.numbers);
    }
    if (request.unsignedNumbers !== undefined && request.unsignedNumbers !== null) {
        appendQueryParameter(queryParameters, "unsigned_numbers", request.unsignedNumbers);
    }
    if (request.texts !== undefined && request.texts !== null) {
        appendQueryParameter(queryParameters, "texts", request.texts);
    }
    if ((request.defaulted ?? ["a", "b"]) !== undefined && (request.defaulted ?? ["a", "b"]) !== null) {
        appendQueryParameter(queryParameters, "defaulted", (request.defaulted ?? ["a", "b"]));
    }
    const headers: Record<string, string> = {};
    if (request.headerNumber !== undefined && request.headerNumber !== null) {
        appendQueryParameter(headers, "X-Number", request.headerNumber);
    }
    if (request.headerText !== undefined && request.headerText !== null) {
        appendQueryParameter(headers, "X-Text", request.headerText);
    }
    if (request.headerNumbers !== undefined && request.headerNumbers !== null) {
        appendQueryParameter(headers, "X-Numbers", request.headerNumbers);
    }
    if (request.headerTexts !== undefined && request.headerTexts !== null) {
        appendQueryParameter(headers, "X-Texts", request.headerTexts);
    }
    const cookies: Record<string, string> = {};
    if (request.cookieNumber !== undefined && request.cookieNumber !== null) {
        appendQueryParameter(cookies, "cookie_number", request.cookieNumber);
    }
    if (request.cookieNumbers !== undefined && request.cookieNumbers !== null) {
        appendQueryParameter(cookies, "cookie_numbers", request.cookieNumbers);
    }
    const cookieHeader = makeCookieHeader(cookies);
    if (cookieHeader) {
        headers["Cookie"] = cookieHeader;
    }
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcaseParametersEchoTimesRequest(request: ShowcaseParametersEchoTimesRequest): ApiRequest {
    let requestPath = "/showcase/parameters/times/{path_time}";
    requestPath = requestPath.replace(
        "{path_time}",
        encodePathValue(encodeFormValue(request.pathTime))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    appendQueryParameter(queryParameters, "query_time", request.queryTime);
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "X-Time", request.headerTime);
    const cookies: Record<string, string> = {};
    if (request.cookieTime !== undefined && request.cookieTime !== null) {
        appendQueryParameter(cookies, "cookie_time", request.cookieTime);
    }
    const cookieHeader = makeCookieHeader(cookies);
    if (cookieHeader) {
        headers["Cookie"] = cookieHeader;
    }
    const body = ModelCodecs.encodeTimeEcho(request.body);
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildShowcaseParametersEchoNamesRequest(request: ShowcaseParametersEchoNamesRequest): ApiRequest {
    let requestPath = "/showcase/parameters/names/{service}";
    requestPath = requestPath.replace(
        "{service}",
        encodePathValue(encodeFormValue(request.service))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    appendQueryParameter(queryParameters, "values", request.values);
    appendQueryParameter(queryParameters, "security", request.security);
    if (request.request !== undefined && request.request !== null) {
        appendQueryParameter(queryParameters, "request", request.request);
    }
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "X-Event-Streams", request.eventStreams);
    if (request.client !== undefined && request.client !== null) {
        appendQueryParameter(headers, "X-Client", request.client);
    }
    appendQueryParameter(headers, "Authorization", (request.apiKey ?? undefined));
    const cookies: Record<string, string> = {};
    appendQueryParameter(cookies, "cookies", request.cookies);
    if (request.headers !== undefined && request.headers !== null) {
        appendQueryParameter(cookies, "headers", request.headers);
    }
    const cookieHeader = makeCookieHeader(cookies);
    if (cookieHeader) {
        headers["Cookie"] = cookieHeader;
    }
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "text/event-stream"
    };
}

export function buildShowcaseParametersEchoPartsRequest(request: ShowcaseParametersEchoPartsRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/parameters/names" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "Authorization", (request.apiKey ?? undefined));
    const body = request.body;
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcaseRoutesGetUserRequest(request: ShowcaseRoutesGetUserRequest): ApiRequest {
    let requestPath = "/showcase/routes/users/{id}";
    requestPath = requestPath.replace(
        "{id}",
        encodePathValue(encodeFormValue(request.id))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcaseRoutesDeleteUserRequest(request: ShowcaseRoutesDeleteUserRequest): ApiRequest {
    let requestPath = "/showcase/routes/users/{user_id}";
    requestPath = requestPath.replace(
        "{user_id}",
        encodePathValue(encodeFormValue(request.userId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "DELETE",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcaseRoutesListPostsRequest(request: ShowcaseRoutesListPostsRequest): ApiRequest {
    let requestPath = "/showcase/routes/users/{user_id}/posts";
    requestPath = requestPath.replace(
        "{user_id}",
        encodePathValue(encodeFormValue(request.userId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcaseRoutesGetPostRequest(request: ShowcaseRoutesGetPostRequest): ApiRequest {
    let requestPath = "/showcase/routes/users/{owner}/posts/{id}";
    requestPath = requestPath.replace(
        "{owner}",
        encodePathValue(encodeFormValue(request.owner))
    );
    requestPath = requestPath.replace(
        "{id}",
        encodePathValue(encodeFormValue(request.id))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcaseRoutesGetMeRequest(_request: ShowcaseRoutesGetMeRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/routes/users/me" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcaseRoutesGetMyTeamSectionRequest(request: ShowcaseRoutesGetMyTeamSectionRequest): ApiRequest {
    let requestPath = "/showcase/routes/teams/my%20team/{section}";
    requestPath = requestPath.replace(
        "{section}",
        encodePathValue(encodeFormValue(request.section))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcaseRoutesGetTeamEntryRequest(request: ShowcaseRoutesGetTeamEntryRequest): ApiRequest {
    let requestPath = "/showcase/routes/teams/{team}/{kind}/{entry}";
    requestPath = requestPath.replace(
        "{team}",
        encodePathValue(encodeFormValue(request.team))
    );
    requestPath = requestPath.replace(
        "{kind}",
        encodePathValue(encodeFormValue(request.kind))
    );
    requestPath = requestPath.replace(
        "{entry}",
        encodePathValue(encodeFormValue(request.entry))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePathsPlainRequest(_request: ShowcasePathsPlainRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/paths/caf%C3%A9%20au%20lait" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePathsEncodedRequest(_request: ShowcasePathsEncodedRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/paths/caf%C3%A9%20noir" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePathsPunctuationRequest(_request: ShowcasePathsPunctuationRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/paths/-._~!$&'()*+,%3B=:@" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePathsPunctuationEncodedRequest(_request: ShowcasePathsPunctuationEncodedRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/paths/fn(x)+%3B" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePathsReservedRequest(_request: ShowcasePathsReservedRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/paths/%2F%3F%23%25%5C" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePathsQuotedRequest(_request: ShowcasePathsQuotedRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/paths/%22%3C%3E%5B%5C%5D%5E%60%7C%7Bx%7D" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePathsPercentRequest(_request: ShowcasePathsPercentRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/paths/100%25" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePathsWildcardsRequest(_request: ShowcasePathsWildcardsRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/paths/*/**" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePathsBatchRequest(_request: ShowcasePathsBatchRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/paths/items:batch" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePathsUpperRequest(_request: ShowcasePathsUpperRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/paths/CASE" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePathsLowerRequest(_request: ShowcasePathsLowerRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/paths/case" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePathsHyphenRequest(request: ShowcasePathsHyphenRequest): ApiRequest {
    let requestPath = "/showcase/paths/users/{user-id}";
    requestPath = requestPath.replace(
        "{user-id}",
        encodePathValue(encodeFormValue(request.userId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePathsSymbolsRequest(request: ShowcasePathsSymbolsRequest): ApiRequest {
    let requestPath = "/showcase/paths/groups/{group.id}/a%20b";
    requestPath = requestPath.replace(
        "{group.id}",
        encodePathValue(encodeFormValue(request.groupId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePartialPathsItemRequest(request: ShowcasePartialPathsItemRequest): ApiRequest {
    let requestPath = "/showcase/paths/items/{id}";
    requestPath = requestPath.replace(
        "{id}",
        encodePathValue(encodeFormValue(request.id))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePartialPathsItemCancelRequest(request: ShowcasePartialPathsItemCancelRequest): ApiRequest {
    let requestPath = "/showcase/paths/items/{id}:cancel";
    requestPath = requestPath.replace(
        "{id}",
        encodePathValue(encodeFormValue(request.id))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePartialPathsFileRequest(request: ShowcasePartialPathsFileRequest): ApiRequest {
    let requestPath = "/showcase/paths/files/{name}.json";
    requestPath = requestPath.replace(
        "{name}",
        encodePathValue(encodeFormValue(request.name))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePartialPathsPriceRequest(request: ShowcasePartialPathsPriceRequest): ApiRequest {
    let requestPath = "/showcase/paths/prices/$${amount}*";
    requestPath = requestPath.replace(
        "{amount}",
        encodePathValue(encodeFormValue(request.amount))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcasePartialPathsRangeRequest(request: ShowcasePartialPathsRangeRequest): ApiRequest {
    let requestPath = "/showcase/paths/ranges/{low}..{high}";
    requestPath = requestPath.replace(
        "{low}",
        encodePathValue(encodeFormValue(request.low))
    );
    requestPath = requestPath.replace(
        "{high}",
        encodePathValue(encodeFormValue(request.high))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildShowcaseNotesEchoNotesRequest(request: ShowcaseNotesEchoNotesRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/notes" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodeNotePair(request.body);
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildShowcaseAgreementsCreateAgreementRequest(request: ShowcaseAgreementsCreateAgreementRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/agreements" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = ModelCodecs.encodeAgreement(request.body);
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildShowcaseAgreementsReplaceAgreementsRequest(request: ShowcaseAgreementsReplaceAgreementsRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/showcase/agreements" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = request.body.map((item) => ModelCodecs.encodeAgreement(item));
    return {
        method: "PUT",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildMetaInfoGetRequest(_request: MetaInfoGetRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/api/meta" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildCatalogProductsListCategoriesRequest(_request: CatalogProductsListCategoriesRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/api/v2/categories" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildCatalogProductsGetRequest(request: CatalogProductsGetRequest): ApiRequest {
    let requestPath = "/api/v2/products/{product_id}";
    requestPath = requestPath.replace(
        "{product_id}",
        encodePathValue(encodeFormValue(request.productId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildTenantProjectCreateRequest(request: TenantProjectCreateRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/project" };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "X-Tenant-Id", request.tenantId);
    const body = ModelCodecs.encodeProject(request.body);
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildTenantProjectUpdateRequest(request: TenantProjectUpdateRequest): ApiRequest {
    let requestPath = "/project/{project_id}";
    requestPath = requestPath.replace(
        "{project_id}",
        encodePathValue(encodeFormValue(request.projectId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "X-Tenant-Id", request.tenantId);
    const body = ModelCodecs.encodeProject(request.body);
    return {
        method: "PUT",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildTenantProjectDeleteRequest(request: TenantProjectDeleteRequest): ApiRequest {
    let requestPath = "/project/{project_id}";
    requestPath = requestPath.replace(
        "{project_id}",
        encodePathValue(encodeFormValue(request.projectId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "X-Tenant-Id", request.tenantId);
    const body = undefined;
    return {
        method: "DELETE",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "*/*"
    };
}

export function buildTenantProjectListRequest(request: TenantProjectListRequest): ApiRequest {
    const path = { kind: "relative" as const, path: "/project" };
    const queryParameters: Record<string, string> = {};
    if ((request.status ?? ["active"]) !== undefined && (request.status ?? ["active"]) !== null) {
        appendQueryParameter(queryParameters, "status", (request.status ?? ["active"]));
    }
    if ((request.includeArchived ?? false) !== undefined && (request.includeArchived ?? false) !== null) {
        appendQueryParameter(queryParameters, "include_archived", (request.includeArchived ?? false));
    }
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "X-Tenant-Id", request.tenantId);
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildTenantProjectGetRequest(request: TenantProjectGetRequest): ApiRequest {
    let requestPath = "/project/{project_id}";
    requestPath = requestPath.replace(
        "{project_id}",
        encodePathValue(encodeFormValue(request.projectId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "X-Tenant-Id", request.tenantId);
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildTenantProjectArchiveRequest(request: TenantProjectArchiveRequest): ApiRequest {
    let requestPath = "/project/{project_id}/archive";
    requestPath = requestPath.replace(
        "{project_id}",
        encodePathValue(encodeFormValue(request.projectId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    if ((request.cascade ?? false) !== undefined && (request.cascade ?? false) !== null) {
        appendQueryParameter(queryParameters, "cascade", (request.cascade ?? false));
    }
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "X-Tenant-Id", request.tenantId);
    appendQueryParameter(headers, "Idempotency-Key", request.idempotencyKey);
    appendQueryParameter(headers, "Authorization", (request.apiKey ?? undefined));
    const body = undefined;
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildTenantProjectTaskCreateRequest(request: TenantProjectTaskCreateRequest): ApiRequest {
    let requestPath = "/project/{project_id}/task";
    requestPath = requestPath.replace(
        "{project_id}",
        encodePathValue(encodeFormValue(request.projectId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "X-Tenant-Id", request.tenantId);
    const body = ModelCodecs.encodeTask(request.body);
    return {
        method: "POST",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildTenantProjectTaskPatchRequest(request: TenantProjectTaskPatchRequest): ApiRequest {
    let requestPath = "/project/{project_id}/task/{task_id}";
    requestPath = requestPath.replace(
        "{project_id}",
        encodePathValue(encodeFormValue(request.projectId))
    );
    requestPath = requestPath.replace(
        "{task_id}",
        encodePathValue(encodeFormValue(request.taskId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "X-Tenant-Id", request.tenantId);
    const body = ModelCodecs.encodePatchedTask(request.body);
    return {
        method: "PATCH",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export function buildTenantProjectTaskListRequest(request: TenantProjectTaskListRequest): ApiRequest {
    let requestPath = "/project/{project_id}/task";
    requestPath = requestPath.replace(
        "{project_id}",
        encodePathValue(encodeFormValue(request.projectId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    if (request.done !== undefined && request.done !== null) {
        appendQueryParameter(queryParameters, "done", request.done);
    }
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "X-Tenant-Id", request.tenantId);
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildTenantProjectTaskGetRequest(request: TenantProjectTaskGetRequest): ApiRequest {
    let requestPath = "/project/{project_id}/task/{task_id}";
    requestPath = requestPath.replace(
        "{project_id}",
        encodePathValue(encodeFormValue(request.projectId))
    );
    requestPath = requestPath.replace(
        "{task_id}",
        encodePathValue(encodeFormValue(request.taskId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "X-Tenant-Id", request.tenantId);
    const body = undefined;
    return {
        method: "GET",
        path,
        queryParameters,
        headers,
        body,
        contentType: null,
        accept: "application/json"
    };
}

export function buildTenantProjectTaskCompleteRequest(request: TenantProjectTaskCompleteRequest): ApiRequest {
    let requestPath = "/project/{project_id}/task/{task_id}/complete";
    requestPath = requestPath.replace(
        "{project_id}",
        encodePathValue(encodeFormValue(request.projectId))
    );
    requestPath = requestPath.replace(
        "{task_id}",
        encodePathValue(encodeFormValue(request.taskId))
    );
    const path = { kind: "relative" as const, path: requestPath };
    const queryParameters: Record<string, string> = {};
    if ((request.notify ?? true) !== undefined && (request.notify ?? true) !== null) {
        appendQueryParameter(queryParameters, "notify", (request.notify ?? true));
    }
    const headers: Record<string, string> = {};
    appendQueryParameter(headers, "X-Tenant-Id", request.tenantId);
    if ((request.apiKey ?? undefined) !== undefined && (request.apiKey ?? undefined) !== null) {
        appendQueryParameter(headers, "Authorization", (request.apiKey ?? undefined));
    }
    const body = ModelCodecs.encodeCompleteTaskRequest(request.body);
    return {
        method: "PATCH",
        path,
        queryParameters,
        headers,
        body,
        contentType: "application/json",
        accept: "application/json"
    };
}

export interface AdminUserApi {
    create(request: AdminUserCreateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdUser>>;
    update(request: AdminUserUpdateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdUser>>;
    patch(request: AdminUserPatchRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdUser>>;
    delete_(request: AdminUserDeleteRequest, signal?: AbortSignal): Promise<ApiResponse>;
    list(request: AdminUserListRequest, signal?: AbortSignal): Promise<ApiOperationResult<PagedResults<Models.IdentifiedUser>>>;
    get_(request: AdminUserGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedUser>>;
}

export class AdminUserApiService implements AdminUserApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async create(request: AdminUserCreateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdUser>> {

        return this._client.execute(buildAdminUserCreateRequest(request), [200, 201], (value) => ModelCodecs.decodeIdUser(value), signal);
    }

    async update(request: AdminUserUpdateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdUser>> {

        return this._client.execute(buildAdminUserUpdateRequest(request), [200], (value) => ModelCodecs.decodeIdUser(value), signal);
    }

    async patch(request: AdminUserPatchRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdUser>> {

        return this._client.execute(buildAdminUserPatchRequest(request), [200], (value) => ModelCodecs.decodeIdUser(value), signal);
    }

    async delete_(request: AdminUserDeleteRequest, signal?: AbortSignal): Promise<ApiResponse> {

        return this._client.execute(buildAdminUserDeleteRequest(request), [200, 204, 205], undefined, signal);
    }

    async list(request: AdminUserListRequest, signal?: AbortSignal): Promise<ApiOperationResult<PagedResults<Models.IdentifiedUser>>> {

        return this._client.execute(buildAdminUserListRequest(request), [200], (value) => decodePagedResults(value, (item) => ModelCodecs.decodeIdentifiedUser(item)), signal);
    }

    async get_(request: AdminUserGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedUser>> {

        return this._client.execute(buildAdminUserGetRequest(request), [200], (value) => ModelCodecs.decodeIdentifiedUser(value), signal);
    }
}

export interface AdminRoleApi {
    create(request: AdminRoleCreateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdRole>>;
    update(request: AdminRoleUpdateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdRole>>;
    patch(request: AdminRolePatchRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdRole>>;
    delete_(request: AdminRoleDeleteRequest, signal?: AbortSignal): Promise<ApiResponse>;
    list(request: AdminRoleListRequest, signal?: AbortSignal): Promise<ApiOperationResult<PagedResults<Models.IdentifiedRole>>>;
    get_(request: AdminRoleGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedRole>>;
}

export class AdminRoleApiService implements AdminRoleApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async create(request: AdminRoleCreateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdRole>> {

        return this._client.execute(buildAdminRoleCreateRequest(request), [200, 201], (value) => ModelCodecs.decodeIdRole(value), signal);
    }

    async update(request: AdminRoleUpdateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdRole>> {

        return this._client.execute(buildAdminRoleUpdateRequest(request), [200], (value) => ModelCodecs.decodeIdRole(value), signal);
    }

    async patch(request: AdminRolePatchRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdRole>> {

        return this._client.execute(buildAdminRolePatchRequest(request), [200], (value) => ModelCodecs.decodeIdRole(value), signal);
    }

    async delete_(request: AdminRoleDeleteRequest, signal?: AbortSignal): Promise<ApiResponse> {

        return this._client.execute(buildAdminRoleDeleteRequest(request), [200, 204, 205], undefined, signal);
    }

    async list(request: AdminRoleListRequest, signal?: AbortSignal): Promise<ApiOperationResult<PagedResults<Models.IdentifiedRole>>> {

        return this._client.execute(buildAdminRoleListRequest(request), [200], (value) => decodePagedResults(value, (item) => ModelCodecs.decodeIdentifiedRole(item)), signal);
    }

    async get_(request: AdminRoleGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedRole>> {

        return this._client.execute(buildAdminRoleGetRequest(request), [200], (value) => ModelCodecs.decodeIdentifiedRole(value), signal);
    }
}

export interface AdminGroupApi {
    create(request: AdminGroupCreateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdGroup>>;
    update(request: AdminGroupUpdateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdGroup>>;
    patch(request: AdminGroupPatchRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdGroup>>;
    delete_(request: AdminGroupDeleteRequest, signal?: AbortSignal): Promise<ApiResponse>;
    list(request: AdminGroupListRequest, signal?: AbortSignal): Promise<ApiOperationResult<PagedResults<Models.IdentifiedGroup>>>;
    get_(request: AdminGroupGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedGroup>>;
}

export class AdminGroupApiService implements AdminGroupApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async create(request: AdminGroupCreateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdGroup>> {

        return this._client.execute(buildAdminGroupCreateRequest(request), [200, 201], (value) => ModelCodecs.decodeIdGroup(value), signal);
    }

    async update(request: AdminGroupUpdateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdGroup>> {

        return this._client.execute(buildAdminGroupUpdateRequest(request), [200], (value) => ModelCodecs.decodeIdGroup(value), signal);
    }

    async patch(request: AdminGroupPatchRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdGroup>> {

        return this._client.execute(buildAdminGroupPatchRequest(request), [200], (value) => ModelCodecs.decodeIdGroup(value), signal);
    }

    async delete_(request: AdminGroupDeleteRequest, signal?: AbortSignal): Promise<ApiResponse> {

        return this._client.execute(buildAdminGroupDeleteRequest(request), [200, 204, 205], undefined, signal);
    }

    async list(request: AdminGroupListRequest, signal?: AbortSignal): Promise<ApiOperationResult<PagedResults<Models.IdentifiedGroup>>> {

        return this._client.execute(buildAdminGroupListRequest(request), [200], (value) => decodePagedResults(value, (item) => ModelCodecs.decodeIdentifiedGroup(item)), signal);
    }

    async get_(request: AdminGroupGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedGroup>> {

        return this._client.execute(buildAdminGroupGetRequest(request), [200], (value) => ModelCodecs.decodeIdentifiedGroup(value), signal);
    }
}

export interface AdminConsentApi {
    create(request: AdminConsentCreateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdConsent>>;
    patch(request: AdminConsentPatchRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdConsent>>;
    get_(request: AdminConsentGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedConsent>>;
}

export class AdminConsentApiService implements AdminConsentApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async create(request: AdminConsentCreateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdConsent>> {

        return this._client.execute(buildAdminConsentCreateRequest(request), [200, 201], (value) => ModelCodecs.decodeIdConsent(value), signal);
    }

    async patch(request: AdminConsentPatchRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdConsent>> {

        return this._client.execute(buildAdminConsentPatchRequest(request), [200], (value) => ModelCodecs.decodeIdConsent(value), signal);
    }

    async get_(request: AdminConsentGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedConsent>> {

        return this._client.execute(buildAdminConsentGetRequest(request), [200], (value) => ModelCodecs.decodeIdentifiedConsent(value), signal);
    }
}

export interface LocationStructureApi {
    create(request: LocationStructureCreateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdStructure>>;
    update(request: LocationStructureUpdateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdStructure>>;
    patch(request: LocationStructurePatchRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdStructure>>;
    delete_(request: LocationStructureDeleteRequest, signal?: AbortSignal): Promise<ApiResponse>;
    list(request: LocationStructureListRequest, signal?: AbortSignal): Promise<ApiOperationResult<PagedResults<Models.IdentifiedStructure>>>;
    get_(request: LocationStructureGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedStructure>>;
}

export class LocationStructureApiService implements LocationStructureApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async create(request: LocationStructureCreateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdStructure>> {

        return this._client.execute(buildLocationStructureCreateRequest(request), [200, 201], (value) => ModelCodecs.decodeIdStructure(value), signal);
    }

    async update(request: LocationStructureUpdateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdStructure>> {

        return this._client.execute(buildLocationStructureUpdateRequest(request), [200], (value) => ModelCodecs.decodeIdStructure(value), signal);
    }

    async patch(request: LocationStructurePatchRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdStructure>> {

        return this._client.execute(buildLocationStructurePatchRequest(request), [200], (value) => ModelCodecs.decodeIdStructure(value), signal);
    }

    async delete_(request: LocationStructureDeleteRequest, signal?: AbortSignal): Promise<ApiResponse> {

        return this._client.execute(buildLocationStructureDeleteRequest(request), [200, 204, 205], undefined, signal);
    }

    async list(request: LocationStructureListRequest, signal?: AbortSignal): Promise<ApiOperationResult<PagedResults<Models.IdentifiedStructure>>> {

        return this._client.execute(buildLocationStructureListRequest(request), [200], (value) => decodePagedResults(value, (item) => ModelCodecs.decodeIdentifiedStructure(item)), signal);
    }

    async get_(request: LocationStructureGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedStructure>> {

        return this._client.execute(buildLocationStructureGetRequest(request), [200], (value) => ModelCodecs.decodeIdentifiedStructure(value), signal);
    }
}

export interface ShowcaseSampleModelsApi {
    getMatrix(request: ShowcaseSampleModelsGetMatrixRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.PrimitiveMatrix>>;
    createNotification(request: ShowcaseSampleModelsCreateNotificationRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.NotificationEnvelope>>;
    followRuntimeUrl(request: ShowcaseSampleModelsFollowRuntimeUrlRequest, signal?: AbortSignal): Promise<ApiOperationResult<PagedResults<Models.PrimitiveMatrix>>>;
}

export class ShowcaseSampleModelsApiService implements ShowcaseSampleModelsApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async getMatrix(request: ShowcaseSampleModelsGetMatrixRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.PrimitiveMatrix>> {
        const adaptedRequest = { ...request, apiKey: request.apiKey || await this._client.apiKey() || undefined };
        return this._client.execute(buildShowcaseSampleModelsGetMatrixRequest(adaptedRequest), [200], (value) => ModelCodecs.decodePrimitiveMatrix(value), signal);
    }

    async createNotification(request: ShowcaseSampleModelsCreateNotificationRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.NotificationEnvelope>> {
        const adaptedRequest = { ...request, apiKey: request.apiKey || await this._client.requireApiKey() };
        return this._client.execute(buildShowcaseSampleModelsCreateNotificationRequest(adaptedRequest), [200, 201, 202], (value) => ModelCodecs.decodeNotificationEnvelope(value), signal);
    }

    async followRuntimeUrl(request: ShowcaseSampleModelsFollowRuntimeUrlRequest, signal?: AbortSignal): Promise<ApiOperationResult<PagedResults<Models.PrimitiveMatrix>>> {
        const adaptedRequest = { ...request, apiKey: request.apiKey || await this._client.apiKey() || undefined };
        return this._client.execute(buildShowcaseSampleModelsFollowRuntimeUrlRequest(adaptedRequest), [200, 404], (value) => decodePagedResults(value, (item) => ModelCodecs.decodePrimitiveMatrix(item)), signal);
    }
}

export interface ShowcaseTransportApi {
    uploadMultipart(request: ShowcaseTransportUploadMultipartRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.UploadReceipt>>;
    uploadFile(request: ShowcaseTransportUploadFileRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.UploadReceipt>>;
    uploadBinary(request: ShowcaseTransportUploadBinaryRequest, signal?: AbortSignal): Promise<ApiOperationResult<ArrayBuffer>>;
    uploadImage(request: ShowcaseTransportUploadImageRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.UploadReceipt>>;
    deleteWithBody(request: ShowcaseTransportDeleteWithBodyRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.UploadReceipt>>;
}

export class ShowcaseTransportApiService implements ShowcaseTransportApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async uploadMultipart(request: ShowcaseTransportUploadMultipartRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.UploadReceipt>> {
        const adaptedRequest = { ...request, apiKey: request.apiKey || await this._client.requireApiKey() };
        return this._client.execute(buildShowcaseTransportUploadMultipartRequest(adaptedRequest), [200, 201], (value) => ModelCodecs.decodeUploadReceipt(value), signal);
    }

    async uploadFile(request: ShowcaseTransportUploadFileRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.UploadReceipt>> {
        const adaptedRequest = { ...request, apiKey: request.apiKey || await this._client.requireApiKey() };
        return this._client.execute(buildShowcaseTransportUploadFileRequest(adaptedRequest), [200, 201], (value) => ModelCodecs.decodeUploadReceipt(value), signal);
    }

    async uploadBinary(request: ShowcaseTransportUploadBinaryRequest, signal?: AbortSignal): Promise<ApiOperationResult<ArrayBuffer>> {
        const adaptedRequest = { ...request, apiKey: request.apiKey || await this._client.requireApiKey() };
        return this._client.executeBinary(buildShowcaseTransportUploadBinaryRequest(adaptedRequest), [200, 202], signal);
    }

    async uploadImage(request: ShowcaseTransportUploadImageRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.UploadReceipt>> {
        const adaptedRequest = { ...request, apiKey: request.apiKey || await this._client.requireApiKey() };
        return this._client.execute(buildShowcaseTransportUploadImageRequest(adaptedRequest), [200, 201], (value) => ModelCodecs.decodeUploadReceipt(value), signal);
    }

    async deleteWithBody(request: ShowcaseTransportDeleteWithBodyRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.UploadReceipt>> {
        const adaptedRequest = { ...request, apiKey: request.apiKey || await this._client.requireApiKey() };
        return this._client.execute(buildShowcaseTransportDeleteWithBodyRequest(adaptedRequest), [200, 202], (value) => ModelCodecs.decodeUploadReceipt(value), signal);
    }
}

export type ShowcaseEventStreamsWatchNotificationsEvent =
    | { type: "notification"; data: Models.NotificationEnvelope }
    | { type: "heartbeat" };

function decodeShowcaseEventStreamsWatchNotificationsEvent(serverSentEvent: ServerSentEvent): ShowcaseEventStreamsWatchNotificationsEvent | undefined {
    switch (serverSentEvent.event) {
        case "notification":
            return { type: "notification", data: ModelCodecs.decodeNotificationEnvelope(parseEventData(serverSentEvent, ModelCodecs.checkNotificationEnvelope)) };
        case "heartbeat":
            return { type: "heartbeat" };
        default:
            return undefined;
    }
}

export type ShowcaseEventStreamsGenerateReportEvent =
    | { type: "progress"; data: Models.ReportProgress }
    | { type: "rowReady"; data: Models.ReportRow }
    | { type: "completed"; data: Models.ReportSummary }
    | { type: "failed"; data: Models.ReportFailure };

function decodeShowcaseEventStreamsGenerateReportEvent(serverSentEvent: ServerSentEvent): ShowcaseEventStreamsGenerateReportEvent | undefined {
    switch (serverSentEvent.event) {
        case "progress":
            return { type: "progress", data: ModelCodecs.decodeReportProgress(parseEventData(serverSentEvent, ModelCodecs.checkReportProgress)) };
        case "row_ready":
            return { type: "rowReady", data: ModelCodecs.decodeReportRow(parseEventData(serverSentEvent, ModelCodecs.checkReportRow)) };
        case "completed":
            return { type: "completed", data: ModelCodecs.decodeReportSummary(parseEventData(serverSentEvent, ModelCodecs.checkReportSummary)) };
        case "failed":
            return { type: "failed", data: ModelCodecs.decodeReportFailure(parseEventData(serverSentEvent, ModelCodecs.checkReportFailure)) };
        default:
            return undefined;
    }
}

export interface ShowcaseEventStreamsApi {
    watchNotifications(request: ShowcaseEventStreamsWatchNotificationsRequest, signal?: AbortSignal): Promise<AsyncIterable<StreamMessage<ShowcaseEventStreamsWatchNotificationsEvent>>>;
    generateReport(request: ShowcaseEventStreamsGenerateReportRequest, signal?: AbortSignal): Promise<AsyncIterable<ShowcaseEventStreamsGenerateReportEvent>>;
}

export class ShowcaseEventStreamsApiService implements ShowcaseEventStreamsApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async watchNotifications(request: ShowcaseEventStreamsWatchNotificationsRequest, signal?: AbortSignal): Promise<AsyncIterable<StreamMessage<ShowcaseEventStreamsWatchNotificationsEvent>>> {

        return this._client.executeEventStream(buildShowcaseEventStreamsWatchNotificationsRequest(request), [200], (serverSentEvent) => decodeStreamMessage(serverSentEvent, decodeShowcaseEventStreamsWatchNotificationsEvent), signal);
    }

    async generateReport(request: ShowcaseEventStreamsGenerateReportRequest, signal?: AbortSignal): Promise<AsyncIterable<ShowcaseEventStreamsGenerateReportEvent>> {
        const adaptedRequest = { ...request, apiKey: request.apiKey || await this._client.requireApiKey() };
        return this._client.executeEventStream(buildShowcaseEventStreamsGenerateReportRequest(adaptedRequest), [200], decodeShowcaseEventStreamsGenerateReportEvent, signal);
    }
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

function encodeShowcaseWebSocketsChatClientMessage(message: ShowcaseWebSocketsChatClientMessage): ChannelMessageEnvelope {
    switch (message.type) {
        case "say":
            return { type: "say", data: ModelCodecs.encodeChatDraft(message.data) };
        case "typing":
            return { type: "typing" };
        default:
            throw new TypeError("Undeclared client message type");
    }
}

function decodeShowcaseWebSocketsChatServerMessage(message: ChannelMessageEnvelope): ShowcaseWebSocketsChatServerMessage | undefined {
    switch (message.type) {
        case "accepted":
            return { type: "accepted", data: ModelCodecs.decodeChatReceipt(checkChannelMessageData(message, ModelCodecs.checkChatReceipt)) };
        case "rejected":
            return { type: "rejected", data: ModelCodecs.decodeChatRejection(checkChannelMessageData(message, ModelCodecs.checkChatRejection)) };
        case "message":
            return { type: "message", data: ModelCodecs.decodeChatMessage(checkChannelMessageData(message, ModelCodecs.checkChatMessage)) };
        case "member_typing":
            return { type: "memberTyping", data: ModelCodecs.decodeChatMember(checkChannelMessageData(message, ModelCodecs.checkChatMember)) };
        case "room_closing":
            return { type: "roomClosing" };
        default:
            return undefined;
    }
}

export interface ShowcaseWebSocketsApi {
    chat(request: ShowcaseWebSocketsChatRequest, signal?: AbortSignal): Promise<MessageChannel<ShowcaseWebSocketsChatClientMessage, ShowcaseWebSocketsChatServerMessage>>;
}

export class ShowcaseWebSocketsApiService implements ShowcaseWebSocketsApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async chat(request: ShowcaseWebSocketsChatRequest, signal?: AbortSignal): Promise<MessageChannel<ShowcaseWebSocketsChatClientMessage, ShowcaseWebSocketsChatServerMessage>> {
        const adaptedRequest = { ...request, apiKey: request.apiKey || await this._client.requireApiKey() };
        return this._client.openMessageChannel(buildShowcaseWebSocketsChatRequest(adaptedRequest), encodeShowcaseWebSocketsChatClientMessage, decodeShowcaseWebSocketsChatServerMessage, signal);
    }
}

export type ShowcaseParametersEchoNamesEvent =
    | { type: "names"; data: string[] };

function decodeShowcaseParametersEchoNamesEvent(serverSentEvent: ServerSentEvent): ShowcaseParametersEchoNamesEvent | undefined {
    switch (serverSentEvent.event) {
        case "names":
            return { type: "names", data: ((parseEventData(serverSentEvent, checkJsonArray(checkJsonString)) ?? []) as unknown[]).map((item) => String(item)) };
        default:
            return undefined;
    }
}

export interface ShowcaseParametersApi {
    echoDates(request: ShowcaseParametersEchoDatesRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.DateEcho>>;
    echoValues(request: ShowcaseParametersEchoValuesRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.ValueEcho>>;
    echoTimes(request: ShowcaseParametersEchoTimesRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.TimeEcho>>;
    echoNames(request: ShowcaseParametersEchoNamesRequest, signal?: AbortSignal): Promise<AsyncIterable<ShowcaseParametersEchoNamesEvent>>;
    echoParts(request: ShowcaseParametersEchoPartsRequest, signal?: AbortSignal): Promise<ApiOperationResult<string[]>>;
}

export class ShowcaseParametersApiService implements ShowcaseParametersApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async echoDates(request: ShowcaseParametersEchoDatesRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.DateEcho>> {

        return this._client.execute(buildShowcaseParametersEchoDatesRequest(request), [200], (value) => ModelCodecs.decodeDateEcho(value), signal);
    }

    async echoValues(request: ShowcaseParametersEchoValuesRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.ValueEcho>> {

        return this._client.execute(buildShowcaseParametersEchoValuesRequest(request), [200], (value) => ModelCodecs.decodeValueEcho(value), signal);
    }

    async echoTimes(request: ShowcaseParametersEchoTimesRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.TimeEcho>> {

        return this._client.execute(buildShowcaseParametersEchoTimesRequest(request), [200], (value) => ModelCodecs.decodeTimeEcho(value), signal);
    }

    async echoNames(request: ShowcaseParametersEchoNamesRequest, signal?: AbortSignal): Promise<AsyncIterable<ShowcaseParametersEchoNamesEvent>> {
        const adaptedRequest = { ...request, apiKey: request.apiKey || await this._client.requireApiKey() };
        return this._client.executeEventStream(buildShowcaseParametersEchoNamesRequest(adaptedRequest), [200], decodeShowcaseParametersEchoNamesEvent, signal);
    }

    async echoParts(request: ShowcaseParametersEchoPartsRequest, signal?: AbortSignal): Promise<ApiOperationResult<string[]>> {
        const adaptedRequest = { ...request, apiKey: request.apiKey || await this._client.requireApiKey() };
        return this._client.execute(buildShowcaseParametersEchoPartsRequest(adaptedRequest), [200], (value) => ((value ?? []) as unknown[]).map((item) => String(item)), signal);
    }
}

export interface ShowcaseRoutesApi {
    getUser(request: ShowcaseRoutesGetUserRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    deleteUser(request: ShowcaseRoutesDeleteUserRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    listPosts(request: ShowcaseRoutesListPostsRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    getPost(request: ShowcaseRoutesGetPostRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    getMe(request: ShowcaseRoutesGetMeRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    getMyTeamSection(request: ShowcaseRoutesGetMyTeamSectionRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    getTeamEntry(request: ShowcaseRoutesGetTeamEntryRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
}

export class ShowcaseRoutesApiService implements ShowcaseRoutesApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async getUser(request: ShowcaseRoutesGetUserRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcaseRoutesGetUserRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async deleteUser(request: ShowcaseRoutesDeleteUserRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcaseRoutesDeleteUserRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async listPosts(request: ShowcaseRoutesListPostsRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcaseRoutesListPostsRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async getPost(request: ShowcaseRoutesGetPostRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcaseRoutesGetPostRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async getMe(request: ShowcaseRoutesGetMeRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcaseRoutesGetMeRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async getMyTeamSection(request: ShowcaseRoutesGetMyTeamSectionRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcaseRoutesGetMyTeamSectionRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async getTeamEntry(request: ShowcaseRoutesGetTeamEntryRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcaseRoutesGetTeamEntryRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }
}

export interface ShowcasePathsApi {
    plain(request: ShowcasePathsPlainRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    encoded(request: ShowcasePathsEncodedRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    punctuation(request: ShowcasePathsPunctuationRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    punctuationEncoded(request: ShowcasePathsPunctuationEncodedRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    reserved(request: ShowcasePathsReservedRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    quoted(request: ShowcasePathsQuotedRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    percent(request: ShowcasePathsPercentRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    wildcards(request: ShowcasePathsWildcardsRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    batch(request: ShowcasePathsBatchRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    upper(request: ShowcasePathsUpperRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    lower(request: ShowcasePathsLowerRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    hyphen(request: ShowcasePathsHyphenRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    symbols(request: ShowcasePathsSymbolsRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
}

export class ShowcasePathsApiService implements ShowcasePathsApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async plain(request: ShowcasePathsPlainRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePathsPlainRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async encoded(request: ShowcasePathsEncodedRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePathsEncodedRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async punctuation(request: ShowcasePathsPunctuationRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePathsPunctuationRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async punctuationEncoded(request: ShowcasePathsPunctuationEncodedRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePathsPunctuationEncodedRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async reserved(request: ShowcasePathsReservedRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePathsReservedRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async quoted(request: ShowcasePathsQuotedRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePathsQuotedRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async percent(request: ShowcasePathsPercentRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePathsPercentRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async wildcards(request: ShowcasePathsWildcardsRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePathsWildcardsRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async batch(request: ShowcasePathsBatchRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePathsBatchRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async upper(request: ShowcasePathsUpperRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePathsUpperRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async lower(request: ShowcasePathsLowerRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePathsLowerRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async hyphen(request: ShowcasePathsHyphenRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePathsHyphenRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async symbols(request: ShowcasePathsSymbolsRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePathsSymbolsRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }
}

export interface ShowcasePartialPathsApi {
    item(request: ShowcasePartialPathsItemRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    itemCancel(request: ShowcasePartialPathsItemCancelRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    file(request: ShowcasePartialPathsFileRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    price(request: ShowcasePartialPathsPriceRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
    range(request: ShowcasePartialPathsRangeRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>>;
}

export class ShowcasePartialPathsApiService implements ShowcasePartialPathsApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async item(request: ShowcasePartialPathsItemRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePartialPathsItemRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async itemCancel(request: ShowcasePartialPathsItemCancelRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePartialPathsItemCancelRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async file(request: ShowcasePartialPathsFileRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePartialPathsFileRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async price(request: ShowcasePartialPathsPriceRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePartialPathsPriceRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }

    async range(request: ShowcasePartialPathsRangeRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.RouteEcho>> {

        return this._client.execute(buildShowcasePartialPathsRangeRequest(request), [200], (value) => ModelCodecs.decodeRouteEcho(value), signal);
    }
}

export interface ShowcaseNotesApi {
    echoNotes(request: ShowcaseNotesEchoNotesRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.NotePair>>;
}

export class ShowcaseNotesApiService implements ShowcaseNotesApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async echoNotes(request: ShowcaseNotesEchoNotesRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.NotePair>> {

        return this._client.execute(buildShowcaseNotesEchoNotesRequest(request), [200], (value) => ModelCodecs.decodeNotePair(value), signal);
    }
}

export interface ShowcaseAgreementsApi {
    createAgreement(request: ShowcaseAgreementsCreateAgreementRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.Agreement>>;
    replaceAgreements(request: ShowcaseAgreementsReplaceAgreementsRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.Agreement[]>>;
}

export class ShowcaseAgreementsApiService implements ShowcaseAgreementsApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async createAgreement(request: ShowcaseAgreementsCreateAgreementRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.Agreement>> {

        return this._client.execute(buildShowcaseAgreementsCreateAgreementRequest(request), [200], (value) => ModelCodecs.decodeAgreement(value), signal);
    }

    async replaceAgreements(request: ShowcaseAgreementsReplaceAgreementsRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.Agreement[]>> {

        return this._client.execute(buildShowcaseAgreementsReplaceAgreementsRequest(request), [200], (value) => ((value ?? []) as unknown[]).map((item) => ModelCodecs.decodeAgreement(item)), signal);
    }
}

export interface MetaInfoApi {
    get_(request: MetaInfoGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.ApiMeta>>;
}

export class MetaInfoApiService implements MetaInfoApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async get_(request: MetaInfoGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.ApiMeta>> {

        return this._client.execute(buildMetaInfoGetRequest(request), [200], (value) => ModelCodecs.decodeApiMeta(value), signal);
    }
}

export interface CatalogProductsApi {
    listCategories(request: CatalogProductsListCategoriesRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.ProductCategory[]>>;
    get_(request: CatalogProductsGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.Product>>;
}

export class CatalogProductsApiService implements CatalogProductsApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async listCategories(request: CatalogProductsListCategoriesRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.ProductCategory[]>> {

        return this._client.execute(buildCatalogProductsListCategoriesRequest(request), [200], (value) => ((value ?? []) as unknown[]).map((item) => ModelCodecs.decodeProductCategory(item)), signal);
    }

    async get_(request: CatalogProductsGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.Product>> {

        return this._client.execute(buildCatalogProductsGetRequest(request), [200], (value) => ModelCodecs.decodeProduct(value), signal);
    }
}

export interface TenantProjectApi {
    create(request: TenantProjectCreateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdProject>>;
    update(request: TenantProjectUpdateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdProject>>;
    delete_(request: TenantProjectDeleteRequest, signal?: AbortSignal): Promise<ApiResponse>;
    list(request: TenantProjectListRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedProject[]>>;
    get_(request: TenantProjectGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedProject>>;
    archive(request: TenantProjectArchiveRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdObject>>;
}

export class TenantProjectApiService implements TenantProjectApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async create(request: TenantProjectCreateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdProject>> {

        return this._client.execute(buildTenantProjectCreateRequest(request), [200, 201], (value) => ModelCodecs.decodeIdProject(value), signal);
    }

    async update(request: TenantProjectUpdateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdProject>> {

        return this._client.execute(buildTenantProjectUpdateRequest(request), [200], (value) => ModelCodecs.decodeIdProject(value), signal);
    }

    async delete_(request: TenantProjectDeleteRequest, signal?: AbortSignal): Promise<ApiResponse> {

        return this._client.execute(buildTenantProjectDeleteRequest(request), [200, 204, 205], undefined, signal);
    }

    async list(request: TenantProjectListRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedProject[]>> {

        return this._client.execute(buildTenantProjectListRequest(request), [200], (value) => ((value ?? []) as unknown[]).map((item) => ModelCodecs.decodeIdentifiedProject(item)), signal);
    }

    async get_(request: TenantProjectGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedProject>> {

        return this._client.execute(buildTenantProjectGetRequest(request), [200], (value) => ModelCodecs.decodeIdentifiedProject(value), signal);
    }

    async archive(request: TenantProjectArchiveRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdObject>> {
        const adaptedRequest = { ...request, apiKey: request.apiKey || await this._client.requireApiKey() };
        return this._client.execute(buildTenantProjectArchiveRequest(adaptedRequest), [200, 202], (value) => ModelCodecs.decodeIdObject(value), signal);
    }
}

export interface TenantProjectTaskApi {
    create(request: TenantProjectTaskCreateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdTask>>;
    patch(request: TenantProjectTaskPatchRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdTask>>;
    list(request: TenantProjectTaskListRequest, signal?: AbortSignal): Promise<ApiOperationResult<PagedResults<Models.IdentifiedTask>>>;
    get_(request: TenantProjectTaskGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedTask>>;
    complete(request: TenantProjectTaskCompleteRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdObject>>;
}

export class TenantProjectTaskApiService implements TenantProjectTaskApi {
    private readonly _client: ApiClient;

    constructor(client: ApiClient) {
        this._client = client;
    }

    async create(request: TenantProjectTaskCreateRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdTask>> {

        return this._client.execute(buildTenantProjectTaskCreateRequest(request), [200, 201], (value) => ModelCodecs.decodeIdTask(value), signal);
    }

    async patch(request: TenantProjectTaskPatchRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdTask>> {

        return this._client.execute(buildTenantProjectTaskPatchRequest(request), [200], (value) => ModelCodecs.decodeIdTask(value), signal);
    }

    async list(request: TenantProjectTaskListRequest, signal?: AbortSignal): Promise<ApiOperationResult<PagedResults<Models.IdentifiedTask>>> {

        return this._client.execute(buildTenantProjectTaskListRequest(request), [200], (value) => decodePagedResults(value, (item) => ModelCodecs.decodeIdentifiedTask(item)), signal);
    }

    async get_(request: TenantProjectTaskGetRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdentifiedTask>> {

        return this._client.execute(buildTenantProjectTaskGetRequest(request), [200], (value) => ModelCodecs.decodeIdentifiedTask(value), signal);
    }

    async complete(request: TenantProjectTaskCompleteRequest, signal?: AbortSignal): Promise<ApiOperationResult<Models.IdObject>> {
        const adaptedRequest = { ...request, apiKey: request.apiKey || await this._client.apiKey() || undefined };
        return this._client.execute(buildTenantProjectTaskCompleteRequest(adaptedRequest), [200], (value) => ModelCodecs.decodeIdObject(value), signal);
    }
}

export class AdminApiModule {
    userApi: AdminUserApi;
    roleApi: AdminRoleApi;
    groupApi: AdminGroupApi;
    consentApi: AdminConsentApi;

    constructor(client: ApiClient) {
        this.userApi = new AdminUserApiService(client);
        this.roleApi = new AdminRoleApiService(client);
        this.groupApi = new AdminGroupApiService(client);
        this.consentApi = new AdminConsentApiService(client);
    }
}

export class LocationApiModule {
    structureApi: LocationStructureApi;

    constructor(client: ApiClient) {
        this.structureApi = new LocationStructureApiService(client);
    }
}

export class ShowcaseApiModule {
    sampleModelsApi: ShowcaseSampleModelsApi;
    transportApi: ShowcaseTransportApi;
    eventStreamsApi: ShowcaseEventStreamsApi;
    webSocketsApi: ShowcaseWebSocketsApi;
    parametersApi: ShowcaseParametersApi;
    routesApi: ShowcaseRoutesApi;
    pathsApi: ShowcasePathsApi;
    partialPathsApi: ShowcasePartialPathsApi;
    notesApi: ShowcaseNotesApi;
    agreementsApi: ShowcaseAgreementsApi;

    constructor(client: ApiClient) {
        this.sampleModelsApi = new ShowcaseSampleModelsApiService(client);
        this.transportApi = new ShowcaseTransportApiService(client);
        this.eventStreamsApi = new ShowcaseEventStreamsApiService(client);
        this.webSocketsApi = new ShowcaseWebSocketsApiService(client);
        this.parametersApi = new ShowcaseParametersApiService(client);
        this.routesApi = new ShowcaseRoutesApiService(client);
        this.pathsApi = new ShowcasePathsApiService(client);
        this.partialPathsApi = new ShowcasePartialPathsApiService(client);
        this.notesApi = new ShowcaseNotesApiService(client);
        this.agreementsApi = new ShowcaseAgreementsApiService(client);
    }
}

export class MetaApiModule {
    infoApi: MetaInfoApi;

    constructor(client: ApiClient) {
        this.infoApi = new MetaInfoApiService(client);
    }
}

export class CatalogApiModule {
    productsApi: CatalogProductsApi;

    constructor(client: ApiClient) {
        this.productsApi = new CatalogProductsApiService(client);
    }
}

export class TenantApiModule {
    projectApi: TenantProjectApi;
    projectTaskApi: TenantProjectTaskApi;

    constructor(client: ApiClient) {
        this.projectApi = new TenantProjectApiService(client);
        this.projectTaskApi = new TenantProjectTaskApiService(client);
    }
}

export class ApiModules {
    adminModule: AdminApiModule;
    locationModule: LocationApiModule;
    showcaseModule: ShowcaseApiModule;
    metaModule: MetaApiModule;
    catalogModule: CatalogApiModule;
    tenantModule: TenantApiModule;

    constructor(client: ApiClient) {
        this.adminModule = new AdminApiModule(client);
        this.locationModule = new LocationApiModule(client);
        this.showcaseModule = new ShowcaseApiModule(client);
        this.metaModule = new MetaApiModule(client);
        this.catalogModule = new CatalogApiModule(client);
        this.tenantModule = new TenantApiModule(client);
    }
}
