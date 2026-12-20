package com.example.api

import com.example.api.catalog.products.CatalogProductsApiService
import com.example.api.catalog.products.GetOperation
import com.example.api.meta.info.MetaInfoApiService
import com.example.api.meta.shared.ApiMeta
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
import kotlinx.serialization.KSerializer
import kotlinx.serialization.json.Json
import kotlin.test.Test
import kotlin.test.assertEquals
import com.example.api.catalog.products.models.Product as ProductV2
import com.example.api.meta.info.GetOperation as MetaGetOperation
import com.example.apiv1.ApiResponse as ApiResponseV1
import com.example.apiv1.ApiResponseType as ApiResponseTypeV1
import com.example.apiv1.BodyCodec as BodyCodecV1
import com.example.apiv1.KtorRestClient as KtorRestClientV1
import com.example.apiv1.catalog.products.CatalogProductsApiService as CatalogProductsApiServiceV1
import com.example.apiv1.catalog.products.GetOperation as GetOperationV1
import com.example.apiv1.catalog.products.models.Product as ProductV1

// One app carries the catalog's v1 client next to the v2 client and uses the newest major the server serves.
class ApiMajorsTest {
    @Test
    fun v1AndV2ClientsReadTheirOwnProductShapeSideBySide() =
        withServer(servedMajors = listOf(1, 2)) { v1, v2 ->
            val productV1 = CatalogProductsApiServiceV1(v1).get(GetOperationV1.Request(productId = "p1")).value
            val productV2 = CatalogProductsApiService(v2).get(GetOperation.Request(productId = "p1")).value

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
        v1: KtorRestClientV1,
        v2: KtorRestClient,
    ): String {
        val meta = MetaInfoApiService(v2).get(MetaGetOperation.Request()).value
        if (2 in meta.majors) {
            return CatalogProductsApiService(v2).get(GetOperation.Request(productId = "p1")).value.title + " (v2)"
        }
        return CatalogProductsApiServiceV1(v1).get(GetOperationV1.Request(productId = "p1")).value.name + " (v1)"
    }

    private fun <T> withServer(
        servedMajors: List<Int>,
        block: suspend (v1: KtorRestClientV1, v2: KtorRestClient) -> T,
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
                block(
                    KtorRestClientV1(httpClient = httpClient, baseUrlProvider = { baseUrl }, apiKeyProvider = { null }, bodyCodec = V1Codec),
                    KtorRestClient(httpClient = httpClient, baseUrlProvider = { baseUrl }, apiKeyProvider = { null }, bodyCodec = V2Codec),
                )
            } finally {
                httpClient.close()
                server.stopSuspend(gracePeriodMillis = 0, timeoutMillis = 1_000)
            }
        }

    private object V1Codec : BodyCodecV1 {
        @Suppress("UNCHECKED_CAST")
        override suspend fun <T> decode(
            response: ApiResponseV1,
            responseType: ApiResponseTypeV1<T>,
        ): T = json.decodeFromString(ProductV1.serializer(), response.body?.decodeToString().orEmpty()) as T
    }

    private object V2Codec : BodyCodec {
        private val serializers: Map<String, KSerializer<*>> =
            mapOf(
                "ApiMeta" to ApiMeta.serializer(),
                "Product" to ProductV2.serializer(),
            )

        @Suppress("UNCHECKED_CAST")
        override suspend fun <T> decode(
            response: ApiResponse,
            responseType: ApiResponseType<T>,
        ): T {
            val serializer = serializers.getValue(responseType.typeName) as KSerializer<T>
            return json.decodeFromString(serializer, response.body?.decodeToString().orEmpty())
        }
    }

    private companion object {
        val json = Json { ignoreUnknownKeys = true }

        const val PRODUCT_V2 = """{"id":"p1","title":"Lamp","price":{"amount":"19.99","currency":"CAD"}}"""
    }
}
