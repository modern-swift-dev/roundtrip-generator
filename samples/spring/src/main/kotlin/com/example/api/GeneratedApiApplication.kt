// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api

import org.apache.tomcat.util.buf.EncodedSolidusHandling
import org.springframework.boot.autoconfigure.SpringBootApplication
import org.springframework.boot.runApplication
import org.springframework.boot.tomcat.TomcatConnectorCustomizer
import org.springframework.context.annotation.Bean

@SpringBootApplication
class GeneratedApiApplication {
    /** Lets path parameters contain an encoded `/` or `\`, which Tomcat refuses by default. */
    @Bean
    fun encodedSlashesInPaths() =
        TomcatConnectorCustomizer { connector ->
            connector.encodedSolidusHandling = EncodedSolidusHandling.PASS_THROUGH.value
            connector.encodedReverseSolidusHandling = EncodedSolidusHandling.PASS_THROUGH.value
        }
}

fun main(args: Array<String>) {
    runApplication<GeneratedApiApplication>(*args) {
        // The application's configuration wins over these defaults.
        setDefaultProperties(
            mapOf(
                // Tomcat refuses `?filter[name]=a`, which many clients send without encoding the brackets.
                "server.tomcat.relaxed-query-chars" to "[,]",
                // Spring's own limits, 1 MB per file, refuse an ordinary photo.
                "spring.servlet.multipart.max-file-size" to "20MB",
                "spring.servlet.multipart.max-request-size" to "20MB",
            ),
        )
    }
}
