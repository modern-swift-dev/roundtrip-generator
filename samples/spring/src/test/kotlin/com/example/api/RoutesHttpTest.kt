package com.example.api

import com.example.api.showcase.routes.NotImplementedShowcaseRoutesService
import com.example.api.showcase.routes.ShowcaseRoutesController
import com.example.api.showcase.routes.ShowcaseRoutesDeleteUserRequest
import com.example.api.showcase.routes.ShowcaseRoutesGetMeRequest
import com.example.api.showcase.routes.ShowcaseRoutesGetMyTeamSectionRequest
import com.example.api.showcase.routes.ShowcaseRoutesGetPostRequest
import com.example.api.showcase.routes.ShowcaseRoutesGetTeamEntryRequest
import com.example.api.showcase.routes.ShowcaseRoutesGetUserRequest
import com.example.api.showcase.routes.ShowcaseRoutesListPostsRequest
import com.example.api.showcase.routes.ShowcaseRoutesService
import com.example.api.showcase.routes.models.RouteEcho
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

/** The generated server starts and routes when operations have different names or a fixed segment where another has a placeholder. */
@SpringBootTest(classes = [RoutesHttpTest.App::class], webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class RoutesHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(ShowcaseRoutesController::class, GeneratedSerializationConfiguration::class)
    class App {
        @Bean
        fun security() = AllowAllGeneratedSecurityMiddleware()

        @Bean
        fun service(): ShowcaseRoutesService =
            object : ShowcaseRoutesService by NotImplementedShowcaseRoutesService() {
                override suspend fun getUser(request: ShowcaseRoutesGetUserRequest) = echo("getUser", request.id)

                override suspend fun deleteUser(request: ShowcaseRoutesDeleteUserRequest) = echo("deleteUser", request.userId)

                override suspend fun listPosts(request: ShowcaseRoutesListPostsRequest) = echo("listPosts", request.userId)

                override suspend fun getPost(request: ShowcaseRoutesGetPostRequest) = echo("getPost", request.owner, request.id)

                override suspend fun getMe(request: ShowcaseRoutesGetMeRequest) = echo("getMe")

                override suspend fun getMyTeamSection(request: ShowcaseRoutesGetMyTeamSectionRequest) =
                    echo("getMyTeamSection", request.section)

                override suspend fun getTeamEntry(request: ShowcaseRoutesGetTeamEntryRequest) =
                    echo("getTeamEntry", request.team, request.kind, request.entry)
            }

        private fun echo(
            operation: String,
            vararg values: String,
        ) = GeneratedResponse(RouteEcho(operation, values.toList()))
    }

    private val client = HttpClient.newHttpClient()

    @Test
    fun placeholdersInOnePositionMayHaveDifferentNames() {
        assertEquals(RouteEcho("getUser", listOf("a")), echo("GET", "/showcase/routes/users/a"))
        assertEquals(RouteEcho("deleteUser", listOf("a")), echo("DELETE", "/showcase/routes/users/a"))
        assertEquals(RouteEcho("listPosts", listOf("a")), echo("GET", "/showcase/routes/users/a/posts"))
        assertEquals(RouteEcho("getPost", listOf("a", "b")), echo("GET", "/showcase/routes/users/a/posts/b"))
    }

    @Test
    fun aFixedSegmentHidesNoOtherOperation() {
        assertEquals(RouteEcho("getMe", emptyList()), echo("GET", "/showcase/routes/users/me"))
        assertEquals(RouteEcho("listPosts", listOf("me")), echo("GET", "/showcase/routes/users/me/posts"))
        assertEquals(RouteEcho("getPost", listOf("me", "b")), echo("GET", "/showcase/routes/users/me/posts/b"))
        assertEquals(RouteEcho("getMyTeamSection", listOf("photos")), echo("GET", "/showcase/routes/teams/my%20team/photos"))
        assertEquals(RouteEcho("getTeamEntry", listOf("my team", "photos", "1")), echo("GET", "/showcase/routes/teams/my%20team/photos/1"))
        assertEquals(RouteEcho("getTeamEntry", listOf("a", "photos", "1")), echo("GET", "/showcase/routes/teams/a/photos/1"))
    }

    private fun echo(
        method: String,
        path: String,
    ): RouteEcho {
        val request = HttpRequest.newBuilder(URI("http://localhost:$port$path")).method(method, HttpRequest.BodyPublishers.noBody())
        val response = client.send(request.build(), HttpResponse.BodyHandlers.ofString())
        assertEquals(200, response.statusCode(), response.body())
        return Json.decodeFromString(response.body())
    }
}
