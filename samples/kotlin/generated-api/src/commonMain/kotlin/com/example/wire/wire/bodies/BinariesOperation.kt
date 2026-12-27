// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.bodies

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.LocalizedData
import com.example.api.PatchableValue
import com.example.api.apiBodySerializer
import com.example.wire.wire.bodies.models.Binaries
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("WireWireBodiesBinariesOperation")
object BinariesOperation {
    data class Request(
        val body: Binaries,
    ) : ApiRequestConvertible {
        override fun toApiRequest(): ApiRequest =
            ApiRequest(
                method = "POST",
                path = requestPath(),
                queryParameters = queryParameters(),
                headers = headers(),
                body = body,
                bodyType = apiBodySerializer<Binaries>(),
                contentType = "application/json",
                accept = "application/json",
            )

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/wire/bodies/binaries")

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> = emptyMap()
    }
}
