// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.parameters

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponseType
import com.example.api.ServerSentEvent
import com.example.api.ServerSentEventDataDecoder
import com.example.api.toApiFormValue
import com.example.api.toApiPathSegment
import com.example.api.toCookieHeader
import com.rickclephas.kmp.nativecoroutines.NativeCoroutinesIgnore
import kotlinx.serialization.serializer
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("ShowcaseParametersEchoNamesOperation")
object EchoNamesOperation {
    data class Request(
        val service: String,
        val values: List<String>,
        val security: String,
        val request: String? = null,
        val eventStreams: String,
        val client: String? = null,
        val cookies: String,
        val headers: String? = null,
        val apiKey: String? = null,
    ) : ApiRequestConvertible {
        override fun toApiRequest(): ApiRequest =
            ApiRequest(
                method = "GET",
                path = requestPath(),
                queryParameters = queryParameters(),
                headers = headers(),
                body = null,
                bodyType = null,
                contentType = null,
                accept = "text/event-stream",
            )

        private fun requestPath(): ApiRequestPath {
            val path =
                "/showcase/parameters/names/{service}"
                    .replace("{service}", this.service.toApiPathSegment())
            return ApiRequestPath.Relative(path = path)
        }

        private fun queryParameters(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            values["values"] = this.values.toApiFormValue()
            values["security"] = this.security.toApiFormValue()
            this.request?.let { values["request"] = it.toApiFormValue() }
            return values
        }

        private fun headers(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            values["X-Event-Streams"] = this.eventStreams.toApiFormValue()
            this.client?.let { values["X-Client"] = it.toApiFormValue() }
            this.apiKey?.takeIf { it.isNotBlank() }?.let { values["Authorization"] = it.toApiFormValue() }
            val cookies = mutableMapOf<String, String>()
            cookies["cookies"] = this.cookies.toApiFormValue()
            this.headers?.let { cookies["headers"] = it.toApiFormValue() }
            cookies.toCookieHeader()?.let { values["Cookie"] = it }
            return values
        }
    }

    sealed interface Event {
        data class Names(
            val data: List<String>,
        ) : Event
    }

    @NativeCoroutinesIgnore
    suspend fun decodeEvent(
        event: ServerSentEvent,
        decoder: ServerSentEventDataDecoder,
    ): Event? =
        when (event.event) {
            "names" -> Event.Names(decoder.decode(event.data, ApiResponseType<List<String>>(typeName = "List<String>", mimeType = "application/json", serializer = serializer())))
            else -> null
        }
}
