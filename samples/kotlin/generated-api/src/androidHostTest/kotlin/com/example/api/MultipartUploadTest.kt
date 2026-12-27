package com.example.api

import com.example.api.showcase.transport.ShowcaseTransportApiService
import com.example.api.showcase.transport.UploadMultipartOperation
import io.ktor.client.HttpClient
import io.ktor.client.engine.okhttp.OkHttp
import io.ktor.client.plugins.contentnegotiation.ContentNegotiation
import io.ktor.http.ContentType
import io.ktor.serialization.kotlinx.json.json
import io.ktor.server.cio.CIO
import io.ktor.server.engine.embeddedServer
import io.ktor.server.request.contentType
import io.ktor.server.request.receive
import io.ktor.server.response.respondText
import io.ktor.server.routing.post
import io.ktor.server.routing.routing
import kotlinx.coroutines.runBlocking
import java.io.File
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.test.Test
import kotlin.test.assertContains
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

/** The bytes of a multipart upload, with `limit` as its boundary and `\n` as its line break. */
class MultipartUploadTest {
    /** The Spring sample's MultipartUploadHttpTest sends the same file to the generated server. */
    @Test
    fun eachPartHasOneDispositionWithItsNameAndFileName() =
        withServer { client, bodies ->
            val request =
                UploadMultipartOperation
                    .Request(apiKey = "sample")
                    .withFile(MultipartBody.Part.bytes("bytes".encodeToByteArray(), "a \"b\"\r\n é.txt", "text/csv"))
                    .withMetadata(MultipartBody.Part.text("a noté"))
                    .appendAttachments(MultipartBody.Part.bytes("one".encodeToByteArray(), "b.txt"))
                    .appendAttachments(MultipartBody.Part.bytes("two".encodeToByteArray(), "c.txt"))

            ShowcaseTransportApiService(client).uploadMultipart(request)

            assertEquals(File("../../spring/src/test/resources/kotlin-multiplatform-upload.txt").readText(), bodies.single())
        }

    @Test
    fun namesAreEscaped() =
        withServer { client, bodies ->
            val part = MultipartBody.Part.bytes("x".encodeToByteArray())

            client.postMultipart(
                object : ApiRequestConvertible {
                    override fun toApiRequest() =
                        ApiRequest(
                            method = "POST",
                            path = ApiRequestPath.Relative("/showcase/uploads/multipart"),
                            body = MultipartBody(mapOf("a \"b\"\r\n é" to part)),
                        )
                },
                null,
                setOf(200),
            )

            val disposition = bodies.single().lines()[1]
            assertEquals("Content-Disposition: form-data; name=\"a \\\"b\\\"\\r\\n é\"", disposition)
        }

    @Test
    fun missingRequiredPartIsRefusedBeforeSending() =
        withServer { client, bodies ->
            val request = UploadMultipartOperation.Request().withFile(MultipartBody.Part.bytes(byteArrayOf(1), "a.txt"))

            val refusal = assertFailsWith<IllegalArgumentException> { ShowcaseTransportApiService(client).uploadMultipart(request) }

            assertContains(refusal.message.orEmpty(), "metadata")
            assertEquals(0, bodies.size)
        }

    private fun withServer(block: suspend (client: KtorRestClient, bodies: List<String>) -> Unit) =
        runBlocking {
            val bodies = CopyOnWriteArrayList<String>()
            val server =
                embeddedServer(CIO, port = 0) {
                    routing {
                        post("/showcase/uploads/multipart") {
                            val boundary = call.request.contentType().parameter("boundary")!!
                            val body = call.receive<ByteArray>().decodeToString()
                            bodies.add(body.replace(boundary, "limit").replace("\r\n", "\n"))
                            call.respondText("""{"upload_id":"u1","bytes":0}""", ContentType.Application.Json)
                        }
                    }
                }.startSuspend(wait = false)
            val httpClient = HttpClient(OkHttp) { install(ContentNegotiation) { json() } }
            try {
                val port =
                    server.engine
                        .resolvedConnectors()
                        .first()
                        .port
                block(
                    KtorRestClient(httpClient, baseUrlProvider = { "http://127.0.0.1:$port" }, apiKeyProvider = { "sample" }),
                    bodies,
                )
            } finally {
                httpClient.close()
                server.stopSuspend(gracePeriodMillis = 0, timeoutMillis = 1_000)
            }
        }
}
