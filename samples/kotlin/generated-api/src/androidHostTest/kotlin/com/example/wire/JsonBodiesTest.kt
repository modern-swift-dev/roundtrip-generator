package com.example.wire

import com.example.api.KtorRestClient
import com.example.api.PatchableValue
import com.example.wire.wire.bodies.NamedShapeOperation
import com.example.wire.wire.bodies.NamesOperation
import com.example.wire.wire.bodies.WireBodiesApiService
import com.example.wire.wire.bodies.models.CircleSize
import com.example.wire.wire.bodies.models.NamedShape
import com.example.wire.wire.bodies.models.Names
import io.ktor.client.HttpClient
import io.ktor.client.engine.okhttp.OkHttp
import io.ktor.client.plugins.contentnegotiation.ContentNegotiation
import io.ktor.http.ContentType
import io.ktor.serialization.kotlinx.json.json
import io.ktor.server.application.ApplicationCallPipeline
import io.ktor.server.application.call
import io.ktor.server.cio.CIO
import io.ktor.server.engine.embeddedServer
import io.ktor.server.request.receiveText
import io.ktor.server.response.respondText
import kotlinx.coroutines.runBlocking
import kotlin.test.Test
import kotlin.test.assertEquals

/** Compares the JSON of whole bodies. The server answers every request with the body it received. */
class JsonBodiesTest {
    @Test
    fun everyPropertyKeepsItsWireName() =
        withClient {
            val names =
                Names(
                    createdAt = "a",
                    uRL = "b",
                    `class` = "c",
                    ownedBy = Names.NameOwner(fullName = "d"),
                    phoneNumber = PatchableValue.Modified("e"),
                )
            assertEchoes(
                """{"created_at":"a","URL":"b","class":"c","owned_by":{"full_name":"d"},"phone_number":"e"}""",
                names,
            ) { names(NamesOperation.Request(it)).value }
            assertEchoes<NamedShape>(
                """{"created_at":"a","size":{"radius":1.5},"kind":"circle"}""",
                NamedShape.Circle(createdAt = "a", payload = CircleSize(1.5)),
            ) { namedShape(NamedShapeOperation.Request(it)).value }
        }

    private class Client(
        val service: WireBodiesApiService,
        val received: () -> String,
    ) {
        /** Sends the value, and checks the JSON on the wire and the value read from it. */
        suspend fun <T> assertEchoes(
            json: String,
            value: T,
            call: suspend WireBodiesApiService.(T) -> T,
        ) {
            val answer = service.call(value)
            assertEquals(json, received())
            assertEquals(value, answer)
        }
    }

    private fun withClient(block: suspend Client.() -> Unit) =
        runBlocking {
            var received = ""
            val server =
                embeddedServer(CIO, port = 0) {
                    intercept(ApplicationCallPipeline.Call) {
                        received = call.receiveText()
                        call.respondText(received, ContentType.Application.Json)
                        finish()
                    }
                }.startSuspend(wait = false)
            val httpClient = HttpClient(OkHttp) { install(ContentNegotiation) { json() } }
            try {
                val port =
                    server.engine
                        .resolvedConnectors()
                        .first()
                        .port
                val client =
                    KtorRestClient(
                        httpClient = httpClient,
                        baseUrlProvider = { "http://127.0.0.1:$port" },
                        apiKeyProvider = { null },
                    )
                Client(WireBodiesApiService(client)) { received }.block()
            } finally {
                httpClient.close()
                server.stopSuspend(gracePeriodMillis = 0, timeoutMillis = 1_000)
            }
        }
}
