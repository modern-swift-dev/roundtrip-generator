// Generated code. Do not edit.
package com.example.apiv1.catalog.products

import com.example.apiv1.ApiOperationResult
import com.example.apiv1.ApiResponse
import com.example.apiv1.ApiResponseType
import com.example.apiv1.RestClient
import com.example.apiv1.catalog.products.models.Product
import com.example.apiv1.catalog.shared.ProductCategory
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines

interface CatalogProductsApi {
    @NativeCoroutines
    suspend fun listCategories(request: ListCategoriesOperation.Request): ApiOperationResult<List<ProductCategory>>

    @NativeCoroutines
    suspend fun `get`(request: GetOperation.Request): ApiOperationResult<Product>
}


class CatalogProductsApiService(
    private val client: RestClient,
) : CatalogProductsApi {
    override suspend fun listCategories(request: ListCategoriesOperation.Request): ApiOperationResult<List<ProductCategory>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<ProductCategory>>(typeName = "List<ProductCategory>", mimeType = "application/json"),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun `get`(request: GetOperation.Request): ApiOperationResult<Product> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Product>(typeName = "Product", mimeType = "application/json"),
            validStatusCodes = setOf(200),
        )
    }
}
