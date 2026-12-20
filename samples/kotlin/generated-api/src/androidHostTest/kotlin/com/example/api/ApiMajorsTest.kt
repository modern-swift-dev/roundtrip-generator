package com.example.api

import com.example.api.catalog.products.CatalogProductsApiService
import com.example.api.catalog.products.GetOperation
import com.example.api.meta.info.MetaInfoApiService
import io.ktor.client.HttpClient
import io.ktor.client.engine.okhttp.OkHttp
import io.ktor.http.ContentType
import io.ktor.server.cio.CIO
import io.ktor.server.engine.EmbeddedServer
import io.ktor.server.engine.embeddedServer
import io.ktor.server.response.respondText
import io.ktor.server.routing.get
import io.ktor.server.routing.routing
import kotlinx.coroutines.runBlocking
import kotlin.test.Test
import kotlin.test.assertEquals
import com.example.api.meta.info.GetOperation as MetaGetOperation
import com.example.apiv1.catalog.products.CatalogProductsApiService as CatalogProductsApiServiceV1
import com.example.apiv1.catalog.products.GetOperation as GetOperationV1

// One app carries the catalog's v1 client next to the v2 client, both on the v2 client's runtime, and uses the
// newest major the server serves. One KtorRestClient serves both majors, although their types share names.
class ApiMajorsTest {
    @Test
    fun v1AndV2ClientsReadTheirOwnProductShapeSideBySide() =
        withServer(servedMajors = listOf(1, 2)) { client ->
            val productV1 = CatalogProductsApiServiceV1(client).get(GetOperationV1.Request(productId = "p1")).value
            val productV2 = CatalogProductsApiService(client).get(GetOperation.Request(productId = "p1")).value

            assertEquals("Lamp", productV1.name)
            assertEquals(1999, productV1.priceCents)
            assertEquals("Lamp", productV2.title)
            assertEquals("19.99", productV2.price.amount)
        }

    @Test
    fun appPicksTheNewestMajorTheServerReports() {
        assertEquals("Lamp (v1)", withServer(servedMajors = listOf(1), block = ::productName))
        assertEquals("Lamp (v2)", withServer(servedMajors = listOf(1, 2), block = ::productName))
    }

    private suspend fun productName(client: RestClient): String {
        val meta = MetaInfoApiService(client).get(MetaGetOperation.Request()).value
        if (2 in meta.majors) {
            return CatalogProductsApiService(client).get(GetOperation.Request(productId = "p1")).value.title + " (v2)"
        }
        return CatalogProductsApiServiceV1(client).get(GetOperationV1.Request(productId = "p1")).value.name + " (v1)"
    }

    private fun <T> withServer(
        servedMajors: List<Int>,
        block: suspend (client: RestClient) -> T,
    ): T =
        runBlocking {
            val server: EmbeddedServer<*, *> =
                embeddedServer(CIO, port = 0) {
                    routing {
                        get("/api/meta") {
                            call.respondText("""{"majors":$servedMajors}""", ContentType.Application.Json)
                        }
                        if (1 in servedMajors) {
                            get("/api/v1/products/{product_id}") {
                                call.respondText("""{"id":"p1","name":"Lamp","price_cents":1999}""", ContentType.Application.Json)
                            }
                        }
                        if (2 in servedMajors) {
                            get("/api/v2/products/{product_id}") {
                                call.respondText(PRODUCT_V2, ContentType.Application.Json)
                            }
                        }
                    }
                }.startSuspend(wait = false)
            val httpClient = HttpClient(OkHttp)
            try {
                val baseUrl = "http://127.0.0.1:${server.engine.resolvedConnectors().first().port}"
                block(KtorRestClient(httpClient = httpClient, baseUrlProvider = { baseUrl }, apiKeyProvider = { null }))
            } finally {
                httpClient.close()
                server.stopSuspend(gracePeriodMillis = 0, timeoutMillis = 1_000)
            }
        }

    private companion object {
        const val PRODUCT_V2 = """{"id":"p1","title":"Lamp","price":{"amount":"19.99","currency":"CAD"}}"""
    }
}
