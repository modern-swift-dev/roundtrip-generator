// Generated code. Do not edit. Generator: TypeScriptApiGenerator.


import type { DateInterval, LocalizedData, PagedResults, PatchableValue } from "../runtime.js";
import * as runtime from "../runtime.js";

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
    name: string;
    priceCents: number;
}

export function decodeProduct(value: unknown): Product {
    const object = (value ?? {}) as Record<string, unknown>;

    return {
        id: String(object["id"]),
        name: String(object["name"]),
        priceCents: Number(object["price_cents"]),
    };
}

export function encodeProduct(value: Product): unknown {
    const output: Record<string, unknown> = {};
    output["id"] = runtime.encodeJsonValue(value.id);
    output["name"] = runtime.encodeJsonValue(value.name);
    output["price_cents"] = runtime.encodeJsonValue(value.priceCents);
    return output;
}
