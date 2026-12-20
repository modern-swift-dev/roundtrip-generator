package com.example.api

import com.example.api.showcase.samplemodels.CreateNotificationOperation
import com.example.api.showcase.samplemodels.ShowcaseSampleModelsApiService
import com.example.api.showcase.shared.EmailNotification
import com.example.api.showcase.shared.NotificationEnvelope
import com.example.api.tenant.project.ArchiveOperation
import com.example.api.tenant.project.TenantProjectApiService
import io.ktor.client.HttpClient
import io.ktor.client.engine.okhttp.OkHttp
import io.ktor.client.plugins.contentnegotiation.ContentNegotiation
import io.ktor.http.ContentType
import io.ktor.serialization.kotlinx.json.json
import io.ktor.server.cio.CIO
import io.ktor.server.engine.EmbeddedServer
import io.ktor.server.engine.embeddedServer
import io.ktor.server.response.respondText
import io.ktor.server.routing.post
import io.ktor.server.routing.routing
import kotlinx.coroutines.runBlocking
import kotlinx.serialization.KSerializer
import kotlinx.serialization.json.Json
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.test.Test
import kotlin.test.assertEquals

class IdempotencyKeyTest {
    @Test
    fun keyIsSentAndARetrySendsTheSameKey() =
        withServer { client, receivedKeys ->
            val request = ArchiveOperation.Request(tenantId = "t1", projectId = "p1", idempotencyKey = "intent-1")

            repeat(2) { TenantProjectApiService(client).archive(request) }

            assertEquals(listOf<String?>("intent-1", "intent-1"), receivedKeys)
        }

    @Test
    fun optionalKeyIsOmittedWhenNotGiven() =
        withServer { client, receivedKeys ->
            val envelope = NotificationEnvelope.Email(payload = EmailNotification("e1", "Hi", "Body", emptyList()))

            ShowcaseSampleModelsApiService(client).createNotification(CreateNotificationOperation.Request(body = envelope))

            assertEquals(listOf<String?>(null), receivedKeys)
        }

    private fun withServer(block: suspend (client: KtorRestClient, receivedKeys: List<String?>) -> Unit) =
        runBlocking {
            val receivedKeys = CopyOnWriteArrayList<String?>()
            val server: EmbeddedServer<*, *> =
                embeddedServer(CIO, port = 0) {
                    routing {
                        post("/project/{project_id}/archive") {
                            receivedKeys.add(call.request.headers["Idempotency-Key"])
                            call.respondText("""{"id":1}""", ContentType.Application.Json)
                        }
                        post("/showcase/notifications") {
                            receivedKeys.add(call.request.headers["Idempotency-Key"])
                            call.respondText(EMAIL_NOTIFICATION, ContentType.Application.Json)
                        }
                    }
                }.startSuspend(wait = false)
            val httpClient = HttpClient(OkHttp) { install(ContentNegotiation) { json() } }
            try {
                val port = server.engine.resolvedConnectors().first().port
                val client =
                    KtorRestClient(
                        httpClient = httpClient,
                        baseUrlProvider = { "http://127.0.0.1:$port" },
                        apiKeyProvider = { "Bearer test" },
                        bodyCodec = JsonBodyCodec,
                    )
                block(client, receivedKeys)
            } finally {
                httpClient.close()
                server.stopSuspend(gracePeriodMillis = 0, timeoutMillis = 1_000)
            }
        }

    private object JsonBodyCodec : BodyCodec {
        private val serializers: Map<String, KSerializer<*>> =
            mapOf(
                "IdObject" to IdObject.serializer(),
                "NotificationEnvelope" to NotificationEnvelope.serializer(),
            )

        @Suppress("UNCHECKED_CAST")
        override suspend fun <T> decode(
            response: ApiResponse,
            responseType: ApiResponseType<T>,
        ): T {
            val serializer = serializers.getValue(responseType.typeName) as KSerializer<T>
            return Json.decodeFromString(serializer, response.body?.decodeToString().orEmpty())
        }
    }

    private companion object {
        const val EMAIL_NOTIFICATION =
            """{"channel":"email","payload":{"id":"e1","subject":"Hi","body":"Body","recipients":[]}}"""
    }
}
