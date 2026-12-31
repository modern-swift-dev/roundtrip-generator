package com.example.api

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.test.context.SpringBootTest.UseMainMethod
import org.springframework.boot.test.context.TestConfiguration
import org.springframework.context.annotation.Bean
import java.net.Socket

/** Runs the generated `main`, which lets a query contain brackets that are not percent-encoded. */
@SpringBootTest(
    classes = [GeneratedApiApplication::class, RawBracketsHttpTest.HandWritten::class],
    useMainMethod = UseMainMethod.ALWAYS,
    webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
)
class RawBracketsHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @TestConfiguration
    class HandWritten {
        @Bean
        fun security(): GeneratedSecurityMiddleware = AllowAllGeneratedSecurityMiddleware()

        @Bean
        fun service() = ParameterCasesHttpTest.App().service()
    }

    @Test
    fun `a query may contain raw brackets`() {
        val response = get("/showcase/parameters/values/1?count=1&filter[name]=a[b]")

        assertEquals("HTTP/1.1 200", response.first().trim())
        assertTrue(response.last().contains(""""filter_name":"a[b]""""), response.last())
    }

    /** Java's `URI` refuses raw brackets, so this writes the request itself. */
    private fun get(target: String): List<String> =
        Socket("localhost", port).use { socket ->
            socket.getOutputStream().write("GET $target HTTP/1.1\r\nHost: localhost\r\nConnection: close\r\n\r\n".toByteArray())
            socket.getInputStream().bufferedReader().readLines()
        }
}
