package com.example.api

import com.example.api.meta.info.MetaInfoController
import com.example.api.meta.info.MetaInfoGetRequest
import com.example.api.meta.info.MetaInfoService
import com.example.api.meta.shared.ApiMeta
import com.example.api.v1catalog.products.V1CatalogProductsController
import com.example.api.v1catalog.products.V1CatalogProductsGetRequest
import com.example.api.v1catalog.products.V1CatalogProductsListCategoriesRequest
import com.example.api.v1catalog.products.V1CatalogProductsService
import com.example.api.v2catalog.products.V2CatalogProductsController
import com.example.api.v2catalog.products.V2CatalogProductsGetRequest
import com.example.api.v2catalog.products.V2CatalogProductsListCategoriesRequest
import com.example.api.v2catalog.products.V2CatalogProductsService
import com.example.api.v2catalog.products.models.Money
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.SpringBootConfiguration
import org.springframework.boot.autoconfigure.EnableAutoConfiguration
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse
import com.example.api.v1catalog.products.models.Product as ProductV1
import com.example.api.v2catalog.products.models.Product as ProductV2

// One application serves the catalog's v1 and v2 side by side, next to the unversioned meta endpoint.
@SpringBootTest(classes = [ApiMajorsHttpTest.App::class], webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class ApiMajorsHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(
        MetaInfoController::class,
        V1CatalogProductsController::class,
        V2CatalogProductsController::class,
        GeneratedSerializationConfiguration::class,
    )
    class App {
        @Bean
        fun security(): GeneratedSecurityMiddleware =
            object : GeneratedSecurityMiddleware {
                override suspend fun requireAuthorization(request: GeneratedSecurityRequest) = Unit

                override suspend fun authorizeOptional(request: GeneratedSecurityRequest) = Unit
            }

        @Bean
        fun meta(): MetaInfoService =
            object : MetaInfoService {
                override suspend fun `get`(request: MetaInfoGetRequest) = GeneratedResponse(ApiMeta(listOf(1, 2)))
            }

        @Bean
        fun v1(): V1CatalogProductsService =
            object : V1CatalogProductsService {
                override suspend fun listCategories(request: V1CatalogProductsListCategoriesRequest) = GeneratedResponse(categories)

                override suspend fun `get`(request: V1CatalogProductsGetRequest) =
                    GeneratedResponse(ProductV1(request.productId, "Lamp", 1999))
            }

        @Bean
        fun v2(): V2CatalogProductsService =
            object : V2CatalogProductsService {
                override suspend fun listCategories(request: V2CatalogProductsListCategoriesRequest) = GeneratedResponse(categories)

                override suspend fun `get`(request: V2CatalogProductsGetRequest) =
                    GeneratedResponse(ProductV2(request.productId, "Lamp", Money("19.99", "CAD")))
            }
    }

    private val client = HttpClient.newHttpClient()

    private fun get(path: String): HttpResponse<String> =
        client.send(HttpRequest.newBuilder(URI("http://localhost:$port$path")).GET().build(), HttpResponse.BodyHandlers.ofString())

    @Test
    fun v1KeepsItsProductShape() {
        val response = get("/api/v1/products/p1")

        assertEquals(200, response.statusCode())
        assertEquals("""{"id":"p1","name":"Lamp","price_cents":1999}""", response.body())
    }

    @Test
    fun v2ServesTheChangedProductShape() {
        val response = get("/api/v2/products/p1")

        assertEquals(200, response.statusCode())
        assertEquals("""{"id":"p1","title":"Lamp","price":{"amount":"19.99","currency":"CAD"}}""", response.body())
    }

    @Test
    fun operationSharedByBothMajorsIsServedUnderEach() {
        val expected = """[{"id":"c1","name":"Lighting"}]"""

        assertEquals(expected, get("/api/v1/categories").body())
        assertEquals(expected, get("/api/v2/categories").body())
    }

    @Test
    fun unversionedMetaReportsTheServedMajors() {
        val response = get("/api/meta")

        assertEquals(200, response.statusCode())
        assertEquals("""{"majors":[1,2]}""", response.body())
    }

    @Test
    fun unversionedPathIsNotServedUnderAMajor() {
        assertEquals(404, get("/api/v1/meta").statusCode())
        assertEquals(404, get("/products/p1").statusCode())
    }

    private companion object {
        val categories = listOf(ProductCategory("c1", "Lighting"))
    }
}
