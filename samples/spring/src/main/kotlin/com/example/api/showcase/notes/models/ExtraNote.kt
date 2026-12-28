// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.notes.models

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
@Serializable(with = ExtraNote.Serializer::class)
@JsonClassDiscriminator("kind")
sealed class ExtraNote {
    @SerialName("text")
    @Serializable
    data class Text(
        @SerialName("extra")
        val payload: NoteText,
    ) : ExtraNote()

    @Serializable
    data class Garbage(
        val raw: JsonElement? = null,
    ) : ExtraNote()


    object Serializer : KSerializer<ExtraNote> {
        override val descriptor: SerialDescriptor = buildClassSerialDescriptor("ExtraNote")

        private fun JsonElement.withoutObjectType(): JsonObject =
            JsonObject(
                jsonObject.toMutableMap().apply {
                    remove("kind")
                    val alternatePayload = remove("extra")
                    if ("extra" !in this && alternatePayload != null) {
                        put("extra", alternatePayload)
                    }
                },
            )

        private fun JsonElement.withObjectType(objectType: String): JsonObject =
            JsonObject(
                jsonObject.toMutableMap().apply {
                    put("kind", JsonPrimitive(objectType))
                },
            )

        override fun deserialize(decoder: Decoder): ExtraNote {
            val jsonDecoder = decoder as? JsonDecoder
                ?: throw SerializationException("ExtraNote can only be decoded from JSON")
            val element = jsonDecoder.decodeJsonElement()
            val objectType = ((element as? JsonObject)?.get("kind") as? JsonPrimitive)?.takeIf { it.isString }?.content
                ?: throw SerializationException("ExtraNote must be an object with a text discriminator")
            return when (objectType) {
                "text" -> jsonDecoder.json.decodeFromJsonElement(Text.serializer(), element.withoutObjectType())
                else -> Garbage(element)
            }
        }

        override fun serialize(
            encoder: Encoder,
            value: ExtraNote,
        ) {
            val jsonEncoder = encoder as? JsonEncoder
                ?: throw SerializationException("ExtraNote can only be encoded to JSON")
            when (value) {
                is Text -> jsonEncoder.encodeJsonElement(
                    jsonEncoder.json
                        .encodeToJsonElement(
                            Text.serializer(),
                            value,
                        )
                        .withObjectType("text"),
                )
                is Garbage -> jsonEncoder.encodeJsonElement(value.raw ?: JsonObject(emptyMap()))
            }
        }
    }
}
