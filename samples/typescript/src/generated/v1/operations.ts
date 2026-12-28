// Generated code. Do not edit. Generator: TypeScriptApiGenerator.

import type {
    ApiClient,
    ApiOperationResult,
    ApiRequest
} from "../runtime.js";
import {
    encodeFormValue,
    encodePathValue
} from "../runtime.js";
import type * as Models from "./models.js";
import * as ModelCodecs from "./models.js";

export interface MetaInfoGetRequest {

}

export interface CatalogProductsListCategoriesRequest {

}

export interface CatalogProductsGetRequest {
    productId: string;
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
    const path = { kind: "relative" as const, path: "/api/v1/categories" };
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
    let requestPath = "/api/v1/products/{product_id}";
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

export class ApiModules {
    metaModule: MetaApiModule;
    catalogModule: CatalogApiModule;

    constructor(client: ApiClient) {
        this.metaModule = new MetaApiModule(client);
        this.catalogModule = new CatalogApiModule(client);
    }
}
