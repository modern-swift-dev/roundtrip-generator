package com.example.api

import com.example.api.showcase.parameters.ShowcaseParametersController
import com.example.api.showcase.parameters.ShowcaseParametersEchoDatesRequest
import com.example.api.showcase.parameters.ShowcaseParametersEchoValuesRequest
import com.example.api.showcase.parameters.ShowcaseParametersService
import com.example.api.showcase.parameters.models.DateEcho
import com.example.api.showcase.parameters.models.ValueEcho
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.MethodSource
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.SpringBootConfiguration
import org.springframework.boot.autoconfigure.EnableAutoConfiguration
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import org.springframework.http.HttpStatus
import org.springframework.web.server.ResponseStatusException
import java.io.File
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse

/** The generated server reads the requests of `samples/parameter-cases.json` like every other generated server. */
@SpringBootTest(classes = [ParameterCasesHttpTest.App::class], webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class ParameterCasesHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(ShowcaseParametersController::class, GeneratedSerializationConfiguration::class)
    class App {
        @Bean
        fun security() = AllowAllGeneratedSecurityMiddleware()

        @Bean
        fun service(): ShowcaseParametersService =
            object : ShowcaseParametersService {
                override suspend fun echoDates(request: ShowcaseParametersEchoDatesRequest): GeneratedResponse<DateEcho> =
                    throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

                override suspend fun echoValues(request: ShowcaseParametersEchoValuesRequest) =
                    GeneratedResponse(
                        ValueEcho(
                            pathNumbers = request.pathNumbers,
                            count = request.count,
                            signed = request.signed,
                            unsigned = request.unsigned,
                            wide = request.wide,
                            flag = request.flag,
                            visibility = request.visibility,
                            text = request.text,
                            filterName = request.filterName,
                            numbers = request.numbers,
                            unsignedNumbers = request.unsignedNumbers,
                            texts = request.texts,
                            defaulted = request.defaulted,
                            headerNumber = request.headerNumber,
                            headerText = request.headerText,
                            headerNumbers = request.headerNumbers,
                            headerTexts = request.headerTexts,
                            cookieNumber = request.cookieNumber,
                            cookieNumbers = request.cookieNumbers,
                        ),
                    )
            }
    }

    @Serializable
    data class ParameterCase(
        val name: String,
        val target: String,
        val headers: List<List<String>> = emptyList(),
        val status: Int,
        val expected: JsonObject? = null,
    ) {
        override fun toString() = name
    }

    companion object {
        @JvmStatic
        fun cases(): List<ParameterCase> = Json.decodeFromString(File("../parameter-cases.json").readText())
    }

    private val client = HttpClient.newHttpClient()

    @ParameterizedTest
    @MethodSource("cases")
    fun everyServerReadsTheSameValues(case: ParameterCase) {
        val request = HttpRequest.newBuilder(URI("http://localhost:$port${case.target}"))
        case.headers.forEach { (name, value) -> request.header(name, value) }
        val response = client.send(request.build(), HttpResponse.BodyHandlers.ofString())

        assertEquals(case.status, response.statusCode(), response.body())
        val expected = case.expected ?: return
        val body: Map<String, JsonElement> = Json.parseToJsonElement(response.body()).jsonObject
        assertEquals(expected.toMap(), expected.mapValues { (name, _) -> body[name] ?: JsonNull })
    }
}
