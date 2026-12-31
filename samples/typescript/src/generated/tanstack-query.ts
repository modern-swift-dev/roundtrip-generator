// Generated code. Do not edit. Generator: TypeScriptApiGenerator.

import { mutationOptions, queryOptions } from "@tanstack/react-query";
import type {
    AdminConsentApi,
    AdminConsentCreateRequest,
    AdminConsentGetRequest,
    AdminConsentPatchRequest,
    AdminGroupApi,
    AdminGroupCreateRequest,
    AdminGroupDeleteRequest,
    AdminGroupGetRequest,
    AdminGroupListRequest,
    AdminGroupPatchRequest,
    AdminGroupUpdateRequest,
    AdminRoleApi,
    AdminRoleCreateRequest,
    AdminRoleDeleteRequest,
    AdminRoleGetRequest,
    AdminRoleListRequest,
    AdminRolePatchRequest,
    AdminRoleUpdateRequest,
    AdminUserApi,
    AdminUserCreateRequest,
    AdminUserDeleteRequest,
    AdminUserGetRequest,
    AdminUserListRequest,
    AdminUserPatchRequest,
    AdminUserUpdateRequest,
    CatalogProductsApi,
    CatalogProductsGetRequest,
    CatalogProductsListCategoriesRequest,
    LocationStructureApi,
    LocationStructureCreateRequest,
    LocationStructureDeleteRequest,
    LocationStructureGetRequest,
    LocationStructureListRequest,
    LocationStructurePatchRequest,
    LocationStructureUpdateRequest,
    MetaInfoApi,
    MetaInfoGetRequest,
    ShowcaseAgreementsApi,
    ShowcaseAgreementsCreateAgreementRequest,
    ShowcaseAgreementsReplaceAgreementsRequest,
    ShowcaseNotesApi,
    ShowcaseNotesEchoNotesRequest,
    ShowcaseParametersApi,
    ShowcaseParametersEchoDatesRequest,
    ShowcaseParametersEchoPartsRequest,
    ShowcaseParametersEchoTimesRequest,
    ShowcaseParametersEchoValuesRequest,
    ShowcasePartialPathsApi,
    ShowcasePartialPathsFileRequest,
    ShowcasePartialPathsItemCancelRequest,
    ShowcasePartialPathsItemRequest,
    ShowcasePartialPathsPriceRequest,
    ShowcasePartialPathsRangeRequest,
    ShowcasePathsApi,
    ShowcasePathsBatchRequest,
    ShowcasePathsEncodedRequest,
    ShowcasePathsHyphenRequest,
    ShowcasePathsLowerRequest,
    ShowcasePathsPercentRequest,
    ShowcasePathsPlainRequest,
    ShowcasePathsPunctuationEncodedRequest,
    ShowcasePathsPunctuationRequest,
    ShowcasePathsQuotedRequest,
    ShowcasePathsReservedRequest,
    ShowcasePathsSymbolsRequest,
    ShowcasePathsUpperRequest,
    ShowcasePathsWildcardsRequest,
    ShowcaseRoutesApi,
    ShowcaseRoutesDeleteUserRequest,
    ShowcaseRoutesGetMeRequest,
    ShowcaseRoutesGetMyTeamSectionRequest,
    ShowcaseRoutesGetPostRequest,
    ShowcaseRoutesGetTeamEntryRequest,
    ShowcaseRoutesGetUserRequest,
    ShowcaseRoutesListPostsRequest,
    ShowcaseSampleModelsApi,
    ShowcaseSampleModelsCreateNotificationRequest,
    ShowcaseSampleModelsFollowRuntimeUrlRequest,
    ShowcaseSampleModelsGetMatrixRequest,
    ShowcaseTransportApi,
    ShowcaseTransportDeleteWithBodyRequest,
    ShowcaseTransportUploadBinaryRequest,
    ShowcaseTransportUploadFileRequest,
    ShowcaseTransportUploadImageRequest,
    ShowcaseTransportUploadMultipartRequest,
    TenantProjectApi,
    TenantProjectArchiveRequest,
    TenantProjectCreateRequest,
    TenantProjectDeleteRequest,
    TenantProjectGetRequest,
    TenantProjectListRequest,
    TenantProjectTaskApi,
    TenantProjectTaskCompleteRequest,
    TenantProjectTaskCreateRequest,
    TenantProjectTaskGetRequest,
    TenantProjectTaskListRequest,
    TenantProjectTaskPatchRequest,
    TenantProjectUpdateRequest
} from "./operations.js";

export function adminUserCreateMutationOptions(api: AdminUserApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "AdminUserApi", "create"] as const,
        mutationFn: (request: AdminUserCreateRequest) => api.create(request)
    });
}

export function adminUserUpdateMutationOptions(api: AdminUserApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "AdminUserApi", "update"] as const,
        mutationFn: (request: AdminUserUpdateRequest) => api.update(request)
    });
}

export function adminUserPatchMutationOptions(api: AdminUserApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "AdminUserApi", "patch"] as const,
        mutationFn: (request: AdminUserPatchRequest) => api.patch(request)
    });
}

export function adminUserDeleteMutationOptions(api: AdminUserApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "AdminUserApi", "delete_"] as const,
        mutationFn: (request: AdminUserDeleteRequest) => api.delete_(request)
    });
}

export function adminUserListKey(request: AdminUserListRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "AdminUserApi", "list", request] as const;
}

export function adminUserListQueryOptions(api: AdminUserApi, request: AdminUserListRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: adminUserListKey(request, keyPrefix),
        queryFn: ({ signal }) => api.list(request, signal)
    });
}

export function adminUserGetKey(request: AdminUserGetRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "AdminUserApi", "get_", request] as const;
}

export function adminUserGetQueryOptions(api: AdminUserApi, request: AdminUserGetRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: adminUserGetKey(request, keyPrefix),
        queryFn: ({ signal }) => api.get_(request, signal)
    });
}

export function adminRoleCreateMutationOptions(api: AdminRoleApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "AdminRoleApi", "create"] as const,
        mutationFn: (request: AdminRoleCreateRequest) => api.create(request)
    });
}

export function adminRoleUpdateMutationOptions(api: AdminRoleApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "AdminRoleApi", "update"] as const,
        mutationFn: (request: AdminRoleUpdateRequest) => api.update(request)
    });
}

export function adminRolePatchMutationOptions(api: AdminRoleApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "AdminRoleApi", "patch"] as const,
        mutationFn: (request: AdminRolePatchRequest) => api.patch(request)
    });
}

export function adminRoleDeleteMutationOptions(api: AdminRoleApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "AdminRoleApi", "delete_"] as const,
        mutationFn: (request: AdminRoleDeleteRequest) => api.delete_(request)
    });
}

export function adminRoleListKey(request: AdminRoleListRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "AdminRoleApi", "list", request] as const;
}

export function adminRoleListQueryOptions(api: AdminRoleApi, request: AdminRoleListRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: adminRoleListKey(request, keyPrefix),
        queryFn: ({ signal }) => api.list(request, signal)
    });
}

export function adminRoleGetKey(request: AdminRoleGetRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "AdminRoleApi", "get_", request] as const;
}

export function adminRoleGetQueryOptions(api: AdminRoleApi, request: AdminRoleGetRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: adminRoleGetKey(request, keyPrefix),
        queryFn: ({ signal }) => api.get_(request, signal)
    });
}

export function adminGroupCreateMutationOptions(api: AdminGroupApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "AdminGroupApi", "create"] as const,
        mutationFn: (request: AdminGroupCreateRequest) => api.create(request)
    });
}

export function adminGroupUpdateMutationOptions(api: AdminGroupApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "AdminGroupApi", "update"] as const,
        mutationFn: (request: AdminGroupUpdateRequest) => api.update(request)
    });
}

export function adminGroupPatchMutationOptions(api: AdminGroupApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "AdminGroupApi", "patch"] as const,
        mutationFn: (request: AdminGroupPatchRequest) => api.patch(request)
    });
}

export function adminGroupDeleteMutationOptions(api: AdminGroupApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "AdminGroupApi", "delete_"] as const,
        mutationFn: (request: AdminGroupDeleteRequest) => api.delete_(request)
    });
}

export function adminGroupListKey(request: AdminGroupListRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "AdminGroupApi", "list", request] as const;
}

export function adminGroupListQueryOptions(api: AdminGroupApi, request: AdminGroupListRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: adminGroupListKey(request, keyPrefix),
        queryFn: ({ signal }) => api.list(request, signal)
    });
}

export function adminGroupGetKey(request: AdminGroupGetRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "AdminGroupApi", "get_", request] as const;
}

export function adminGroupGetQueryOptions(api: AdminGroupApi, request: AdminGroupGetRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: adminGroupGetKey(request, keyPrefix),
        queryFn: ({ signal }) => api.get_(request, signal)
    });
}

export function adminConsentCreateMutationOptions(api: AdminConsentApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "AdminConsentApi", "create"] as const,
        mutationFn: (request: AdminConsentCreateRequest) => api.create(request)
    });
}

export function adminConsentPatchMutationOptions(api: AdminConsentApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "AdminConsentApi", "patch"] as const,
        mutationFn: (request: AdminConsentPatchRequest) => api.patch(request)
    });
}

export function adminConsentGetKey(request: AdminConsentGetRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "AdminConsentApi", "get_", request] as const;
}

export function adminConsentGetQueryOptions(api: AdminConsentApi, request: AdminConsentGetRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: adminConsentGetKey(request, keyPrefix),
        queryFn: ({ signal }) => api.get_(request, signal)
    });
}

export function locationStructureCreateMutationOptions(api: LocationStructureApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "LocationStructureApi", "create"] as const,
        mutationFn: (request: LocationStructureCreateRequest) => api.create(request)
    });
}

export function locationStructureUpdateMutationOptions(api: LocationStructureApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "LocationStructureApi", "update"] as const,
        mutationFn: (request: LocationStructureUpdateRequest) => api.update(request)
    });
}

export function locationStructurePatchMutationOptions(api: LocationStructureApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "LocationStructureApi", "patch"] as const,
        mutationFn: (request: LocationStructurePatchRequest) => api.patch(request)
    });
}

export function locationStructureDeleteMutationOptions(api: LocationStructureApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "LocationStructureApi", "delete_"] as const,
        mutationFn: (request: LocationStructureDeleteRequest) => api.delete_(request)
    });
}

export function locationStructureListKey(request: LocationStructureListRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "LocationStructureApi", "list", request] as const;
}

export function locationStructureListQueryOptions(api: LocationStructureApi, request: LocationStructureListRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: locationStructureListKey(request, keyPrefix),
        queryFn: ({ signal }) => api.list(request, signal)
    });
}

export function locationStructureGetKey(request: LocationStructureGetRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "LocationStructureApi", "get_", request] as const;
}

export function locationStructureGetQueryOptions(api: LocationStructureApi, request: LocationStructureGetRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: locationStructureGetKey(request, keyPrefix),
        queryFn: ({ signal }) => api.get_(request, signal)
    });
}

export function showcaseSampleModelsGetMatrixKey(request: ShowcaseSampleModelsGetMatrixRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcaseSampleModelsApi", "getMatrix", request] as const;
}

export function showcaseSampleModelsGetMatrixQueryOptions(api: ShowcaseSampleModelsApi, request: ShowcaseSampleModelsGetMatrixRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcaseSampleModelsGetMatrixKey(request, keyPrefix),
        queryFn: ({ signal }) => api.getMatrix(request, signal)
    });
}

export function showcaseSampleModelsCreateNotificationMutationOptions(api: ShowcaseSampleModelsApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "ShowcaseSampleModelsApi", "createNotification"] as const,
        mutationFn: (request: ShowcaseSampleModelsCreateNotificationRequest) => api.createNotification(request)
    });
}

export function showcaseSampleModelsFollowRuntimeUrlKey(request: ShowcaseSampleModelsFollowRuntimeUrlRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcaseSampleModelsApi", "followRuntimeUrl", request] as const;
}

export function showcaseSampleModelsFollowRuntimeUrlQueryOptions(api: ShowcaseSampleModelsApi, request: ShowcaseSampleModelsFollowRuntimeUrlRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcaseSampleModelsFollowRuntimeUrlKey(request, keyPrefix),
        queryFn: ({ signal }) => api.followRuntimeUrl(request, signal)
    });
}

export function showcaseTransportUploadMultipartMutationOptions(api: ShowcaseTransportApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "ShowcaseTransportApi", "uploadMultipart"] as const,
        mutationFn: (request: ShowcaseTransportUploadMultipartRequest) => api.uploadMultipart(request)
    });
}

export function showcaseTransportUploadFileMutationOptions(api: ShowcaseTransportApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "ShowcaseTransportApi", "uploadFile"] as const,
        mutationFn: (request: ShowcaseTransportUploadFileRequest) => api.uploadFile(request)
    });
}

export function showcaseTransportUploadBinaryMutationOptions(api: ShowcaseTransportApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "ShowcaseTransportApi", "uploadBinary"] as const,
        mutationFn: (request: ShowcaseTransportUploadBinaryRequest) => api.uploadBinary(request)
    });
}

export function showcaseTransportUploadImageMutationOptions(api: ShowcaseTransportApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "ShowcaseTransportApi", "uploadImage"] as const,
        mutationFn: (request: ShowcaseTransportUploadImageRequest) => api.uploadImage(request)
    });
}

export function showcaseTransportDeleteWithBodyMutationOptions(api: ShowcaseTransportApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "ShowcaseTransportApi", "deleteWithBody"] as const,
        mutationFn: (request: ShowcaseTransportDeleteWithBodyRequest) => api.deleteWithBody(request)
    });
}

export function showcaseParametersEchoDatesKey(request: ShowcaseParametersEchoDatesRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcaseParametersApi", "echoDates", request] as const;
}

export function showcaseParametersEchoDatesQueryOptions(api: ShowcaseParametersApi, request: ShowcaseParametersEchoDatesRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcaseParametersEchoDatesKey(request, keyPrefix),
        queryFn: ({ signal }) => api.echoDates(request, signal)
    });
}

export function showcaseParametersEchoValuesKey(request: ShowcaseParametersEchoValuesRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcaseParametersApi", "echoValues", request] as const;
}

export function showcaseParametersEchoValuesQueryOptions(api: ShowcaseParametersApi, request: ShowcaseParametersEchoValuesRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcaseParametersEchoValuesKey(request, keyPrefix),
        queryFn: ({ signal }) => api.echoValues(request, signal)
    });
}

export function showcaseParametersEchoTimesMutationOptions(api: ShowcaseParametersApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "ShowcaseParametersApi", "echoTimes"] as const,
        mutationFn: (request: ShowcaseParametersEchoTimesRequest) => api.echoTimes(request)
    });
}

export function showcaseParametersEchoPartsMutationOptions(api: ShowcaseParametersApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "ShowcaseParametersApi", "echoParts"] as const,
        mutationFn: (request: ShowcaseParametersEchoPartsRequest) => api.echoParts(request)
    });
}

export function showcaseRoutesGetUserKey(request: ShowcaseRoutesGetUserRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcaseRoutesApi", "getUser", request] as const;
}

export function showcaseRoutesGetUserQueryOptions(api: ShowcaseRoutesApi, request: ShowcaseRoutesGetUserRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcaseRoutesGetUserKey(request, keyPrefix),
        queryFn: ({ signal }) => api.getUser(request, signal)
    });
}

export function showcaseRoutesDeleteUserMutationOptions(api: ShowcaseRoutesApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "ShowcaseRoutesApi", "deleteUser"] as const,
        mutationFn: (request: ShowcaseRoutesDeleteUserRequest) => api.deleteUser(request)
    });
}

export function showcaseRoutesListPostsKey(request: ShowcaseRoutesListPostsRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcaseRoutesApi", "listPosts", request] as const;
}

export function showcaseRoutesListPostsQueryOptions(api: ShowcaseRoutesApi, request: ShowcaseRoutesListPostsRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcaseRoutesListPostsKey(request, keyPrefix),
        queryFn: ({ signal }) => api.listPosts(request, signal)
    });
}

export function showcaseRoutesGetPostKey(request: ShowcaseRoutesGetPostRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcaseRoutesApi", "getPost", request] as const;
}

export function showcaseRoutesGetPostQueryOptions(api: ShowcaseRoutesApi, request: ShowcaseRoutesGetPostRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcaseRoutesGetPostKey(request, keyPrefix),
        queryFn: ({ signal }) => api.getPost(request, signal)
    });
}

export function showcaseRoutesGetMeKey(request: ShowcaseRoutesGetMeRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcaseRoutesApi", "getMe", request] as const;
}

export function showcaseRoutesGetMeQueryOptions(api: ShowcaseRoutesApi, request: ShowcaseRoutesGetMeRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcaseRoutesGetMeKey(request, keyPrefix),
        queryFn: ({ signal }) => api.getMe(request, signal)
    });
}

export function showcaseRoutesGetMyTeamSectionKey(request: ShowcaseRoutesGetMyTeamSectionRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcaseRoutesApi", "getMyTeamSection", request] as const;
}

export function showcaseRoutesGetMyTeamSectionQueryOptions(api: ShowcaseRoutesApi, request: ShowcaseRoutesGetMyTeamSectionRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcaseRoutesGetMyTeamSectionKey(request, keyPrefix),
        queryFn: ({ signal }) => api.getMyTeamSection(request, signal)
    });
}

export function showcaseRoutesGetTeamEntryKey(request: ShowcaseRoutesGetTeamEntryRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcaseRoutesApi", "getTeamEntry", request] as const;
}

export function showcaseRoutesGetTeamEntryQueryOptions(api: ShowcaseRoutesApi, request: ShowcaseRoutesGetTeamEntryRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcaseRoutesGetTeamEntryKey(request, keyPrefix),
        queryFn: ({ signal }) => api.getTeamEntry(request, signal)
    });
}

export function showcasePathsPlainKey(request: ShowcasePathsPlainRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePathsApi", "plain", request] as const;
}

export function showcasePathsPlainQueryOptions(api: ShowcasePathsApi, request: ShowcasePathsPlainRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePathsPlainKey(request, keyPrefix),
        queryFn: ({ signal }) => api.plain(request, signal)
    });
}

export function showcasePathsEncodedKey(request: ShowcasePathsEncodedRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePathsApi", "encoded", request] as const;
}

export function showcasePathsEncodedQueryOptions(api: ShowcasePathsApi, request: ShowcasePathsEncodedRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePathsEncodedKey(request, keyPrefix),
        queryFn: ({ signal }) => api.encoded(request, signal)
    });
}

export function showcasePathsPunctuationKey(request: ShowcasePathsPunctuationRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePathsApi", "punctuation", request] as const;
}

export function showcasePathsPunctuationQueryOptions(api: ShowcasePathsApi, request: ShowcasePathsPunctuationRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePathsPunctuationKey(request, keyPrefix),
        queryFn: ({ signal }) => api.punctuation(request, signal)
    });
}

export function showcasePathsPunctuationEncodedKey(request: ShowcasePathsPunctuationEncodedRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePathsApi", "punctuationEncoded", request] as const;
}

export function showcasePathsPunctuationEncodedQueryOptions(api: ShowcasePathsApi, request: ShowcasePathsPunctuationEncodedRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePathsPunctuationEncodedKey(request, keyPrefix),
        queryFn: ({ signal }) => api.punctuationEncoded(request, signal)
    });
}

export function showcasePathsReservedKey(request: ShowcasePathsReservedRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePathsApi", "reserved", request] as const;
}

export function showcasePathsReservedQueryOptions(api: ShowcasePathsApi, request: ShowcasePathsReservedRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePathsReservedKey(request, keyPrefix),
        queryFn: ({ signal }) => api.reserved(request, signal)
    });
}

export function showcasePathsQuotedKey(request: ShowcasePathsQuotedRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePathsApi", "quoted", request] as const;
}

export function showcasePathsQuotedQueryOptions(api: ShowcasePathsApi, request: ShowcasePathsQuotedRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePathsQuotedKey(request, keyPrefix),
        queryFn: ({ signal }) => api.quoted(request, signal)
    });
}

export function showcasePathsPercentKey(request: ShowcasePathsPercentRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePathsApi", "percent", request] as const;
}

export function showcasePathsPercentQueryOptions(api: ShowcasePathsApi, request: ShowcasePathsPercentRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePathsPercentKey(request, keyPrefix),
        queryFn: ({ signal }) => api.percent(request, signal)
    });
}

export function showcasePathsWildcardsKey(request: ShowcasePathsWildcardsRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePathsApi", "wildcards", request] as const;
}

export function showcasePathsWildcardsQueryOptions(api: ShowcasePathsApi, request: ShowcasePathsWildcardsRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePathsWildcardsKey(request, keyPrefix),
        queryFn: ({ signal }) => api.wildcards(request, signal)
    });
}

export function showcasePathsBatchKey(request: ShowcasePathsBatchRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePathsApi", "batch", request] as const;
}

export function showcasePathsBatchQueryOptions(api: ShowcasePathsApi, request: ShowcasePathsBatchRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePathsBatchKey(request, keyPrefix),
        queryFn: ({ signal }) => api.batch(request, signal)
    });
}

export function showcasePathsUpperKey(request: ShowcasePathsUpperRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePathsApi", "upper", request] as const;
}

export function showcasePathsUpperQueryOptions(api: ShowcasePathsApi, request: ShowcasePathsUpperRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePathsUpperKey(request, keyPrefix),
        queryFn: ({ signal }) => api.upper(request, signal)
    });
}

export function showcasePathsLowerKey(request: ShowcasePathsLowerRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePathsApi", "lower", request] as const;
}

export function showcasePathsLowerQueryOptions(api: ShowcasePathsApi, request: ShowcasePathsLowerRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePathsLowerKey(request, keyPrefix),
        queryFn: ({ signal }) => api.lower(request, signal)
    });
}

export function showcasePathsHyphenKey(request: ShowcasePathsHyphenRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePathsApi", "hyphen", request] as const;
}

export function showcasePathsHyphenQueryOptions(api: ShowcasePathsApi, request: ShowcasePathsHyphenRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePathsHyphenKey(request, keyPrefix),
        queryFn: ({ signal }) => api.hyphen(request, signal)
    });
}

export function showcasePathsSymbolsKey(request: ShowcasePathsSymbolsRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePathsApi", "symbols", request] as const;
}

export function showcasePathsSymbolsQueryOptions(api: ShowcasePathsApi, request: ShowcasePathsSymbolsRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePathsSymbolsKey(request, keyPrefix),
        queryFn: ({ signal }) => api.symbols(request, signal)
    });
}

export function showcasePartialPathsItemKey(request: ShowcasePartialPathsItemRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePartialPathsApi", "item", request] as const;
}

export function showcasePartialPathsItemQueryOptions(api: ShowcasePartialPathsApi, request: ShowcasePartialPathsItemRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePartialPathsItemKey(request, keyPrefix),
        queryFn: ({ signal }) => api.item(request, signal)
    });
}

export function showcasePartialPathsItemCancelKey(request: ShowcasePartialPathsItemCancelRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePartialPathsApi", "itemCancel", request] as const;
}

export function showcasePartialPathsItemCancelQueryOptions(api: ShowcasePartialPathsApi, request: ShowcasePartialPathsItemCancelRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePartialPathsItemCancelKey(request, keyPrefix),
        queryFn: ({ signal }) => api.itemCancel(request, signal)
    });
}

export function showcasePartialPathsFileKey(request: ShowcasePartialPathsFileRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePartialPathsApi", "file", request] as const;
}

export function showcasePartialPathsFileQueryOptions(api: ShowcasePartialPathsApi, request: ShowcasePartialPathsFileRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePartialPathsFileKey(request, keyPrefix),
        queryFn: ({ signal }) => api.file(request, signal)
    });
}

export function showcasePartialPathsPriceKey(request: ShowcasePartialPathsPriceRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePartialPathsApi", "price", request] as const;
}

export function showcasePartialPathsPriceQueryOptions(api: ShowcasePartialPathsApi, request: ShowcasePartialPathsPriceRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePartialPathsPriceKey(request, keyPrefix),
        queryFn: ({ signal }) => api.price(request, signal)
    });
}

export function showcasePartialPathsRangeKey(request: ShowcasePartialPathsRangeRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "ShowcasePartialPathsApi", "range", request] as const;
}

export function showcasePartialPathsRangeQueryOptions(api: ShowcasePartialPathsApi, request: ShowcasePartialPathsRangeRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: showcasePartialPathsRangeKey(request, keyPrefix),
        queryFn: ({ signal }) => api.range(request, signal)
    });
}

export function showcaseNotesEchoNotesMutationOptions(api: ShowcaseNotesApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "ShowcaseNotesApi", "echoNotes"] as const,
        mutationFn: (request: ShowcaseNotesEchoNotesRequest) => api.echoNotes(request)
    });
}

export function showcaseAgreementsCreateAgreementMutationOptions(api: ShowcaseAgreementsApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "ShowcaseAgreementsApi", "createAgreement"] as const,
        mutationFn: (request: ShowcaseAgreementsCreateAgreementRequest) => api.createAgreement(request)
    });
}

export function showcaseAgreementsReplaceAgreementsMutationOptions(api: ShowcaseAgreementsApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "ShowcaseAgreementsApi", "replaceAgreements"] as const,
        mutationFn: (request: ShowcaseAgreementsReplaceAgreementsRequest) => api.replaceAgreements(request)
    });
}

export function metaInfoGetKey(request: MetaInfoGetRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "MetaInfoApi", "get_", request] as const;
}

export function metaInfoGetQueryOptions(api: MetaInfoApi, request: MetaInfoGetRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: metaInfoGetKey(request, keyPrefix),
        queryFn: ({ signal }) => api.get_(request, signal)
    });
}

export function catalogProductsListCategoriesKey(request: CatalogProductsListCategoriesRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "v2", "CatalogProductsApi", "listCategories", request] as const;
}

export function catalogProductsListCategoriesQueryOptions(api: CatalogProductsApi, request: CatalogProductsListCategoriesRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: catalogProductsListCategoriesKey(request, keyPrefix),
        queryFn: ({ signal }) => api.listCategories(request, signal)
    });
}

export function catalogProductsGetKey(request: CatalogProductsGetRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "v2", "CatalogProductsApi", "get_", request] as const;
}

export function catalogProductsGetQueryOptions(api: CatalogProductsApi, request: CatalogProductsGetRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: catalogProductsGetKey(request, keyPrefix),
        queryFn: ({ signal }) => api.get_(request, signal)
    });
}

export function tenantProjectCreateMutationOptions(api: TenantProjectApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "TenantProjectApi", "create"] as const,
        mutationFn: (request: TenantProjectCreateRequest) => api.create(request)
    });
}

export function tenantProjectUpdateMutationOptions(api: TenantProjectApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "TenantProjectApi", "update"] as const,
        mutationFn: (request: TenantProjectUpdateRequest) => api.update(request)
    });
}

export function tenantProjectDeleteMutationOptions(api: TenantProjectApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "TenantProjectApi", "delete_"] as const,
        mutationFn: (request: TenantProjectDeleteRequest) => api.delete_(request)
    });
}

export function tenantProjectListKey(request: TenantProjectListRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "TenantProjectApi", "list", request] as const;
}

export function tenantProjectListQueryOptions(api: TenantProjectApi, request: TenantProjectListRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: tenantProjectListKey(request, keyPrefix),
        queryFn: ({ signal }) => api.list(request, signal)
    });
}

export function tenantProjectGetKey(request: TenantProjectGetRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "TenantProjectApi", "get_", request] as const;
}

export function tenantProjectGetQueryOptions(api: TenantProjectApi, request: TenantProjectGetRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: tenantProjectGetKey(request, keyPrefix),
        queryFn: ({ signal }) => api.get_(request, signal)
    });
}

export function tenantProjectArchiveMutationOptions(api: TenantProjectApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "TenantProjectApi", "archive"] as const,
        mutationFn: (request: TenantProjectArchiveRequest) => api.archive(request)
    });
}

export function tenantProjectTaskCreateMutationOptions(api: TenantProjectTaskApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "TenantProjectTaskApi", "create"] as const,
        mutationFn: (request: TenantProjectTaskCreateRequest) => api.create(request)
    });
}

export function tenantProjectTaskPatchMutationOptions(api: TenantProjectTaskApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "TenantProjectTaskApi", "patch"] as const,
        mutationFn: (request: TenantProjectTaskPatchRequest) => api.patch(request)
    });
}

export function tenantProjectTaskListKey(request: TenantProjectTaskListRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "TenantProjectTaskApi", "list", request] as const;
}

export function tenantProjectTaskListQueryOptions(api: TenantProjectTaskApi, request: TenantProjectTaskListRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: tenantProjectTaskListKey(request, keyPrefix),
        queryFn: ({ signal }) => api.list(request, signal)
    });
}

export function tenantProjectTaskGetKey(request: TenantProjectTaskGetRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "TenantProjectTaskApi", "get_", request] as const;
}

export function tenantProjectTaskGetQueryOptions(api: TenantProjectTaskApi, request: TenantProjectTaskGetRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: tenantProjectTaskGetKey(request, keyPrefix),
        queryFn: ({ signal }) => api.get_(request, signal)
    });
}

export function tenantProjectTaskCompleteMutationOptions(api: TenantProjectTaskApi, keyPrefix: readonly unknown[] = []) {
    return mutationOptions({
        mutationKey: [...keyPrefix, "TenantProjectTaskApi", "complete"] as const,
        mutationFn: (request: TenantProjectTaskCompleteRequest) => api.complete(request)
    });
}
