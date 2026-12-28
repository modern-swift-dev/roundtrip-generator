package com.example.api

import com.example.api.showcase.partialpaths.ShowcasePartialPathsController
import com.example.api.showcase.partialpaths.ShowcasePartialPathsService
import com.example.api.showcase.paths.ShowcasePathsController
import com.example.api.showcase.paths.ShowcasePathsService
import com.example.api.showcase.routes.models.RouteEcho
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.MethodSource
import org.junit.jupiter.params.provider.ValueSource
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
import java.lang.reflect.Proxy

/** The generated server matches the paths of `samples/path-cases.json` like every other generated server. */
@SpringBootTest(classes = [PathCasesHttpTest.App::class], webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class PathCasesHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(ShowcasePathsController::class, ShowcasePartialPathsController::class, GeneratedSerializationConfiguration::class)
    class App {
        @Bean
        fun security() = AllowAllGeneratedSecurityMiddleware()

        @Bean
        fun encodedSlashesInPaths() = GeneratedApiApplication().encodedSlashesInPaths()

        @Bean
        fun paths() = echoing(ShowcasePathsService::class.java)

        @Bean
        fun partialPaths() = echoing(ShowcasePartialPathsService::class.java)

        /** Answers every operation with its name and the values it received. */
        private fun <Service : Any> echoing(service: Class<Service>): Service =
            service.cast(
                Proxy.newProxyInstance(service.classLoader, arrayOf(service)) { _, method, arguments ->
                    val request = arguments[0]
                    val fields = request.javaClass.declaredFields.filter { it.type == String::class.java }
                    GeneratedResponse(
                        RouteEcho(
                            operation = method.name,
                            values =
                                fields.map {
                                    it.isAccessible = true
                                    it.get(request) as String
                                },
                        ),
                    )
                },
            )
    }

    @Serializable
    data class PathCase(
        val operation: String,
        val target: String,
        val values: List<String>,
    ) {
        override fun toString() = operation
    }

    companion object {
        @JvmStatic
        fun cases(): List<PathCase> = Json.decodeFromString(File("../path-cases.json").readText())
    }

    private val client = HttpClient.newHttpClient()

    private fun get(target: String): HttpResponse<String> =
        client.send(
            HttpRequest.newBuilder(URI("http://localhost:$port$target")).build(),
            HttpResponse.BodyHandlers.ofString(),
        )

    @ParameterizedTest
    @MethodSource("cases")
    fun everyServerMatchesTheSamePaths(case: PathCase) {
        val response = get(case.target)

        assertEquals(200, response.statusCode(), response.body())
        assertEquals(RouteEcho(case.operation, case.values), Json.decodeFromString<RouteEcho>(response.body()))
    }

    @ParameterizedTest
    @ValueSource(strings = ["/showcase/paths/Case", "/showcase/paths/items/a/b:cancel", "/showcase/paths/x/y"])
    fun otherPathsAreNotFound(target: String) {
        assertEquals(404, get(target).statusCode())
    }
}
