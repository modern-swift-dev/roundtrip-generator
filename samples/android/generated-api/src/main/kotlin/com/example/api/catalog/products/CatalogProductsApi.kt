// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.catalog.products

import com.example.api.ApiOperationResult
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.catalog.products.models.Money
import com.example.api.catalog.products.models.Product
import com.example.api.catalog.shared.ProductCategory
import com.example.api.toApiPathSegment
import kotlinx.serialization.serializer

interface CatalogProductsApi {
    suspend fun listCategories(

    ): ApiOperationResult<List<ProductCategory>>

    suspend fun `get`(
        productId: String,
    ): ApiOperationResult<Product>
}


class CatalogProductsApiService(
    private val client: RestClient,
) : CatalogProductsApi {
    override suspend fun listCategories(

    ): ApiOperationResult<List<ProductCategory>> {
        val request = ListCategoriesOperation.Request()
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<ProductCategory>>(typeName = "List<ProductCategory>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun `get`(
        productId: String,
    ): ApiOperationResult<Product> {
        val request = GetOperation.Request(productId = productId)
        return client.execute(
            request = request,
            responseType = ApiResponseType<Product>(typeName = "Product", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
