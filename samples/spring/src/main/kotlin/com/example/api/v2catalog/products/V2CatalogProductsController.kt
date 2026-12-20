// Generated code. Do not edit.
package com.example.api.v2catalog.products

import com.example.api.GeneratedResponseEntityEncoder
import com.example.api.GeneratedSecurityMiddleware
import com.example.api.GeneratedSecurityRequest
import com.example.api.ProductCategory
import com.example.api.v2catalog.products.models.Money
import com.example.api.v2catalog.products.models.Product
import jakarta.servlet.http.HttpServletRequest
import org.springframework.http.MediaType
import org.springframework.http.ResponseEntity
import org.springframework.web.bind.annotation.CookieValue
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PatchMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestHeader
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RequestPart
import org.springframework.web.bind.annotation.RestController

@RestController
class V2CatalogProductsController(
    private val service: V2CatalogProductsService,
    private val security: GeneratedSecurityMiddleware,
) {
    @GetMapping("/api/v2/categories", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun listCategories(servletRequest: HttpServletRequest): ResponseEntity<List<ProductCategory>> {

        val serviceRequest = V2CatalogProductsListCategoriesRequest()
        val serviceResponse = service.listCategories(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, validStatusCodes = setOf(200))
    }

    @GetMapping("/api/v2/products/{product_id}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun `get`(
        servletRequest: HttpServletRequest,
        @PathVariable("product_id") productId: String,
    ): ResponseEntity<Product> {

        val serviceRequest =
            V2CatalogProductsGetRequest(
                productId = productId,
            )
        val serviceResponse = service.`get`(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, validStatusCodes = setOf(200))
    }
}
