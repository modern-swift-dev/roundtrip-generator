package com.example.api

import com.example.api.tenant.project.TenantProjectController
import com.example.api.tenant.project.TenantProjectService
import org.junit.jupiter.api.Assertions.assertEquals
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

// The security middleware, not Spring's parameter binding, answers a request without credentials, even in an
// application that does not register GeneratedSecurityInterceptor.
@SpringBootTest(classes = [MissingAuthorizationHttpTest.App::class], webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class MissingAuthorizationHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(TenantProjectController::class, GeneratedSerializationConfiguration::class)
    class App {
        @Bean
        fun security(): GeneratedSecurityMiddleware =
            object : GeneratedSecurityMiddleware {
                override suspend fun requireAuthorization(request: GeneratedSecurityRequest) {
                    if (request.request.getHeader("Authorization") == null && request.request.getHeader("X-Session") == null) {
                        throw ResponseStatusException(HttpStatus.UNAUTHORIZED)
                    }
                }

                override suspend fun authorizeOptional(request: GeneratedSecurityRequest) = Unit
            }

        @Bean
        fun service(): TenantProjectService = IdempotencyKeyHttpTest.ArchivingProjectService
    }

    private fun archive(vararg headers: String): Int {
        val request =
            HttpRequest
                .newBuilder(URI("http://localhost:$port/project/1/archive"))
                .headers("X-Tenant-Id", "acme", "Idempotency-Key", "key", *headers)
                .POST(HttpRequest.BodyPublishers.noBody())
                .build()
        return HttpClient.newHttpClient().send(request, HttpResponse.BodyHandlers.discarding()).statusCode()
    }

    @Test
    fun aMissingHeaderIsAnsweredByTheMiddleware() {
        assertEquals(401, archive())
        assertEquals(200, archive("Authorization", "Bearer token"))
    }

    @Test
    fun aRequestTheMiddlewareAcceptsStillNeedsTheHeader() {
        assertEquals(400, archive("X-Session", "session"))
    }
}
