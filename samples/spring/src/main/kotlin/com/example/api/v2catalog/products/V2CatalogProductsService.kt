// Generated code. Do not edit.
package com.example.api.v2catalog.products

import com.example.api.GeneratedResponse
import com.example.api.ProductCategory
import com.example.api.v2catalog.products.models.Money
import com.example.api.v2catalog.products.models.Product
import org.springframework.boot.autoconfigure.condition.ConditionalOnMissingBean
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface V2CatalogProductsService {
    suspend fun listCategories(request: V2CatalogProductsListCategoriesRequest): GeneratedResponse<List<ProductCategory>>

    suspend fun `get`(request: V2CatalogProductsGetRequest): GeneratedResponse<Product>
}

@ConditionalOnMissingBean(V2CatalogProductsService::class)
@Service
class NotImplementedV2CatalogProductsService : V2CatalogProductsService {
    override suspend fun listCategories(request: V2CatalogProductsListCategoriesRequest): GeneratedResponse<List<ProductCategory>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun `get`(request: V2CatalogProductsGetRequest): GeneratedResponse<Product> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
