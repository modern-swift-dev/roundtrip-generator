// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.wire.wire.streams

import com.example.api.ApiLocalTime
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiStreamEventType
import com.example.api.Base64ByteArray
import com.example.api.ByteArrayBase64Serializer
import com.example.api.LocalTimeSerializer
import com.example.api.apiContentEquals
import com.example.api.apiContentHashCode
import com.example.wire.wire.bodies.models.Presence
import kotlinx.datetime.LocalTime
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.builtins.MapSerializer
import kotlinx.serialization.serializer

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

        companion object {
            internal val streamEvents: List<ApiStreamEventType<Event>> =
                listOf(
                    ApiStreamEventType.Data("bytes", ByteArrayBase64Serializer) { Bytes(it) },
                    ApiStreamEventType.Data("bytes_list", ListSerializer(ByteArrayBase64Serializer)) { BytesList(it) },
                    ApiStreamEventType.Data("bytes_map", MapSerializer(serializer<String>(), ByteArrayBase64Serializer)) { BytesMap(it) },
                    ApiStreamEventType.Data("hour", LocalTimeSerializer) { Hour(it) },
                    ApiStreamEventType.Data("number", serializer<Long>()) { Number(it) },
                    ApiStreamEventType.Data("fields", serializer<Presence>()) { Fields(it) },
                    ApiStreamEventType.Data("companion", serializer<String>()) { Companion_(it) },
                )
        }
    }
}
