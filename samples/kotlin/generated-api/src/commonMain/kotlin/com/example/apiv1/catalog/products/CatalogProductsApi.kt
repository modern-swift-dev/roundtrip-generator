// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.apiv1.catalog.products

import com.example.api.ApiOperationResult
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.apiv1.catalog.products.models.Product
import com.example.apiv1.catalog.shared.ProductCategory
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.serialization.serializer
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("V1CatalogProductsApi")
interface CatalogProductsApi {
    @NativeCoroutines
    suspend fun listCategories(request: ListCategoriesOperation.Request): ApiOperationResult<List<ProductCategory>>

    @NativeCoroutines
    suspend fun `get`(request: GetOperation.Request): ApiOperationResult<Product>
}


@ObjCName("V1CatalogProductsApiService")
class CatalogProductsApiService(
    private val client: RestClient,
) : CatalogProductsApi {
    override suspend fun listCategories(request: ListCategoriesOperation.Request): ApiOperationResult<List<ProductCategory>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<ProductCategory>>(typeName = "List<ProductCategory>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun `get`(request: GetOperation.Request): ApiOperationResult<Product> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Product>(typeName = "Product", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
