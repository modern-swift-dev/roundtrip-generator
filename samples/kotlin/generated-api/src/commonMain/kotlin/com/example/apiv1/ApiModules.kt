// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.apiv1

import com.example.api.ApiError
import com.example.api.RestClient
import com.example.apiv1.catalog.products.CatalogProductsApi
import com.example.apiv1.catalog.products.CatalogProductsApiService
import com.example.apiv1.meta.info.MetaInfoApi
import com.example.apiv1.meta.info.MetaInfoApiService
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.SharedFlow
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("V1MetaApiModule")
data class MetaApiModule(
    val infoApi: MetaInfoApi,
) {
    constructor(client: RestClient) : this(
        infoApi = MetaInfoApiService(client = client),
    )
}

@ObjCName("V1CatalogApiModule")
data class CatalogApiModule(
    val productsApi: CatalogProductsApi,
) {
    constructor(client: RestClient) : this(
        productsApi = CatalogProductsApiService(client = client),
    )
}

@ObjCName("V1ApiModules")
data class ApiModules(
    val metaModule: MetaApiModule,
    val catalogModule: CatalogApiModule,
    @NativeCoroutines
    val errors: SharedFlow<ApiError> = MutableSharedFlow(),
) {
    constructor(client: RestClient) : this(
        metaModule = MetaApiModule(client = client),
        catalogModule = CatalogApiModule(client = client),
        errors = client.errors,
    )
}
