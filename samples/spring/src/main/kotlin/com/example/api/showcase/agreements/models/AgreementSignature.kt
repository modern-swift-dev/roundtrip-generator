// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.agreements.models

import kotlinx.serialization.EncodeDefault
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
@Serializable(with = AgreementSignature.Serializer::class)
@JsonClassDiscriminator("kind")
sealed class AgreementSignature {
    @SerialName("digital")
    @Serializable
    data class Digital(
        @EncodeDefault
        val legal: Boolean = true,
        val expired: Boolean? = null,
        @SerialName("clause")
        val payload: AgreementClause,
    ) : AgreementSignature() {
        init {
            require(legal != false) { "legal must be true" }
            require(expired != true) { "expired must be false" }
        }
    }

    @Serializable
    data class Garbage(
        val raw: JsonElement? = null,
    ) : AgreementSignature()


    object Serializer : KSerializer<AgreementSignature> {
        override val descriptor: SerialDescriptor = buildClassSerialDescriptor("AgreementSignature")

        private fun JsonElement.withoutObjectType(): JsonObject =
            JsonObject(
                jsonObject.toMutableMap().apply {
                    remove("kind")
                    val alternatePayload = remove("extra")
                    if ("clause" !in this && alternatePayload != null) {
                        put("clause", alternatePayload)
                    }
                },
            )

        private fun JsonElement.withObjectType(objectType: String): JsonObject =
            JsonObject(
                jsonObject.toMutableMap().apply {
                    put("kind", JsonPrimitive(objectType))
                },
            )

        override fun deserialize(decoder: Decoder): AgreementSignature {
            val jsonDecoder = decoder as? JsonDecoder
                ?: throw SerializationException("AgreementSignature can only be decoded from JSON")
            val element = jsonDecoder.decodeJsonElement()
            val objectType = ((element as? JsonObject)?.get("kind") as? JsonPrimitive)?.takeIf { it.isString }?.content
                ?: throw SerializationException("AgreementSignature must be an object with a text discriminator")
            return when (objectType) {
                "digital" -> jsonDecoder.json.decodeFromJsonElement(Digital.serializer(), element.withoutObjectType())
                else -> Garbage(element)
            }
        }

        override fun serialize(
            encoder: Encoder,
            value: AgreementSignature,
        ) {
            val jsonEncoder = encoder as? JsonEncoder
                ?: throw SerializationException("AgreementSignature can only be encoded to JSON")
            when (value) {
                is Digital -> jsonEncoder.encodeJsonElement(
                    jsonEncoder.json
                        .encodeToJsonElement(
                            Digital.serializer(),
                            value,
                        )
                        .withObjectType("digital"),
                )
                is Garbage -> jsonEncoder.encodeJsonElement(value.raw ?: JsonObject(emptyMap()))
            }
        }
    }
}
