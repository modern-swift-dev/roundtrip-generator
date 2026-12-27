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
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.ValueSource
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.SpringBootConfiguration
import org.springframework.boot.autoconfigure.EnableAutoConfiguration
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import org.springframework.http.HttpHeaders
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.http.ResponseEntity
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RestController
import org.springframework.web.server.ResponseStatusException
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse
import java.util.concurrent.CopyOnWriteArrayList

// Unusual binary bodies: empty uploads, files of any type and wildcard types.
@SpringBootTest(classes = [BinaryBodyHttpTest.App::class], webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class BinaryBodyHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(ShowcaseTransportController::class, ImageController::class, GeneratedSerializationConfiguration::class)
    class App {
        @Bean
        fun security(): GeneratedSecurityMiddleware = AllowAllGeneratedSecurityMiddleware()

        @Bean
        fun service(): ShowcaseTransportService = RecordingTransportService
    }

    // The sample contract has no wildcard response type, so this route is declared as in a generated controller.
    @RestController
    class ImageController {
        @GetMapping("/image", produces = ["image/*"])
        suspend fun image(
            @RequestParam type: String?,
        ): ResponseEntity<ByteArray> {
            val headers = HttpHeaders().apply { type?.let { set("Content-Type", it) } }
            val serviceResponse = GeneratedResponse(body = byteArrayOf(1), headers = headers)
            return GeneratedResponseEntityEncoder.binary(serviceResponse, MediaType.parseMediaType("image/*"), validStatusCodes = setOf(200))
        }
    }

    object RecordingTransportService : ShowcaseTransportService {
        val received = CopyOnWriteArrayList<List<Byte>>()

        override suspend fun uploadMultipart(request: ShowcaseTransportUploadMultipartRequest): GeneratedResponse<UploadReceipt> =
            throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

        override suspend fun uploadFile(request: ShowcaseTransportUploadFileRequest): GeneratedResponse<UploadReceipt> {
            received.add(request.body.toList())
            return GeneratedResponse(UploadReceipt(uploadId = "u1", bytes = 0))
        }

        override suspend fun uploadBinary(request: ShowcaseTransportUploadBinaryRequest): GeneratedResponse<ByteArray> {
            received.add(request.body.toList())
            return GeneratedResponse(ByteArray(0))
        }

        override suspend fun uploadImage(request: ShowcaseTransportUploadImageRequest): GeneratedResponse<UploadReceipt> {
            received.add(request.body.toList())
            return GeneratedResponse(UploadReceipt(uploadId = "u1", bytes = 0))
        }

        override suspend fun deleteWithBody(request: ShowcaseTransportDeleteWithBodyRequest): GeneratedResponse<UploadReceipt> =
            throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
    }

    @BeforeEach
    fun forgetUploads() = RecordingTransportService.received.clear()

    @ParameterizedTest
    @ValueSource(strings = ["file", "binary"])
    fun `an empty file reaches the service as empty data`(route: String) {
        val request =
            HttpRequest
                .newBuilder(URI("http://localhost:$port/showcase/uploads/$route"))
                .header("Authorization", "Bearer sample")
                .header("Content-Type", "application/octet-stream")

        assertEquals(200, send(request.POST(HttpRequest.BodyPublishers.ofByteArray(ByteArray(0)))).statusCode())
        assertEquals(200, send(request.POST(HttpRequest.BodyPublishers.ofByteArray(byteArrayOf(1, 2)))).statusCode())
        assertEquals(listOf(emptyList(), listOf<Byte>(1, 2)), RecordingTransportService.received.toList())
    }

    @ParameterizedTest
    @ValueSource(strings = ["", "image/png", "application/json", "text/plain; charset=utf-16"])
    fun `a file can have any content type or none`(contentType: String) {
        assertEquals(200, uploadFile(contentType).statusCode())
        assertEquals(listOf("a=1&b= +%20"), RecordingTransportService.received.map { it.toByteArray().decodeToString() })
    }

    // Spring parses forms itself, so the service would get other bytes than the client sent.
    @ParameterizedTest
    @ValueSource(strings = ["application/x-www-form-urlencoded", "multipart/form-data; boundary=B"])
    fun `a file with the type of a form is refused`(contentType: String) {
        assertEquals(415, uploadFile(contentType).statusCode())
        assertEquals(0, RecordingTransportService.received.size)
    }

    private fun uploadFile(contentType: String): HttpResponse<ByteArray> {
        val request =
            HttpRequest
                .newBuilder(URI("http://localhost:$port/showcase/uploads/file"))
                .header("Authorization", "Bearer sample")
                .POST(HttpRequest.BodyPublishers.ofString("a=1&b= +%20"))
        if (contentType.isNotEmpty()) request.header("Content-Type", contentType)
        return send(request)
    }

    @Test
    fun `a wildcard request type accepts the types it covers`() {
        fun upload(contentType: String) =
            HttpRequest
                .newBuilder(URI("http://localhost:$port/showcase/uploads/image"))
                .header("Authorization", "Bearer sample")
                .header("Content-Type", contentType)
                .POST(HttpRequest.BodyPublishers.ofByteArray(byteArrayOf(1)))

        assertEquals(200, send(upload("image/png")).statusCode())
        assertEquals(415, send(upload("text/plain")).statusCode())
    }

    @Test
    fun `a wildcard response type sends the type the service returns`() {
        val response = image("?type=image/png")

        assertEquals(200, response.statusCode())
        assertEquals("image/png", response.headers().firstValue("Content-Type").get())
    }

    @ParameterizedTest
    @ValueSource(strings = ["", "?type=text/plain", "?type=image/*"])
    fun `a wildcard response type needs a concrete type it covers`(query: String) {
        assertEquals(500, image(query).statusCode())
    }

    private fun image(query: String) = send(HttpRequest.newBuilder(URI("http://localhost:$port/image$query")))

    private fun send(request: HttpRequest.Builder): HttpResponse<ByteArray> =
        HttpClient.newHttpClient().send(request.build(), HttpResponse.BodyHandlers.ofByteArray())
}
