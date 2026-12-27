package com.example.api

import com.example.api.showcase.transport.ShowcaseTransportService
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.test.context.SpringBootTest.UseMainMethod
import org.springframework.boot.test.context.TestConfiguration
import org.springframework.context.annotation.Bean
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse

/** Runs the generated `main`, which sets the default limits of multipart uploads. */
@SpringBootTest(
    classes = [GeneratedApiApplication::class, UploadLimitHttpTest.HandWritten::class],
    useMainMethod = UseMainMethod.ALWAYS,
    webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
)
class UploadLimitHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @TestConfiguration
    class HandWritten {
        @Bean
        fun security(): GeneratedSecurityMiddleware = AllowAllGeneratedSecurityMiddleware()

        @Bean
        fun service(): ShowcaseTransportService = MultipartUploadHttpTest.RecordingTransportService
    }

    @Test
    fun `a photo is accepted and a larger file refused`() {
        assertEquals(200, uploadStatus(megabytes = 15))
        assertEquals(413, uploadStatus(megabytes = 21))
    }

    private fun uploadStatus(megabytes: Int): Int {
        val head = "--limit\r\nContent-Disposition: form-data; name=\"file\"; filename=\"a.jpg\"\r\n\r\n".toByteArray()
        val body = head + ByteArray(megabytes * 1024 * 1024) + "\r\n--limit--\r\n".toByteArray()
        val request =
            HttpRequest
                .newBuilder(URI("http://localhost:$port/showcase/uploads/multipart"))
                .header("Authorization", "Bearer sample")
                .header("Content-Type", "multipart/form-data; boundary=limit")
                .POST(HttpRequest.BodyPublishers.ofByteArray(body))
        return HttpClient.newHttpClient().send(request.build(), HttpResponse.BodyHandlers.discarding()).statusCode()
    }
}
