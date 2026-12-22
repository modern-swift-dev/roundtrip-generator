package com.example.api

import com.example.api.meta.info.MetaInfoGetRequest
import com.example.api.meta.info.MetaInfoService
import com.example.api.meta.shared.ApiMeta
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.test.context.TestConfiguration
import org.springframework.context.annotation.Bean
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse

// The whole generated application, found by component scanning, with only one of its services implemented.
@SpringBootTest(
    classes = [GeneratedApiApplication::class, GeneratedApplicationTest.HandWritten::class],
    webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
)
class GeneratedApplicationTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @TestConfiguration
    class HandWritten {
        @Bean
        fun security(): GeneratedSecurityMiddleware = AllowAllGeneratedSecurityMiddleware()

        @Bean
        fun metaInfo(): MetaInfoService =
            object : MetaInfoService {
                override suspend fun get(request: MetaInfoGetRequest) = GeneratedResponse(ApiMeta(majors = listOf(1, 2)))
            }
    }

    private fun get(path: String): HttpResponse<String> =
        HttpClient
            .newHttpClient()
            .send(HttpRequest.newBuilder(URI("http://localhost:$port$path")).build(), HttpResponse.BodyHandlers.ofString())

    @Test
    fun aServiceWithoutImplementationAnswers501() {
        assertEquals(501, get("/group").statusCode())
    }

    @Test
    fun anImplementationReplacesTheFallback() {
        val response = get("/api/meta")
        assertEquals(200, response.statusCode())
        assertEquals("""{"majors":[1,2]}""", response.body())
    }
}
