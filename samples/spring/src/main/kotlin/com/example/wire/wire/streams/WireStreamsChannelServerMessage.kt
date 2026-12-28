// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.streams

import com.example.wire.ApiLocalTime
import com.example.wire.Base64ByteArray
import com.example.wire.ByteArrayBase64Serializer
import com.example.wire.GeneratedServerMessage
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
sealed interface WireStreamsChannelServerMessage : GeneratedServerMessage {
    @Serializable
    @SerialName("bytes")
    data class Bytes(
        val data: Base64ByteArray,
    ) : WireStreamsChannelServerMessage {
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
    ) : WireStreamsChannelServerMessage {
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
    ) : WireStreamsChannelServerMessage {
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
    ) : WireStreamsChannelServerMessage

    @Serializable
    @SerialName("number")
    data class Number(
        val data: Long,
    ) : WireStreamsChannelServerMessage

    @Serializable
    @SerialName("fields")
    data class Fields(
        val data: Presence,
    ) : WireStreamsChannelServerMessage

    @Serializable
    @SerialName("companion")
    data class Companion_(
        val data: String,
    ) : WireStreamsChannelServerMessage

    override fun toWireMessage(json: Json): GeneratedWireMessage =
        when (this) {
            is Bytes -> GeneratedWireMessage("bytes", json.encodeToJsonElement(ByteArrayBase64Serializer, data))
            is BytesList -> GeneratedWireMessage("bytes_list", json.encodeToJsonElement(ListSerializer(ByteArrayBase64Serializer), data))
            is BytesMap -> GeneratedWireMessage("bytes_map", json.encodeToJsonElement(MapSerializer(serializer<String>(), ByteArrayBase64Serializer), data))
            is Hour -> GeneratedWireMessage("hour", json.encodeToJsonElement(LocalTimeSerializer, data))
            is Number -> GeneratedWireMessage("number", json.encodeToJsonElement(serializer<Long>(), data))
            is Fields -> GeneratedWireMessage("fields", json.encodeToJsonElement(serializer<Presence>(), data))
            is Companion_ -> GeneratedWireMessage("companion", json.encodeToJsonElement(serializer<String>(), data))
        }
}
