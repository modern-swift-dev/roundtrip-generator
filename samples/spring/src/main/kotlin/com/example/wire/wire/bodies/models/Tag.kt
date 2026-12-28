// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.bodies.models

import com.example.wire.Identifiable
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
@Serializable(with = Tag.Serializer::class)
@JsonClassDiscriminator("kind")
sealed class Tag : Identifiable<String> {
    @SerialName("companion")
    @Serializable
    data class Companion_(
        override val id: String,
        @SerialName("value")
        val payload: Label,
    ) : Tag()

    @SerialName("serializer")
    @Serializable
    data class Serializer_(
        override val id: String,
        @SerialName("value")
        val payload: Label,
    ) : Tag()

    @Serializable
    data class Garbage(
        val raw: JsonElement? = null,
    ) : Tag() {
        override val id: String get() = "__garbage__"
    }


    object Serializer : KSerializer<Tag> {
        override val descriptor: SerialDescriptor = buildClassSerialDescriptor("Tag")

        private fun JsonElement.withoutObjectType(): JsonObject =
            JsonObject(
                jsonObject.toMutableMap().apply {
                    remove("kind")
                    val alternatePayload = remove("extra")
                    if ("value" !in this && alternatePayload != null) {
                        put("value", alternatePayload)
                    }
                },
            )

        private fun JsonElement.withObjectType(objectType: String): JsonObject =
            JsonObject(
                jsonObject.toMutableMap().apply {
                    put("kind", JsonPrimitive(objectType))
                },
            )

        override fun deserialize(decoder: Decoder): Tag {
            val jsonDecoder = decoder as? JsonDecoder
                ?: throw SerializationException("Tag can only be decoded from JSON")
            val element = jsonDecoder.decodeJsonElement()
            val objectType = ((element as? JsonObject)?.get("kind") as? JsonPrimitive)?.takeIf { it.isString }?.content
                ?: throw SerializationException("Tag must be an object with a text discriminator")
            return when (objectType) {
                "companion" -> jsonDecoder.json.decodeFromJsonElement(Companion_.serializer(), element.withoutObjectType())
                "serializer" -> jsonDecoder.json.decodeFromJsonElement(Serializer_.serializer(), element.withoutObjectType())
                else -> Garbage(element)
            }
        }

        override fun serialize(
            encoder: Encoder,
            value: Tag,
        ) {
            val jsonEncoder = encoder as? JsonEncoder
                ?: throw SerializationException("Tag can only be encoded to JSON")
            when (value) {
                is Companion_ -> jsonEncoder.encodeJsonElement(
                    jsonEncoder.json
                        .encodeToJsonElement(
                            Companion_.serializer(),
                            value,
                        )
                        .withObjectType("companion"),
                )
                is Serializer_ -> jsonEncoder.encodeJsonElement(
                    jsonEncoder.json
                        .encodeToJsonElement(
                            Serializer_.serializer(),
                            value,
                        )
                        .withObjectType("serializer"),
                )
                is Garbage -> jsonEncoder.encodeJsonElement(value.raw ?: JsonObject(emptyMap()))
            }
        }
    }
}
