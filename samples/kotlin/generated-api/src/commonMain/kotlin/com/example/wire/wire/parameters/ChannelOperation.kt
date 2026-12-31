// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.parameters

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.toApiPathSegment
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("WireWireParametersChannelOperation")
object ChannelOperation {
    data class Request(
        val text: String,
        val ids: List<ULong>,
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
                accept = "*/*",
            )

        private fun requestPath(): ApiRequestPath {
            val path =
                "/wire/parameters/text/{text}/channel/{ids}"
                    .replace("{text}", this.text.toApiPathSegment())
                    .replace("{ids}", this.ids.toApiPathSegment())
            return ApiRequestPath.Relative(path = path)
        }

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> = emptyMap()
    }

    @Serializable
    sealed interface ClientMessage {
        @Serializable
        @SerialName("leave")
        data object Leave : ClientMessage
    }

    @Serializable
    sealed interface ServerMessage {
        @Serializable
        @SerialName("text")
        data class Text(
            val data: String,
        ) : ServerMessage
    }
}
