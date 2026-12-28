package com.example.wire

import com.example.api.AllowAllGeneratedSecurityMiddleware
import com.example.api.GeneratedApiApplication
import com.example.wire.wire.streams.WireStreamsChannelClientMessage
import com.example.wire.wire.streams.WireStreamsChannelRequest
import com.example.wire.wire.streams.WireStreamsChannelServerMessage
import com.example.wire.wire.streams.WireStreamsController
import com.example.wire.wire.streams.WireStreamsEventsEvent
import com.example.wire.wire.streams.WireStreamsEventsRequest
import com.example.wire.wire.streams.WireStreamsService
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.map
import kotlinx.datetime.LocalTime
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.test.context.TestConfiguration
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse
import java.net.http.WebSocket
import java.util.concurrent.CompletionStage
import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.TimeUnit

/** Compares the JSON of stream events and channel messages. */
@SpringBootTest(
    classes = [GeneratedApiApplication::class, StreamsHttpTest.Wire::class],
    webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
)
class StreamsHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @TestConfiguration
    @Import(WireStreamsController::class, GeneratedEventStreamEncoder::class, GeneratedMessageChannels::class)
    class Wire {
        @Bean
        fun security() = AllowAllGeneratedSecurityMiddleware()

        @Bean
        fun service(): WireStreamsService =
            object : WireStreamsService {
                override suspend fun events(request: WireStreamsEventsRequest): GeneratedResponse<Flow<WireStreamsEventsEvent>> =
                    GeneratedResponse(
                        flowOf(
                            WireStreamsEventsEvent.Bytes(byteArrayOf(1, 2, 3)),
                            WireStreamsEventsEvent.BytesList(listOf(byteArrayOf(1, 2, 3), byteArrayOf())),
                            WireStreamsEventsEvent.BytesMap(mapOf("a" to byteArrayOf(1, 2, 3))),
                            WireStreamsEventsEvent.Hour(LocalTime(9, 0)),
                            WireStreamsEventsEvent.Number(5_000_000_000),
                            WireStreamsEventsEvent.Companion_("a"),
                        ),
                    )

                /** Answers every message with the value it received. */
                override suspend fun channel(
                    request: WireStreamsChannelRequest,
                    messages: Flow<WireStreamsChannelClientMessage>,
                ): Flow<WireStreamsChannelServerMessage> =
                    messages.map { message ->
                        when (message) {
                            is WireStreamsChannelClientMessage.Bytes -> WireStreamsChannelServerMessage.Bytes(message.data)
                            is WireStreamsChannelClientMessage.BytesList -> WireStreamsChannelServerMessage.BytesList(message.data)
                            is WireStreamsChannelClientMessage.BytesMap -> WireStreamsChannelServerMessage.BytesMap(message.data)
                            is WireStreamsChannelClientMessage.Hour -> WireStreamsChannelServerMessage.Hour(message.data)
                            is WireStreamsChannelClientMessage.Number -> WireStreamsChannelServerMessage.Number(message.data)
                            is WireStreamsChannelClientMessage.Fields -> WireStreamsChannelServerMessage.Fields(message.data)
                            is WireStreamsChannelClientMessage.Companion_ -> WireStreamsChannelServerMessage.Companion_(message.data)
                        }
                    }
            }
    }

    private val client = HttpClient.newHttpClient()

    @Test
    fun everyEventHasTheJsonOfItsType() {
        val response =
            client.send(
                HttpRequest.newBuilder(URI("http://localhost:$port/wire/streams/events")).build(),
                HttpResponse.BodyHandlers.ofString(),
            )

        assertEquals(
            listOf(
                "bytes" to "\"AQID\"",
                "bytes_list" to """["AQID",""]""",
                "bytes_map" to """{"a":"AQID"}""",
                "hour" to "\"09:00:00\"",
                "number" to "5000000000",
                "companion" to "\"a\"",
            ),
            response.body().trim().split("\n\n").map { event ->
                val fields = event.lines().associate { it.substringBefore(":") to it.substringAfter(":").trim() }
                fields["event"] to fields["data"]
            },
        )
    }

    @Test
    fun everyMessageHasTheJsonOfItsType() {
        val messages =
            listOf(
                """{"type":"bytes","data":"AQID"}""",
                """{"type":"bytes_list","data":["AQID",""]}""",
                """{"type":"bytes_map","data":{"a":"AQID"}}""",
                """{"type":"hour","data":"09:00:00"}""",
                """{"type":"number","data":5000000000}""",
                """{"type":"companion","data":"a"}""",
            )
        val received = LinkedBlockingQueue<String>()
        val listener =
            object : WebSocket.Listener {
                override fun onText(
                    webSocket: WebSocket,
                    data: CharSequence,
                    last: Boolean,
                ): CompletionStage<*>? {
                    received.add(data.toString())
                    webSocket.request(1)
                    return null
                }
            }
        val socket =
            client
                .newWebSocketBuilder()
                .buildAsync(URI("ws://localhost:$port/wire/streams/channel"), listener)
                .get(5, TimeUnit.SECONDS)

        for (message in messages) {
            socket.sendText(message, true).get(5, TimeUnit.SECONDS)
            assertEquals(message, received.poll(5, TimeUnit.SECONDS))
        }
        socket.abort()
    }
}
