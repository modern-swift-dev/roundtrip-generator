package com.example.api

import com.example.api.catalog.products.GetOperation
import com.example.api.showcase.eventstreams.WatchNotificationsOperation
import com.example.api.showcase.websockets.ChatOperation
import com.example.api.showcase.websockets.ChatOperation.ClientMessage
import com.example.api.showcase.websockets.ChatOperation.ServerMessage
import com.example.api.testing.ApiModulesMocks
import com.example.api.testing.TestMessageChannel
import kotlinx.coroutines.flow.emptyFlow
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.runBlocking
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

class MocksTest {
    private val mocks = ApiModulesMocks().apply { setUp() }
    private val modules = mocks.apiModules

    @Test
    fun aMockRecordsCallsAndAnswersThroughItsHandler() {
        runBlocking {
            val request = GetOperation.Request(productId = "a")
            assertFailsWith<IllegalStateException> { modules.catalogModule.productsApi.get(request) }

            mocks.catalogProductsApi.getHandler = { throw ApiError.InvalidUrl }
            assertFailsWith<ApiError.InvalidUrl> { modules.catalogModule.productsApi.get(request) }
            assertEquals(listOf(request, request), mocks.catalogProductsApi.getCalls)

            mocks.tearDown()
            assertEquals(emptyList(), mocks.catalogProductsApi.getCalls)
            assertFailsWith<IllegalStateException> { modules.catalogModule.productsApi.get(request) }
        }
    }

    @Test
    fun aStreamMockReturnsAFlow() =
        runBlocking {
            mocks.showcaseEventStreamsApi.watchNotificationsHandler = { emptyFlow() }
            assertEquals(emptyList(), modules.showcaseModule.eventStreamsApi.watchNotifications(WatchNotificationsOperation.Request()).toList())
            assertEquals(1, mocks.showcaseEventStreamsApi.watchNotificationsCalls.size)
        }

    @Test
    fun aChannelMockHandsOutATestChannel() {
        runBlocking {
            val channel = TestMessageChannel<ClientMessage, ServerMessage>()
            mocks.showcaseWebSocketsApi.chatHandler = { channel }
            val opened = modules.showcaseModule.webSocketsApi.chat(ChatOperation.Request(roomId = "a"))

            opened.send(ClientMessage.Typing)
            channel.emit(ServerMessage.RoomClosing)
            channel.close(1001, "restarting")

            assertEquals(listOf<ClientMessage>(ClientMessage.Typing), channel.sent)
            val received = mutableListOf<ServerMessage>()
            val closed = assertFailsWith<MessageChannelClosedException> { opened.incoming.collect { received += it } }
            assertEquals(listOf<ServerMessage>(ServerMessage.RoomClosing), received)
            assertEquals(1001, closed.code)
            assertEquals("restarting", closed.reason)
            assertFailsWith<MessageChannelClosedException> { opened.send(ClientMessage.Typing) }
        }
    }
}
