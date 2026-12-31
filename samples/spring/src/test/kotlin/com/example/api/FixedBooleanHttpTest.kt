package com.example.api

import com.example.api.showcase.agreements.ShowcaseAgreementsController
import com.example.api.showcase.agreements.ShowcaseAgreementsCreateAgreementRequest
import com.example.api.showcase.agreements.ShowcaseAgreementsReplaceAgreementsRequest
import com.example.api.showcase.agreements.ShowcaseAgreementsService
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonElement
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.MethodSource
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.SpringBootConfiguration
import org.springframework.boot.autoconfigure.EnableAutoConfiguration
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import java.io.File
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse

/** A property with a fixed boolean value takes only that value, wherever its model is in the body. */
@SpringBootTest(classes = [FixedBooleanHttpTest.App::class], webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class FixedBooleanHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(ShowcaseAgreementsController::class, GeneratedSerializationConfiguration::class)
    class App {
        @Bean
        fun security() = AllowAllGeneratedSecurityMiddleware()

        @Bean
        fun service(): ShowcaseAgreementsService =
            object : ShowcaseAgreementsService {
                override suspend fun createAgreement(request: ShowcaseAgreementsCreateAgreementRequest) = GeneratedResponse(request.body)

                override suspend fun replaceAgreements(request: ShowcaseAgreementsReplaceAgreementsRequest) = GeneratedResponse(request.body)
            }
    }

    /** A row of `samples/agreement-cases.json`, which the tests of every generated server read. */
    @Serializable
    data class AgreementCase(
        val body: JsonElement,
        val status: Int,
    )

    companion object {
        @JvmStatic
        fun cases(): List<AgreementCase> = Json.decodeFromString(File("../agreement-cases.json").readText())
    }

    private val client = HttpClient.newHttpClient()

    private fun status(
        method: String,
        body: String,
    ): Int {
        val request =
            HttpRequest
                .newBuilder(URI("http://localhost:$port/showcase/agreements"))
                .header("Content-Type", "application/json")
                .method(method, HttpRequest.BodyPublishers.ofString(body))
        return client.send(request.build(), HttpResponse.BodyHandlers.ofString()).statusCode()
    }

    @ParameterizedTest
    @MethodSource("cases")
    fun everyServerAcceptsTheSameFixedValues(case: AgreementCase) {
        assertEquals(case.status, status("POST", "${case.body}"))
        assertEquals(case.status, status("PUT", "[${case.body}]"))
    }
}
