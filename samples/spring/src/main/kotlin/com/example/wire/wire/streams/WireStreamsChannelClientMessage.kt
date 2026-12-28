// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.streams

import com.example.wire.ApiLocalTime
import com.example.wire.Base64ByteArray
import com.example.wire.ByteArrayBase64Serializer
import com.example.wire.GeneratedClientMessageDecoder
import com.example.wire.GeneratedWireMessage
import com.example.wire.LocalTimeSerializer
import com.example.wire.apiContentEquals
import com.example.wire.apiContentHashCode
import com.example.wire.wire.bodies.models.Presence
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.builtins.MapSerializer
import kotlinx.serialization.json.Json
import kotlinx.serialization.serializer

@Serializable
sealed interface WireStreamsChannelClientMessage {
    @Serializable
    @SerialName("bytes")
    data class Bytes(
        val data: Base64ByteArray,
    ) : WireStreamsChannelClientMessage {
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
    ) : WireStreamsChannelClientMessage {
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
    ) : WireStreamsChannelClientMessage {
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
    ) : WireStreamsChannelClientMessage

    @Serializable
    @SerialName("number")
    data class Number(
        val data: Long,
    ) : WireStreamsChannelClientMessage

    @Serializable
    @SerialName("fields")
    data class Fields(
        val data: Presence,
    ) : WireStreamsChannelClientMessage

    @Serializable
    @SerialName("companion")
    data class Companion_(
        val data: String,
    ) : WireStreamsChannelClientMessage

    companion object : GeneratedClientMessageDecoder<WireStreamsChannelClientMessage> {
        override fun fromWireMessage(
            message: GeneratedWireMessage,
            json: Json,
        ): WireStreamsChannelClientMessage? =
            when (message.type) {
                "bytes" -> Bytes(json.decodeFromJsonElement(ByteArrayBase64Serializer, message.requireData()))
                "bytes_list" -> BytesList(json.decodeFromJsonElement(ListSerializer(ByteArrayBase64Serializer), message.requireData()))
                "bytes_map" -> BytesMap(json.decodeFromJsonElement(MapSerializer(serializer<String>(), ByteArrayBase64Serializer), message.requireData()))
                "hour" -> Hour(json.decodeFromJsonElement(LocalTimeSerializer, message.requireData()))
                "number" -> Number(json.decodeFromJsonElement(serializer<Long>(), message.requireData()))
                "fields" -> Fields(json.decodeFromJsonElement(serializer<Presence>(), message.requireData()))
                "companion" -> Companion_(json.decodeFromJsonElement(serializer<String>(), message.requireData()))
                else -> null
            }
    }
}
