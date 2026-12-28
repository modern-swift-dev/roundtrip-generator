// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.bodies.models

import com.example.wire.Base64ByteArray
import com.example.wire.apiContentEquals
import com.example.wire.apiContentHashCode
import kotlinx.serialization.ExperimentalSerializationApi
import kotlinx.serialization.KSerializer
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.SerializationException
import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.descriptors.buildClassSerialDescriptor
import kotlinx.serialization.encoding.Decoder
import kotlinx.serialization.encoding.Encoder
import kotlinx.serialization.json.JsonClassDiscriminator
import kotlinx.serialization.json.JsonDecoder
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonEncoder
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.decodeFromJsonElement
import kotlinx.serialization.json.encodeToJsonElement
import kotlinx.serialization.json.jsonObject

// Generated code. Modify at your own risk.
@OptIn(ExperimentalSerializationApi::class)
@Serializable(with = BinaryPayload.Serializer::class)
@JsonClassDiscriminator("kind")
sealed class BinaryPayload {
    @SerialName("one")
    @Serializable
    data class One(
        val previews: List<Base64ByteArray>,
        @SerialName("data")
        val payload: Base64ByteArray,
    ) : BinaryPayload() {
        override fun equals(other: Any?): Boolean {
            if (this === other) return true
            if (other !is One) return false
            if (!previews.apiContentEquals(other.previews)) return false
            if (!payload.apiContentEquals(other.payload)) return false
            return true
        }

        override fun hashCode(): Int {
            var result = previews.apiContentHashCode()
            result = 31 * result + payload.apiContentHashCode()
            return result
        }
    }

    @SerialName("many")
    @Serializable
    data class Many(
        val previews: List<Base64ByteArray>,
        @SerialName("data")
        val payload: List<Base64ByteArray>,
    ) : BinaryPayload() {
        override fun equals(other: Any?): Boolean {
            if (this === other) return true
            if (other !is Many) return false
            if (!previews.apiContentEquals(other.previews)) return false
            if (!payload.apiContentEquals(other.payload)) return false
            return true
        }

        override fun hashCode(): Int {
            var result = previews.apiContentHashCode()
            result = 31 * result + payload.apiContentHashCode()
            return result
        }
    }


    object Serializer : KSerializer<BinaryPayload> {
        override val descriptor: SerialDescriptor = buildClassSerialDescriptor("BinaryPayload")

        private fun JsonElement.withoutObjectType(): JsonObject =
            JsonObject(
                jsonObject.toMutableMap().apply {
                    remove("kind")
                    val alternatePayload = remove("extra")
                    if ("data" !in this && alternatePayload != null) {
                        put("data", alternatePayload)
                    }
                },
            )

        private fun JsonElement.withObjectType(objectType: String): JsonObject =
            JsonObject(
                jsonObject.toMutableMap().apply {
                    put("kind", JsonPrimitive(objectType))
                },
            )

        override fun deserialize(decoder: Decoder): BinaryPayload {
            val jsonDecoder = decoder as? JsonDecoder
                ?: throw SerializationException("BinaryPayload can only be decoded from JSON")
            val element = jsonDecoder.decodeJsonElement()
            val objectType = ((element as? JsonObject)?.get("kind") as? JsonPrimitive)?.takeIf { it.isString }?.content
                ?: throw SerializationException("BinaryPayload must be an object with a text discriminator")
            return when (objectType) {
                "one" -> jsonDecoder.json.decodeFromJsonElement(One.serializer(), element.withoutObjectType())
                "many" -> jsonDecoder.json.decodeFromJsonElement(Many.serializer(), element.withoutObjectType())
                else -> throw SerializationException("Unknown BinaryPayload discriminator: $objectType")
            }
        }

        override fun serialize(
            encoder: Encoder,
            value: BinaryPayload,
        ) {
            val jsonEncoder = encoder as? JsonEncoder
                ?: throw SerializationException("BinaryPayload can only be encoded to JSON")
            when (value) {
                is One -> jsonEncoder.encodeJsonElement(
                    jsonEncoder.json
                        .encodeToJsonElement(
                            One.serializer(),
                            value,
                        )
                        .withObjectType("one"),
                )
                is Many -> jsonEncoder.encodeJsonElement(
                    jsonEncoder.json
                        .encodeToJsonElement(
                            Many.serializer(),
                            value,
                        )
                        .withObjectType("many"),
                )
            }
        }
    }
}
