package com.example.api

import com.example.api.showcase.notes.ShowcaseNotesController
import com.example.api.showcase.notes.ShowcaseNotesEchoNotesRequest
import com.example.api.showcase.notes.ShowcaseNotesService
import kotlinx.serialization.json.Json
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

/** A dynamic object can have one name for its data. */
@SpringBootTest(classes = [NotesHttpTest.App::class], webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class NotesHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(ShowcaseNotesController::class, GeneratedSerializationConfiguration::class)
    class App {
        @Bean
        fun security() = AllowAllGeneratedSecurityMiddleware()

        @Bean
        fun service(): ShowcaseNotesService =
            object : ShowcaseNotesService {
                override suspend fun echoNotes(request: ShowcaseNotesEchoNotesRequest) = GeneratedResponse(request.body)
            }
    }

    @Test
    fun theDataKeepsItsName() {
        val extra = """{"kind":"text","extra":{"text":"a"}}"""
        val same = """{"kind":"text","data":{"text":"b"},"author":"c"}"""
        val json = """{"extra":$extra,"same":$same}"""
        val request =
            HttpRequest
                .newBuilder(URI("http://localhost:$port/showcase/notes"))
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(json))
        val response = HttpClient.newHttpClient().send(request.build(), HttpResponse.BodyHandlers.ofString())

        assertEquals(200, response.statusCode(), response.body())
        assertEquals(Json.parseToJsonElement(json), Json.parseToJsonElement(response.body()))
    }
}
