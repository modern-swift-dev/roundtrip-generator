// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.streams

import com.example.api.ApiLocalTime
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponseType
import com.example.api.Base64ByteArray
import com.example.api.ByteArrayBase64Serializer
import com.example.api.LocalTimeSerializer
import com.example.api.ServerSentEvent
import com.example.api.ServerSentEventDataDecoder
import com.example.api.apiContentEquals
import com.example.api.apiContentHashCode
import com.example.wire.wire.bodies.models.Presence
import com.rickclephas.kmp.nativecoroutines.NativeCoroutinesIgnore
import kotlinx.datetime.LocalTime
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.builtins.MapSerializer
import kotlinx.serialization.serializer
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("WireWireStreamsEventsOperation")
object EventsOperation {
    class Request : ApiRequestConvertible {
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

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/wire/streams/events")

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> = emptyMap()
    }

    sealed interface Event {
        data class Bytes(
            val data: Base64ByteArray,
        ) : Event {
            override fun equals(other: Any?): Boolean {
                if (this === other) return true
                if (other !is Bytes) return false
                if (!data.apiContentEquals(other.data)) return false
                return true
            }
            override fun hashCode(): Int {
                var result = data.apiContentHashCode()
                return result
            }
        }

        data class BytesList(
            val data: List<Base64ByteArray>,
        ) : Event {
            override fun equals(other: Any?): Boolean {
                if (this === other) return true
                if (other !is BytesList) return false
                if (!data.apiContentEquals(other.data)) return false
                return true
            }
            override fun hashCode(): Int {
                var result = data.apiContentHashCode()
                return result
            }
        }

        data class BytesMap(
            val data: Map<String, Base64ByteArray>,
        ) : Event {
            override fun equals(other: Any?): Boolean {
                if (this === other) return true
                if (other !is BytesMap) return false
                if (!data.apiContentEquals(other.data)) return false
                return true
            }
            override fun hashCode(): Int {
                var result = data.apiContentHashCode()
                return result
            }
        }

        data class Hour(
            val data: ApiLocalTime,
        ) : Event

        data class Number(
            val data: Long,
        ) : Event

        data class Fields(
            val data: Presence,
        ) : Event

        data class Companion_(
            val data: String,
        ) : Event
    }

    @NativeCoroutinesIgnore
    suspend fun decodeEvent(
        event: ServerSentEvent,
        decoder: ServerSentEventDataDecoder,
    ): Event? =
        when (event.event) {
            "bytes" -> Event.Bytes(decoder.decode(event.data, ApiResponseType<ByteArray>(typeName = "ByteArray", mimeType = "application/json", serializer = ByteArrayBase64Serializer)))
            "bytes_list" -> Event.BytesList(decoder.decode(event.data, ApiResponseType<List<ByteArray>>(typeName = "List<ByteArray>", mimeType = "application/json", serializer = ListSerializer(ByteArrayBase64Serializer))))
            "bytes_map" -> Event.BytesMap(decoder.decode(event.data, ApiResponseType<Map<String, ByteArray>>(typeName = "Map<String, ByteArray>", mimeType = "application/json", serializer = MapSerializer(serializer<String>(), ByteArrayBase64Serializer))))
            "hour" -> Event.Hour(decoder.decode(event.data, ApiResponseType<LocalTime>(typeName = "LocalTime", mimeType = "application/json", serializer = LocalTimeSerializer)))
            "number" -> Event.Number(decoder.decode(event.data, ApiResponseType<Long>(typeName = "Long", mimeType = "application/json", serializer = serializer())))
            "fields" -> Event.Fields(decoder.decode(event.data, ApiResponseType<Presence>(typeName = "Presence", mimeType = "application/json", serializer = serializer())))
            "companion" -> Event.Companion_(decoder.decode(event.data, ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer())))
            else -> null
        }
}
