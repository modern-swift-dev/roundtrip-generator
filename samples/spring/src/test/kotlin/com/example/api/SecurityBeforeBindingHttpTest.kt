package com.example.api

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.test.context.TestConfiguration
import org.springframework.context.annotation.Bean
import org.springframework.http.HttpStatus
import org.springframework.web.server.ResponseStatusException
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse
import java.util.concurrent.CopyOnWriteArrayList

// The security middleware answers before Spring binds the request. Without implementations, accepted requests answer 501.
@SpringBootTest(
    classes = [GeneratedApiApplication::class, SecurityBeforeBindingHttpTest.HandWritten::class],
    webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
    properties = ["spring.servlet.multipart.resolve-lazily=true"],
)
class SecurityBeforeBindingHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @Autowired
    lateinit var security: TokenSecurity

    class TokenSecurity : GeneratedSecurityMiddleware {
        val operations = CopyOnWriteArrayList<String>()

        override suspend fun requireAuthorization(request: GeneratedSecurityRequest) {
            operations += request.operationId
            if (request.request.getHeader("Authorization") != "Bearer token") throw ResponseStatusException(HttpStatus.UNAUTHORIZED)
        }

        override suspend fun authorizeOptional(request: GeneratedSecurityRequest) {
            operations += "${request.operationId}?"
            if (request.request.getHeader("Authorization") == "Bearer wrong") throw ResponseStatusException(HttpStatus.UNAUTHORIZED)
        }
    }

    @TestConfiguration
    class HandWritten {
        @Bean
        fun security() = TokenSecurity()
    }

    @BeforeEach
    fun reset() = security.operations.clear()

    private fun send(
        method: String,
        path: String,
        contentType: String? = null,
        body: String = "",
        authorization: String? = null,
        vararg headers: String,
    ): Int {
        val request = HttpRequest.newBuilder(URI("http://localhost:$port$path")).method(method, HttpRequest.BodyPublishers.ofString(body))
        contentType?.let { request.header("Content-Type", it) }
        authorization?.let { request.header("Authorization", it) }
        if (headers.isNotEmpty()) request.headers(*headers)
        return HttpClient.newHttpClient().send(request.build(), HttpResponse.BodyHandlers.discarding()).statusCode()
    }

    @Test
    fun aMissingParameterIsOnlyReportedToAnAuthorizedClient() {
        assertEquals(401, send("POST", "/project/1/archive"))
        assertEquals(400, send("POST", "/project/1/archive", authorization = "Bearer token"))
    }

    @Test
    fun aMalformedBodyIsOnlyReportedToAnAuthorizedClient() {
        assertEquals(401, send("DELETE", "/showcase/uploads", "application/json", "{"))
        assertEquals(400, send("DELETE", "/showcase/uploads", "application/json", "{", "Bearer token"))
    }

    @Test
    fun theMiddlewareAnswersBeforeLazilyResolvedPartsAreParsed() {
        assertEquals(401, send("POST", "/showcase/uploads/multipart", "multipart/form-data; boundary=x", "--x\r\nbroken"))
    }

    @Test
    fun theMiddlewareRunsOncePerRequest() {
        val headers = arrayOf("X-Tenant-Id", "acme", "Idempotency-Key", "key")
        assertEquals(501, send("POST", "/project/1/archive", authorization = "Bearer token", headers = headers))
        assertEquals(listOf("Tenant.Project.Archive"), security.operations)
    }
}
