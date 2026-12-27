// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.bodies

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.apiBodySerializer
import com.example.wire.wire.bodies.models.Level
import com.example.wire.wire.bodies.models.Values
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("WireWireBodiesValuesOperation")
object ValuesOperation {
    data class Request(
        val body: Values,
    ) : ApiRequestConvertible {
        override fun toApiRequest(): ApiRequest =
            ApiRequest(
                method = "POST",
                path = requestPath(),
                queryParameters = queryParameters(),
                headers = headers(),
                body = body,
                bodyType = apiBodySerializer<Values>(),
                contentType = "application/json",
                accept = "application/json",
            )

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/wire/bodies/values")

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> = emptyMap()
    }
}
