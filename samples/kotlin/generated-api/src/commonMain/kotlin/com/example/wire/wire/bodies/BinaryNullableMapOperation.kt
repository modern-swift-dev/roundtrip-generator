// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.bodies

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ByteArrayBase64Serializer
import com.example.api.apiContentEquals
import com.example.api.apiContentHashCode
import io.ktor.util.reflect.typeInfo
import kotlinx.serialization.builtins.MapSerializer
import kotlinx.serialization.builtins.nullable
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.serializer
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("WireWireBodiesBinaryNullableMapOperation")
object BinaryNullableMapOperation {
    data class Request(
        val body: Map<String, ByteArray?>,
    ) : ApiRequestConvertible {
        override fun equals(other: Any?): Boolean {
            if (this === other) return true
            if (other !is Request) return false
            if (!body.apiContentEquals(other.body)) return false
            return true
        }

        override fun hashCode(): Int {
            var result = body.apiContentHashCode()
            return result
        }

        override fun toApiRequest(): ApiRequest =
            ApiRequest(
                method = "POST",
                path = requestPath(),
                queryParameters = queryParameters(),
                headers = headers(),
                body = Json.encodeToJsonElement(MapSerializer(serializer<String>(), ByteArrayBase64Serializer.nullable), body),
                bodyType = typeInfo<JsonElement>(),
                contentType = "application/json",
                accept = "application/json",
            )

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/wire/bodies/binary/nullable-map")

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> = emptyMap()
    }
}
