// Generated code. Do not edit. Generator: TypeScriptApiGenerator.

import { queryOptions } from "@tanstack/react-query";
import type {
    CatalogProductsApi,
    CatalogProductsGetRequest,
    CatalogProductsListCategoriesRequest,
    MetaInfoApi,
    MetaInfoGetRequest
} from "./operations.js";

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
    return [...keyPrefix, "v1", "CatalogProductsApi", "listCategories", request] as const;
}

export function catalogProductsListCategoriesQueryOptions(api: CatalogProductsApi, request: CatalogProductsListCategoriesRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: catalogProductsListCategoriesKey(request, keyPrefix),
        queryFn: ({ signal }) => api.listCategories(request, signal)
    });
}

export function catalogProductsGetKey(request: CatalogProductsGetRequest, keyPrefix: readonly unknown[] = []) {
    return [...keyPrefix, "v1", "CatalogProductsApi", "get_", request] as const;
}

export function catalogProductsGetQueryOptions(api: CatalogProductsApi, request: CatalogProductsGetRequest, keyPrefix: readonly unknown[] = []) {
    return queryOptions({
        queryKey: catalogProductsGetKey(request, keyPrefix),
        queryFn: ({ signal }) => api.get_(request, signal)
    });
}
