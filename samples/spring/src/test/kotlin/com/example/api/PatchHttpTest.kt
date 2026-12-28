package com.example.api

import com.example.api.admin.consent.AdminConsentController
import com.example.api.admin.consent.AdminConsentPatchRequest
import com.example.api.admin.consent.AdminConsentService
import com.example.api.admin.consent.NotImplementedAdminConsentService
import com.example.api.admin.consent.models.IdConsent
import com.example.api.admin.consent.models.PatchedConsent
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.SpringBootConfiguration
import org.springframework.boot.autoconfigure.EnableAutoConfiguration
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse

/** The patches that a generated server refuses, and the values that its service receives from the others. */
@SpringBootTest(classes = [PatchHttpTest.App::class], webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class PatchHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(AdminConsentController::class, GeneratedSerializationConfiguration::class)
    class App {
        @Bean
        fun security() = AllowAllGeneratedSecurityMiddleware()

        @Bean
        fun service(): AdminConsentService =
            object : AdminConsentService by NotImplementedAdminConsentService() {
                override suspend fun patch(request: AdminConsentPatchRequest): GeneratedResponse<IdConsent> {
                    patches += request.body
                    return GeneratedResponse(IdConsent(request.consentId))
                }
            }
    }

    private val client = HttpClient.newHttpClient()

    @Test
    fun aPatchOnlyTakesTheValuesThatTheContractAllows() {
        patches.clear()
        assertEquals(200, patch("""{"accepted":true,"nickname":"Ada","comment":null}"""))
        assertEquals(200, patch("""{"email":null}"""))
        assertEquals(200, patch("{}"))
        assertEquals(400, patch("""{"accepted":false}"""))
        assertEquals(400, patch("""{"accepted":null}"""))
        assertEquals(400, patch("""{"nickname":null}"""))

        val expected =
            listOf(
                PatchedConsent(
                    accepted = PatchableValue.Modified(true),
                    nickname = PatchableValue.Modified("Ada"),
                    comment = PatchableValue.Modified(null),
                ),
                PatchedConsent(email = PatchableValue.Modified(null)),
                PatchedConsent(),
            )
        assertEquals(expected, patches)
    }

    private fun patch(body: String): Int {
        val request =
            HttpRequest
                .newBuilder(URI("http://localhost:$port/consent/key"))
                .header("Content-Type", "application/json")
                .method("PATCH", HttpRequest.BodyPublishers.ofString(body))
        return client.send(request.build(), HttpResponse.BodyHandlers.ofString()).statusCode()
    }

    private companion object {
        val patches = mutableListOf<PatchedConsent>()
    }
}
