package com.example.wire

import com.example.api.ApiKeyProvider
import com.example.api.BaseUrlProvider
import com.example.api.PatchableValue
import com.example.api.createRestClient
import com.example.wire.wire.bodies.WireBodiesApiService
import com.example.wire.wire.bodies.models.CircleSize
import com.example.wire.wire.bodies.models.NamedShape
import com.example.wire.wire.bodies.models.Names
import kotlinx.coroutines.runBlocking
import okhttp3.OkHttpClient
import okhttp3.mockwebserver.Dispatcher
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import okhttp3.mockwebserver.RecordedRequest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Before
import org.junit.Test

/** Compares the JSON of whole bodies. The server answers every request with the body it received. */
class JsonBodiesTest {
    private val server = MockWebServer()
    private val httpClient = OkHttpClient()
    private lateinit var service: WireBodiesApiService

    @Volatile
    private var received = ""

    @Before
    fun setUp() {
        server.dispatcher =
            object : Dispatcher() {
                override fun dispatch(request: RecordedRequest): MockResponse {
                    received = request.body.readUtf8()
                    return MockResponse().setBody(received)
                }
            }
        server.start()
        service =
            WireBodiesApiService(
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
    fun everyPropertyKeepsItsWireName() {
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
        ) { names(it).value }
        assertEchoes<NamedShape>(
            """{"created_at":"a","size":{"radius":1.5},"kind":"circle"}""",
            NamedShape.Circle(createdAt = "a", payload = CircleSize(1.5)),
        ) { namedShape(it).value }
    }

    /** Sends the value, and checks the JSON on the wire and the value read from it. */
    private fun <T> assertEchoes(
        json: String,
        value: T,
        call: suspend WireBodiesApiService.(T) -> T,
    ) = runBlocking {
        val answer = service.call(value)
        assertEquals(json, received)
        assertEquals(value, answer)
    }
}
