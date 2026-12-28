package com.example.wire

import com.example.api.KtorRestClient
import com.example.wire.wire.streams.ChannelOperation
import com.example.wire.wire.streams.ChannelOperation.ClientMessage
import com.example.wire.wire.streams.ChannelOperation.ServerMessage
import com.example.wire.wire.streams.EventsOperation
import com.example.wire.wire.streams.EventsOperation.Event
import com.example.wire.wire.streams.WireStreamsApiService
import com.example.wire.wire.bodies.models.Presence
import io.ktor.client.HttpClient
import io.ktor.client.engine.okhttp.OkHttp
import io.ktor.http.ContentType
import io.ktor.server.application.install
import io.ktor.server.cio.CIO
import io.ktor.server.engine.embeddedServer
import io.ktor.server.response.respondText
import io.ktor.server.routing.get
import io.ktor.server.routing.routing
import io.ktor.server.websocket.WebSockets
import io.ktor.server.websocket.webSocket
import io.ktor.websocket.Frame
import io.ktor.websocket.readText
import io.ktor.websocket.send
import kotlinx.coroutines.flow.take
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlinx.datetime.LocalTime
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.time.Duration.Companion.seconds

/** Compares the JSON of stream events and channel messages. */
class StreamsTest {
    @Test
    fun everyEventIsReadFromTheJsonOfItsType() =
        withService { service, _ ->
            assertEquals(
                listOf(
                    Event.Bytes(byteArrayOf(1, 2, 3)),
                    Event.BytesList(listOf(byteArrayOf(1, 2, 3), byteArrayOf())),
                    Event.BytesMap(mapOf("a" to byteArrayOf(1, 2, 3))),
                    Event.Hour(LocalTime(9, 0)),
                    Event.Number(5_000_000_000),
                    Event.Companion_("a"),
                ),
                service.events(EventsOperation.Request()).toList(),
            )
        }

    @Test
    fun everyMessageHasTheJsonOfItsType() =
        withService { service, received ->
            val channel = service.channel(ChannelOperation.Request())
            for (message in listOf(
                ClientMessage.Bytes(byteArrayOf(1, 2, 3)),
                ClientMessage.BytesList(listOf(byteArrayOf(1, 2, 3), byteArrayOf())),
                ClientMessage.BytesMap(mapOf("a" to byteArrayOf(1, 2, 3))),
                ClientMessage.Hour(LocalTime(9, 0)),
                ClientMessage.Number(5_000_000_000),
                ClientMessage.Fields(Presence(name = "a")),
                ClientMessage.Companion_("a"),
            )) {
                channel.send(message)
            }

            assertEquals(
                listOf(
                    ServerMessage.Bytes(byteArrayOf(1, 2, 3)),
                    ServerMessage.BytesList(listOf(byteArrayOf(1, 2, 3), byteArrayOf())),
                    ServerMessage.BytesMap(mapOf("a" to byteArrayOf(1, 2, 3))),
                    ServerMessage.Hour(LocalTime(9, 0)),
                    ServerMessage.Number(5_000_000_000),
                    ServerMessage.Fields(Presence(name = "a")),
                    ServerMessage.Companion_("a"),
                ),
                channel.incoming.take(7).toList(),
            )
            assertEquals(
                listOf(
                    """{"type":"bytes","data":"AQID"}""",
                    """{"type":"bytes_list","data":["AQID",""]}""",
                    """{"type":"bytes_map","data":{"a":"AQID"}}""",
                    """{"type":"hour","data":"09:00:00"}""",
                    """{"type":"number","data":5000000000}""",
                    """{"type":"fields","data":{"name":"a","note":null}}""",
                    """{"type":"companion","data":"a"}""",
                ),
                received,
            )
            channel.close()
        }

    /** The server sends one event of each type, and sends every message back as it received it. */
    private fun withService(block: suspend (service: WireStreamsApiService, received: List<String>) -> Unit) =
        runBlocking {
            val received = CopyOnWriteArrayList<String>()
            val server =
                embeddedServer(CIO, port = 0) {
                    install(WebSockets)
                    routing {
                        get("/wire/streams/events") {
                            call.respondText(
                                """
                                event: bytes
                                data: "AQID"

                                event: bytes_list
                                data: ["AQID",""]

                                event: bytes_map
                                data: {"a":"AQID"}

                                event: hour
                                data: "09:00:00"

                                event: number
                                data: 5000000000

                                event: companion
                                data: "a"


                                """.trimIndent(),
                                ContentType.Text.EventStream,
                            )
                        }
                        webSocket("/wire/streams/channel") {
                            for (frame in incoming) {
                                if (frame is Frame.Text) {
                                    received.add(frame.readText())
                                    send(received.last())
                                }
                            }
                        }
                    }
                }.startSuspend(wait = false)
            val httpClient = HttpClient(OkHttp)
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
                withTimeout(10.seconds) { block(WireStreamsApiService(client), received) }
            } finally {
                httpClient.close()
                server.stopSuspend(gracePeriodMillis = 0, timeoutMillis = 1_000)
            }
        }
}
