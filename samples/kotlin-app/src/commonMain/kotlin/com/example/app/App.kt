package com.example.app

import com.example.api.ApiError
import com.example.api.ApiModules
import com.example.api.KtorRestClient
import com.example.api.apiKoinModule
import com.example.api.showcase.parameters.EchoTimesOperation
import com.example.api.showcase.parameters.models.TimeEcho
import io.ktor.client.HttpClient
import kotlinx.coroutines.flow.SharedFlow
import kotlinx.datetime.LocalTime
import kotlinx.serialization.json.Json
import org.koin.core.module.Module

/** Uses a type of every library in the client's public API. */
class App(httpClient: HttpClient) {
    private val client = KtorRestClient(httpClient = httpClient, baseUrlProvider = { "https://example.com" }, apiKeyProvider = { null })
    private val modules = ApiModules(client)

    val errors: SharedFlow<ApiError> = modules.errors

    val koinModule: Module = apiKoinModule(httpClient = httpClient, baseUrlProvider = { "https://example.com" }, apiKeyProvider = { null })

    suspend fun echo(time: LocalTime): TimeEcho {
        val body = TimeEcho(days = emptyList(), times = listOf(time))
        val request = EchoTimesOperation.Request(pathTime = time, queryTime = time, headerTime = time, body = body)
        return modules.showcaseModule.parametersApi.echoTimes(request).value
    }

    fun encoded(echo: TimeEcho): String = Json.encodeToString(TimeEcho.serializer(), echo)
}
