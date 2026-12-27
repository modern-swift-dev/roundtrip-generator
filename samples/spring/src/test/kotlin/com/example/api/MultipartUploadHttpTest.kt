package com.example.api

import com.example.api.showcase.transport.ShowcaseTransportController
import com.example.api.showcase.transport.ShowcaseTransportDeleteWithBodyRequest
import com.example.api.showcase.transport.ShowcaseTransportService
import com.example.api.showcase.transport.ShowcaseTransportUploadBinaryRequest
import com.example.api.showcase.transport.ShowcaseTransportUploadFileRequest
import com.example.api.showcase.transport.ShowcaseTransportUploadImageRequest
import com.example.api.showcase.transport.ShowcaseTransportUploadMultipartRequest
import com.example.api.showcase.transport.models.UploadReceipt
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.SpringBootConfiguration
import org.springframework.boot.autoconfigure.EnableAutoConfiguration
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import org.springframework.http.HttpStatus
import org.springframework.web.server.ResponseStatusException
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse
import java.util.concurrent.CopyOnWriteArrayList

// The multipart upload: `file` and `metadata` are single parts, `attachments` is repeated, twice at most.
@SpringBootTest(classes = [MultipartUploadHttpTest.App::class], webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class MultipartUploadHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(ShowcaseTransportController::class, GeneratedSerializationConfiguration::class)
    class App {
        @Bean
        fun security(): GeneratedSecurityMiddleware = AllowAllGeneratedSecurityMiddleware()

        @Bean
        fun service(): ShowcaseTransportService = RecordingTransportService
    }

    object RecordingTransportService : ShowcaseTransportService {
        val received = CopyOnWriteArrayList<Map<String, List<GeneratedMultipartPart>>>()

        override suspend fun uploadMultipart(request: ShowcaseTransportUploadMultipartRequest): GeneratedResponse<UploadReceipt> {
            received.add(request.body)
            return GeneratedResponse(UploadReceipt(uploadId = "u1", bytes = 0))
        }

        override suspend fun uploadFile(request: ShowcaseTransportUploadFileRequest): GeneratedResponse<UploadReceipt> = notImplemented()

        override suspend fun uploadBinary(request: ShowcaseTransportUploadBinaryRequest): GeneratedResponse<ByteArray> = notImplemented()

        override suspend fun uploadImage(request: ShowcaseTransportUploadImageRequest): GeneratedResponse<UploadReceipt> = notImplemented()

        override suspend fun deleteWithBody(request: ShowcaseTransportDeleteWithBodyRequest): GeneratedResponse<UploadReceipt> =
            notImplemented()

        private fun notImplemented(): Nothing = throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
    }

    @BeforeEach
    fun forgetUploads() = RecordingTransportService.received.clear()

    @Test
    fun `text parts, files and repeated parts reach the service`() {
        val response =
            upload(
                "name=\"metadata\"" to "a note",
                "name=\"file\"; filename=\"a.bin\"" to "bytes",
                "name=\"attachments\"; filename=\"b.txt\"" to "one",
                "name=\"attachments\"; filename=\"c.txt\"" to "two",
            )

        assertEquals(200, response.statusCode(), response.body())
        val body = RecordingTransportService.received.single()
        assertEquals(listOf("a note"), body["metadata"]?.map { it.bytes.decodeToString() })
        assertEquals(listOf("a.bin"), body["file"]?.map { it.fileName })
        assertEquals(listOf("b.txt" to "one", "c.txt" to "two"), body["attachments"]?.map { it.fileName to it.bytes.decodeToString() })
    }

    // The body the generated Kotlin Multiplatform client sends, as its own MultipartUploadTest checks.
    @Test
    fun `an upload of the Kotlin Multiplatform client reaches the service`() {
        val body = javaClass.getResource("/kotlin-multiplatform-upload.txt")!!.readText().replace("\n", "\r\n")

        val response = post(body)

        assertEquals(200, response.statusCode(), response.body())
        val parts = RecordingTransportService.received.single()
        assertEquals(listOf("a \"b\"%0D%0A é.txt" to "bytes"), parts["file"]?.map { it.fileName to it.bytes.decodeToString() })
        assertEquals(listOf("text/csv"), parts["file"]?.map { it.contentType })
        assertEquals(listOf("a noté"), parts["metadata"]?.map { it.bytes.decodeToString() })
        assertEquals(listOf("b.txt" to "one", "c.txt" to "two"), parts["attachments"]?.map { it.fileName to it.bytes.decodeToString() })
    }

    @Test
    fun `absent parts are empty`() {
        assertEquals(200, upload("name=\"other\"" to "ignored").statusCode())

        assertTrue(
            RecordingTransportService.received
                .single()
                .values
                .all { it.isEmpty() },
        )
    }

    @Test
    fun `more repeated parts than the limit are refused`() {
        val attachment = "name=\"attachments\"; filename=\"b.txt\"" to "x"

        assertEquals(400, upload(attachment, attachment, attachment).statusCode())
        assertTrue(RecordingTransportService.received.isEmpty())
    }

    private fun upload(vararg parts: Pair<String, String>): HttpResponse<String> {
        val body =
            parts.joinToString("") { (disposition, value) ->
                "--limit\r\nContent-Disposition: form-data; $disposition\r\n\r\n$value\r\n"
            } + "--limit--\r\n"
        return post(body)
    }

    private fun post(body: String): HttpResponse<String> {
        val request =
            HttpRequest
                .newBuilder(URI("http://localhost:$port/showcase/uploads/multipart"))
                .header("Authorization", "Bearer sample")
                .header("Content-Type", "multipart/form-data; boundary=limit")
                .POST(HttpRequest.BodyPublishers.ofString(body))
                .build()
        return HttpClient.newHttpClient().send(request, HttpResponse.BodyHandlers.ofString())
    }
}
