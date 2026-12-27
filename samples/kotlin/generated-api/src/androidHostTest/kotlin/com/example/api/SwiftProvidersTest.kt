package com.example.api

import com.example.api.tenant.project.ArchiveOperation
import com.example.api.tenant.project.TenantProjectApiService
import com.example.wire.wire.bodies.PresenceOperation
import com.example.wire.wire.bodies.WireBodiesApiService
import com.example.wire.wire.bodies.models.Presence
import io.ktor.http.ContentType
import io.ktor.server.cio.CIO
import io.ktor.server.engine.EmbeddedServer
import io.ktor.server.engine.embeddedServer
import io.ktor.server.request.receiveText
import io.ktor.server.response.respondText
import io.ktor.server.routing.post
import io.ktor.server.routing.routing
import kotlinx.coroutines.runBlocking
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.concurrent.thread
import kotlin.test.Test
import kotlin.test.assertEquals

// The providers and client constructor an iOS app uses from Swift, which cannot implement suspend functions,
// create an HttpClient, or omit arguments that have defaults.
class SwiftProvidersTest {
    @Test
    fun blockProvidersCompleteFromAnotherThread() =
        withServer { baseUrl, received ->
            val client =
                KtorRestClient(
                    baseUrlProvider = BlockBaseUrlProvider { completion -> thread { completion.complete(baseUrl) } },
                    apiKeyProvider = BlockApiKeyProvider { completion -> thread { completion.complete("Bearer block") } },
                    defaultHttpHeaderProvider =
                        BlockDefaultHttpHeaderProvider { completion ->
                            thread { completion.complete(mapOf("X-Client" to "block")) }
                        },
                )

            TenantProjectApiService(client).archive(REQUEST)

            assertEquals(listOf("Bearer block" to "block"), received)
        }

    @Test
    fun staticProvidersSupplyTheirValues() =
        withServer { baseUrl, received ->
            val client =
                KtorRestClient(
                    baseUrlProvider = StaticBaseUrlProvider(baseUrl),
                    apiKeyProvider = StaticApiKeyProvider("Bearer static"),
                    defaultHttpHeaderProvider = StaticDefaultHttpHeaderProvider(mapOf("X-Client" to "static")),
                )

            TenantProjectApiService(client).archive(REQUEST)

            assertEquals(listOf("Bearer static" to "static"), received)
        }

    @Test
    fun aClientMadeFromSwiftSendsJsonObjects() =
        withServer { baseUrl, received ->
            val client =
                KtorRestClient(
                    baseUrlProvider = StaticBaseUrlProvider(baseUrl),
                    apiKeyProvider = StaticApiKeyProvider(null),
                    defaultHttpHeaderProvider = StaticDefaultHttpHeaderProvider(emptyMap()),
                )

            WireBodiesApiService(client).presence(PresenceOperation.Request(Presence(name = "a", nick = "b")))

            assertEquals(listOf<Pair<String?, String?>>("application/json" to """{"name":"a","nick":"b","note":null}"""), received)
        }

    private fun withServer(block: suspend (baseUrl: String, received: List<Pair<String?, String?>>) -> Unit) =
        runBlocking {
            val received = CopyOnWriteArrayList<Pair<String?, String?>>()
            val server: EmbeddedServer<*, *> =
                embeddedServer(CIO, port = 0) {
                    routing {
                        post("/project/{project_id}/archive") {
                            received.add(call.request.headers["Authorization"] to call.request.headers["X-Client"])
                            call.respondText("""{"id":1}""", ContentType.Application.Json)
                        }
                        post("/wire/bodies/presence") {
                            val body = call.receiveText()
                            received.add(call.request.headers["Content-Type"] to body)
                            call.respondText(body, ContentType.Application.Json)
                        }
                    }
                }.startSuspend(wait = false)
            try {
                block("http://127.0.0.1:${server.engine.resolvedConnectors().first().port}", received)
            } finally {
                server.stopSuspend(gracePeriodMillis = 0, timeoutMillis = 1_000)
            }
        }

    private companion object {
        val REQUEST = ArchiveOperation.Request(tenantId = "t1", projectId = "p1", idempotencyKey = "intent-1")
    }
}
