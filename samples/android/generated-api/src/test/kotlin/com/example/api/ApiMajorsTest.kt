package com.example.api

import com.example.api.catalog.products.CatalogProductsApiService
import com.example.api.meta.info.MetaInfoApiService
import kotlinx.coroutines.runBlocking
import okhttp3.OkHttpClient
import okhttp3.mockwebserver.Dispatcher
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import okhttp3.mockwebserver.RecordedRequest
import org.junit.Assert.assertEquals
import org.junit.Test
import com.example.apiv1.BaseUrlProvider as BaseUrlProviderV1
import com.example.apiv1.RestClient as RestClientV1
import com.example.apiv1.catalog.products.CatalogProductsApiService as CatalogProductsApiServiceV1
import com.example.apiv1.createRestClient as createRestClientV1

// One app carries the catalog's v1 client next to the v2 client and uses the newest major the server serves.
class ApiMajorsTest {
    @Test
    fun v1AndV2ClientsReadTheirOwnProductShapeSideBySide() =
        withServer(servedMajors = listOf(1, 2)) { v1, v2 ->
            val productV1 = CatalogProductsApiServiceV1(v1).get(productId = "p1").value
            val productV2 = CatalogProductsApiService(v2).get(productId = "p1").value

            assertEquals("Lamp", productV1.name)
            assertEquals(1999, productV1.priceCents)
            assertEquals("Lamp", productV2.title)
            assertEquals("19.99", productV2.price.amount)
        }

    @Test
    fun appPicksTheNewestMajorTheServerReports() {
        assertEquals("Lamp (v1)", withServer(servedMajors = listOf(1)) { v1, v2 -> productName(v1, v2) })
        assertEquals("Lamp (v2)", withServer(servedMajors = listOf(1, 2)) { v1, v2 -> productName(v1, v2) })
    }

    private suspend fun productName(
        v1: RestClientV1,
        v2: RestClient,
    ): String {
        val meta = MetaInfoApiService(v2).get().value
        if (2 in meta.majors) {
            return CatalogProductsApiService(v2).get(productId = "p1").value.title + " (v2)"
        }
        return CatalogProductsApiServiceV1(v1).get(productId = "p1").value.name + " (v1)"
    }

    private fun <T> withServer(
        servedMajors: List<Int>,
        block: suspend (v1: RestClientV1, v2: RestClient) -> T,
    ): T {
        val server = MockWebServer()
        server.dispatcher =
            object : Dispatcher() {
                override fun dispatch(request: RecordedRequest): MockResponse {
                    val body =
                        when {
                            request.path == "/api/meta" -> """{"majors":$servedMajors}"""
                            request.path == "/api/v1/products/p1" && 1 in servedMajors -> PRODUCT_V1
                            request.path == "/api/v2/products/p1" && 2 in servedMajors -> PRODUCT_V2
                            else -> return MockResponse().setResponseCode(404)
                        }
                    return MockResponse().setHeader("Content-Type", "application/json").setBody(body)
                }
            }
        server.start()
        try {
            val baseUrl = server.url("/").toString()
            return runBlocking {
                block(
                    createRestClientV1(OkHttpClient(), BaseUrlProviderV1 { baseUrl }),
                    createRestClient(OkHttpClient(), BaseUrlProvider { baseUrl }),
                )
            }
        } finally {
            server.shutdown()
        }
    }

    private companion object {
        const val PRODUCT_V1 = """{"id":"p1","name":"Lamp","price_cents":1999}"""
        const val PRODUCT_V2 = """{"id":"p1","title":"Lamp","price":{"amount":"19.99","currency":"CAD"}}"""
    }
}
