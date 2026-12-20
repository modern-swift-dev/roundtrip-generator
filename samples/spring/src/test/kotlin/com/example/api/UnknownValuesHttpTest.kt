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
import com.example.api.tenant.shared.TenantStatus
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

// A newer client may send enum values and object fields this server does not know yet.
@SpringBootTest(classes = [UnknownValuesHttpTest.App::class], webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class UnknownValuesHttpTest {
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
        fun service(): TenantProjectService = RecordingProjectService
    }

    object RecordingProjectService : TenantProjectService {
        @Volatile
        var created: TenantProjectCreateRequest? = null

        @Volatile
        var listed: TenantProjectListRequest? = null

        override suspend fun create(request: TenantProjectCreateRequest): GeneratedResponse<IdProject> {
            created = request
            return GeneratedResponse(IdProject("p1"), status = HttpStatus.CREATED)
        }

        override suspend fun list(request: TenantProjectListRequest): GeneratedResponse<List<IdentifiedProject>> {
            listed = request
            return GeneratedResponse(emptyList())
        }

        override suspend fun update(request: TenantProjectUpdateRequest): GeneratedResponse<IdProject> = notImplemented()

        override suspend fun delete(request: TenantProjectDeleteRequest): GeneratedResponse<Unit> = notImplemented()

        override suspend fun `get`(request: TenantProjectGetRequest): GeneratedResponse<IdentifiedProject> = notImplemented()

        override suspend fun archive(request: TenantProjectArchiveRequest): GeneratedResponse<IdObject> = notImplemented()

        private fun notImplemented(): Nothing = throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
    }

    private val client = HttpClient.newHttpClient()

    @Test
    fun bodyWithUnknownEnumValueAndUnknownFieldReachesTheServiceAsGarbage() {
        val body = """{"name":"Plant 1","status":"archived","owners":[],"labels":{},"archived_by":"someone"}"""
        val request =
            HttpRequest
                .newBuilder(URI("http://localhost:$port/project"))
                .header("Content-Type", "application/json")
                .header("X-Tenant-Id", "t1")
                .POST(HttpRequest.BodyPublishers.ofString(body))
                .build()

        val response = client.send(request, HttpResponse.BodyHandlers.ofString())

        assertEquals(201, response.statusCode())
        assertEquals("""{"id":"p1"}""", response.body())
        assertEquals("Plant 1", RecordingProjectService.created?.body?.name)
        assertEquals(TenantStatus.Garbage, RecordingProjectService.created?.body?.status)
    }

    @Test
    fun queryWithUnknownEnumValueReachesTheServiceAsGarbage() {
        val request =
            HttpRequest
                .newBuilder(URI("http://localhost:$port/project?status=active&status=archived"))
                .header("X-Tenant-Id", "t1")
                .build()

        val response = client.send(request, HttpResponse.BodyHandlers.ofString())

        assertEquals(200, response.statusCode())
        assertEquals(listOf(TenantStatus.Active, TenantStatus.Garbage), RecordingProjectService.listed?.status)
    }
}
