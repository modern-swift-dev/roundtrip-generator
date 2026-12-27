package com.example.api

import com.example.api.showcase.transport.ShowcaseTransportApiService
import kotlinx.coroutines.runBlocking
import okhttp3.OkHttpClient
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

class MultipartUploadTest {
    private val server = MockWebServer()
    private val httpClient = OkHttpClient()

    @Before
    fun setUp() = server.start()

    @After
    fun tearDown() {
        server.shutdown()
        httpClient.dispatcher.executorService.shutdown()
        httpClient.connectionPool.evictAll()
    }

    private val service: ShowcaseTransportApiService
        get() =
            ShowcaseTransportApiService(
                createRestClient(
                    httpClient,
                    BaseUrlProvider { server.url("/").toString() },
                    ApiKeyProvider { "sample" },
                ),
            )

    @Test
    fun eachPartHasOneDispositionAndOnlyTheContentTypeItWasGiven() =
        runBlocking {
            server.enqueue(MockResponse().setBody("""{"upload_id":"u1","bytes":0}"""))
            val untyped = MultipartBody.Part.bytes("a note".toByteArray())
            val typed = MultipartBody.Part.bytes("bytes".toByteArray(), "a \"b\"\r\n é.txt", "text/csv")

            service.uploadMultipart(body = MultipartBody(mapOf("file" to typed, "metadata" to untyped)))

            val request = server.takeRequest()
            val boundary = request.getHeader("Content-Type")!!.substringAfter("boundary=")
            val expected =
                """
                --limit
                Content-Disposition: form-data; name="file"; filename="a %22b%22%0D%0A é.txt"
                Content-Type: text/csv

                bytes
                --limit
                Content-Disposition: form-data; name="metadata"

                a note
                --limit--

                """.trimIndent()
            assertEquals(
                expected,
                request.body
                    .readUtf8()
                    .replace(boundary, "limit")
                    .replace("\r\n", "\n"),
            )
        }

    @Test
    fun missingRequiredPartIsRefusedBeforeSending() =
        runBlocking {
            val body = MultipartBody(mapOf("file" to MultipartBody.Part.bytes(byteArrayOf(1), "a.txt")))

            val refusal = runCatching { service.uploadMultipart(body = body) }.exceptionOrNull()

            assertTrue("$refusal", refusal is IllegalArgumentException && refusal.message!!.contains("metadata"))
            assertEquals(0, server.requestCount)
        }
}
