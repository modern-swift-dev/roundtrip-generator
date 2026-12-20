package com.example.api

import com.example.api.tenant.project.TenantProjectArchiveRequest
import com.example.api.tenant.project.TenantProjectController
import com.example.api.tenant.project.TenantProjectCreateRequest
import com.example.api.tenant.project.TenantProjectDeleteRequest
import com.example.api.tenant.project.TenantProjectGetRequest
import com.example.api.tenant.project.TenantProjectListRequest
import com.example.api.tenant.project.TenantProjectService
import com.example.api.tenant.project.TenantProjectUpdateRequest
import com.example.api.tenant.project.models.IdProject
import com.example.api.tenant.project.models.IdentifiedProject
import org.junit.jupiter.api.Assertions.assertEquals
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

// Archiving a project is idempotent: it requires an Idempotency-Key header.
@SpringBootTest(classes = [IdempotencyKeyHttpTest.App::class], webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class IdempotencyKeyHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(TenantProjectController::class, GeneratedSerializationConfiguration::class)
    class App {
        @Bean
        fun security(): GeneratedSecurityMiddleware =
            object : GeneratedSecurityMiddleware {
                override suspend fun requireAuthorization(request: GeneratedSecurityRequest) = Unit

                override suspend fun authorizeOptional(request: GeneratedSecurityRequest) = Unit
            }

        @Bean
        fun service(): TenantProjectService = ArchivingProjectService
    }

    object ArchivingProjectService : TenantProjectService {
        val receivedKeys = CopyOnWriteArrayList<String>()

        override suspend fun archive(request: TenantProjectArchiveRequest): GeneratedResponse<IdObject> {
            receivedKeys.add(request.idempotencyKey)
            return GeneratedResponse(IdObject(1))
        }

        override suspend fun create(request: TenantProjectCreateRequest): GeneratedResponse<IdProject> = notImplemented()

        override suspend fun update(request: TenantProjectUpdateRequest): GeneratedResponse<IdProject> = notImplemented()

        override suspend fun delete(request: TenantProjectDeleteRequest): GeneratedResponse<Unit> = notImplemented()

        override suspend fun list(request: TenantProjectListRequest): GeneratedResponse<List<IdentifiedProject>> = notImplemented()

        override suspend fun `get`(request: TenantProjectGetRequest): GeneratedResponse<IdentifiedProject> = notImplemented()

        private fun notImplemented(): Nothing = throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
    }

    private val client = HttpClient.newHttpClient()

    @BeforeEach
    fun reset() {
        ArchivingProjectService.receivedKeys.clear()
    }

    private fun archive(idempotencyKey: String?): HttpResponse<String> {
        val request =
            HttpRequest
                .newBuilder(URI("http://localhost:$port/project/p1/archive"))
                .header("X-Tenant-Id", "t1")
                .header("Authorization", "Bearer token")
                .apply { idempotencyKey?.let { header("Idempotency-Key", it) } }
                .POST(HttpRequest.BodyPublishers.noBody())
                .build()
        return client.send(request, HttpResponse.BodyHandlers.ofString())
    }

    @Test
    fun keyReachesTheServiceAsTypedInput() {
        val response = archive("intent-1")

        assertEquals(200, response.statusCode())
        assertEquals(listOf("intent-1"), ArchivingProjectService.receivedKeys)
    }

    @Test
    fun retryCarriesTheSameKey() {
        assertEquals(200, archive("intent-2").statusCode())
        assertEquals(200, archive("intent-2").statusCode())

        assertEquals(listOf("intent-2", "intent-2"), ArchivingProjectService.receivedKeys)
    }

    @Test
    fun missingRequiredKeyIsRefusedBeforeTheServiceIsCalled() {
        val response = archive(null)

        assertEquals(400, response.statusCode())
        assertEquals(emptyList<String>(), ArchivingProjectService.receivedKeys)
    }
}
