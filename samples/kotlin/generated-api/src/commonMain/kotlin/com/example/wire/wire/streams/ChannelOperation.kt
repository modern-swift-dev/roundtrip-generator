// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.streams

import com.example.api.ApiLocalTime
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.Base64ByteArray
import com.example.api.apiContentEquals
import com.example.api.apiContentHashCode
import com.example.wire.wire.bodies.models.Presence
import kotlinx.datetime.LocalTime
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("WireWireStreamsChannelOperation")
object ChannelOperation {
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
                accept = "*/*",
            )

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/wire/streams/channel")

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> = emptyMap()
    }

    @Serializable
    sealed interface ClientMessage {
        @Serializable
        @SerialName("bytes")
        data class Bytes(
            val data: Base64ByteArray,
        ) : ClientMessage {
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

        @Serializable
        @SerialName("bytes_list")
        data class BytesList(
            val data: List<Base64ByteArray>,
        ) : ClientMessage {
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

        @Serializable
        @SerialName("bytes_map")
        data class BytesMap(
            val data: Map<String, Base64ByteArray>,
        ) : ClientMessage {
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

        @Serializable
        @SerialName("hour")
        data class Hour(
            val data: ApiLocalTime,
        ) : ClientMessage

        @Serializable
        @SerialName("number")
        data class Number(
            val data: Long,
        ) : ClientMessage

        @Serializable
        @SerialName("fields")
        data class Fields(
            val data: Presence,
        ) : ClientMessage

        @Serializable
        @SerialName("companion")
        data class Companion_(
            val data: String,
        ) : ClientMessage
    }

    @Serializable
    sealed interface ServerMessage {
        @Serializable
        @SerialName("bytes")
        data class Bytes(
            val data: Base64ByteArray,
        ) : ServerMessage {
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

        @Serializable
        @SerialName("bytes_list")
        data class BytesList(
            val data: List<Base64ByteArray>,
        ) : ServerMessage {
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

        @Serializable
        @SerialName("bytes_map")
        data class BytesMap(
            val data: Map<String, Base64ByteArray>,
        ) : ServerMessage {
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

        @Serializable
        @SerialName("hour")
        data class Hour(
            val data: ApiLocalTime,
        ) : ServerMessage

        @Serializable
        @SerialName("number")
        data class Number(
            val data: Long,
        ) : ServerMessage

        @Serializable
        @SerialName("fields")
        data class Fields(
            val data: Presence,
        ) : ServerMessage

        @Serializable
        @SerialName("companion")
        data class Companion_(
            val data: String,
        ) : ServerMessage
    }
}
