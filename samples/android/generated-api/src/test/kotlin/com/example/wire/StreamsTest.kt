package com.example.wire

import com.example.api.ApiKeyProvider
import com.example.api.BaseUrlProvider
import com.example.api.createRestClient
import com.example.wire.wire.bodies.models.Presence
import com.example.wire.wire.streams.ChannelOperation.ClientMessage
import com.example.wire.wire.streams.ChannelOperation.ServerMessage
import com.example.wire.wire.streams.EventsOperation.Event
import com.example.wire.wire.streams.WireStreamsApiService
import kotlinx.coroutines.flow.take
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlinx.datetime.LocalTime
import okhttp3.OkHttpClient
import okhttp3.WebSocket
import okhttp3.WebSocketListener
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Before
import org.junit.Test
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.time.Duration.Companion.seconds

/** Compares the JSON of stream events and channel messages. */
class StreamsTest {
    private val server = MockWebServer()
    private val httpClient = OkHttpClient()
    private lateinit var service: WireStreamsApiService

    @Before
    fun setUp() {
        server.start()
        service =
            WireStreamsApiService(
                createRestClient(
                    httpClient = httpClient,
                    baseUrlProvider = BaseUrlProvider { server.url("/").toString() },
                    apiKeyProvider = ApiKeyProvider { null },
                ),
            )
    }

    @After
    fun tearDown() {
        server.shutdown()
        httpClient.dispatcher.executorService.shutdown()
        httpClient.connectionPool.evictAll()
    }

    @Test
    fun everyEventIsReadFromTheJsonOfItsType() =
        runBlocking {
            server.enqueue(
                MockResponse()
                    .setHeader("Content-Type", "text/event-stream")
                    .setBody(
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
                    ),
            )

            assertEquals(
                listOf(
                    Event.Bytes(byteArrayOf(1, 2, 3)),
                    Event.BytesList(listOf(byteArrayOf(1, 2, 3), byteArrayOf())),
                    Event.BytesMap(mapOf("a" to byteArrayOf(1, 2, 3))),
                    Event.Hour(LocalTime(9, 0)),
                    Event.Number(5_000_000_000),
                    Event.Companion_("a"),
                ),
                service.events().toList(),
            )
        }

    @Test
    fun everyMessageHasTheJsonOfItsType() =
        runBlocking {
            val received = CopyOnWriteArrayList<String>()
            server.enqueue(
                MockResponse().withWebSocketUpgrade(
                    object : WebSocketListener() {
                        override fun onMessage(
                            webSocket: WebSocket,
                            text: String,
                        ) {
                            received.add(text)
                            webSocket.send(text)
                        }

                        override fun onClosing(
                            webSocket: WebSocket,
                            code: Int,
                            reason: String,
                        ) {
                            webSocket.close(code, reason)
                        }
                    },
                ),
            )
            val channel = service.channel()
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
                withTimeout(10.seconds) { channel.incoming.take(7).toList() },
            )
            assertEquals(
                listOf(
                    """{"type":"bytes","data":"AQID"}""",
                    """{"type":"bytes_list","data":["AQID",""]}""",
                    """{"type":"bytes_map","data":{"a":"AQID"}}""",
                    """{"type":"hour","data":"09:00:00"}""",
                    """{"type":"number","data":5000000000}""",
                    """{"type":"fields","data":{"name":"a"}}""",
                    """{"type":"companion","data":"a"}""",
                ),
                received,
            )
            channel.close()
        }
}
