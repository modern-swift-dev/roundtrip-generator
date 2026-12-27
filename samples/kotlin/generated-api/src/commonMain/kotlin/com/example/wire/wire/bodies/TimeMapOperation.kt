// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.bodies

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.LocalTimeSerializer
import com.example.api.apiBodySerializer
import kotlinx.datetime.LocalTime
import kotlinx.serialization.builtins.MapSerializer
import kotlinx.serialization.serializer
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("WireWireBodiesTimeMapOperation")
object TimeMapOperation {
    data class Request(
        val body: Map<String, LocalTime>,
    ) : ApiRequestConvertible {
        override fun toApiRequest(): ApiRequest =
            ApiRequest(
                method = "POST",
                path = requestPath(),
                queryParameters = queryParameters(),
                headers = headers(),
                body = body,
                bodyType = apiBodySerializer(MapSerializer(serializer<String>(), LocalTimeSerializer)),
                contentType = "application/json",
                accept = "application/json",
            )

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/wire/bodies/time/map")

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> = emptyMap()
    }
}
