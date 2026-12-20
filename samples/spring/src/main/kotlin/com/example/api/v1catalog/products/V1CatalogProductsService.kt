// Generated code. Do not edit.
package com.example.api.v1catalog.products

import com.example.api.GeneratedResponse
import com.example.api.ProductCategory
import com.example.api.v1catalog.products.models.Product
import org.springframework.boot.autoconfigure.condition.ConditionalOnMissingBean
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface V1CatalogProductsService {
    suspend fun listCategories(request: V1CatalogProductsListCategoriesRequest): GeneratedResponse<List<ProductCategory>>

    suspend fun `get`(request: V1CatalogProductsGetRequest): GeneratedResponse<Product>
}

@ConditionalOnMissingBean(V1CatalogProductsService::class)
@Service
class NotImplementedV1CatalogProductsService : V1CatalogProductsService {
    override suspend fun listCategories(request: V1CatalogProductsListCategoriesRequest): GeneratedResponse<List<ProductCategory>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun `get`(request: V1CatalogProductsGetRequest): GeneratedResponse<Product> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
