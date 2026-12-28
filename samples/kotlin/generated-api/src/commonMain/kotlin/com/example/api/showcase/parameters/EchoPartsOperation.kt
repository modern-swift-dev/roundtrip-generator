// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.parameters

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.MultipartBody
import com.example.api.toApiFormValue
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("ShowcaseParametersEchoPartsOperation")
object EchoPartsOperation {
    data class Request(
        val apiKey: String? = null,
        val body: MultipartBody = MultipartBody(),
    ) : ApiRequestConvertible {
        fun withService(part: MultipartBody.Part): Request =
            copy(body = body.copy(parts = body.parts + ("service" to part), additionalParts = body.additionalParts.filterNot { it.first == "service" }))
        fun appendService(part: MultipartBody.Part): Request =
            if (body.parts.containsKey("service")) copy(body = body.copy(additionalParts = body.additionalParts + ("service" to part))) else withService(part)

        fun withSecurity(part: MultipartBody.Part): Request =
            copy(body = body.copy(parts = body.parts + ("security" to part), additionalParts = body.additionalParts.filterNot { it.first == "security" }))
        fun appendSecurity(part: MultipartBody.Part): Request =
            if (body.parts.containsKey("security")) copy(body = body.copy(additionalParts = body.additionalParts + ("security" to part))) else withSecurity(part)

        fun withEventStreams(part: MultipartBody.Part): Request =
            copy(body = body.copy(parts = body.parts + ("eventStreams" to part), additionalParts = body.additionalParts.filterNot { it.first == "eventStreams" }))
        fun appendEventStreams(part: MultipartBody.Part): Request =
            if (body.parts.containsKey("eventStreams")) copy(body = body.copy(additionalParts = body.additionalParts + ("eventStreams" to part))) else withEventStreams(part)

        override fun toApiRequest(): ApiRequest =
            ApiRequest(
                method = "POST",
                path = requestPath(),
                queryParameters = queryParameters(),
                headers = headers(),
                body = body.requireParts("service", "security", "eventStreams"),
                bodyType = null,
                contentType = null,
                accept = "application/json",
            )

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/showcase/parameters/names")

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            this.apiKey?.takeIf { it.isNotBlank() }?.let { values["Authorization"] = it.toApiFormValue() }
            return values
        }
    }
}
