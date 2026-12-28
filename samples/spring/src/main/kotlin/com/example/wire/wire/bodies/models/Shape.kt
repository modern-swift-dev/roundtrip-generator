// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.bodies.models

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
@Serializable(with = Shape.Serializer::class)
@JsonClassDiscriminator("kind")
sealed class Shape {
    @SerialName("circle")
    @Serializable
    data class Circle(
        @SerialName("size")
        val payload: CircleSize,
    ) : Shape()


    object Serializer : KSerializer<Shape> {
        override val descriptor: SerialDescriptor = buildClassSerialDescriptor("Shape")

        private fun JsonElement.withoutObjectType(): JsonObject =
            JsonObject(
                jsonObject.toMutableMap().apply {
                    remove("kind")
                    val alternatePayload = remove("extra")
                    if ("size" !in this && alternatePayload != null) {
                        put("size", alternatePayload)
                    }
                },
            )

        private fun JsonElement.withObjectType(objectType: String): JsonObject =
            JsonObject(
                jsonObject.toMutableMap().apply {
                    put("kind", JsonPrimitive(objectType))
                },
            )

        override fun deserialize(decoder: Decoder): Shape {
            val jsonDecoder = decoder as? JsonDecoder
                ?: throw SerializationException("Shape can only be decoded from JSON")
            val element = jsonDecoder.decodeJsonElement()
            val objectType = ((element as? JsonObject)?.get("kind") as? JsonPrimitive)?.takeIf { it.isString }?.content
                ?: throw SerializationException("Shape must be an object with a text discriminator")
            return when (objectType) {
                "circle" -> jsonDecoder.json.decodeFromJsonElement(Circle.serializer(), element.withoutObjectType())
                else -> throw SerializationException("Unknown Shape discriminator: $objectType")
            }
        }

        override fun serialize(
            encoder: Encoder,
            value: Shape,
        ) {
            val jsonEncoder = encoder as? JsonEncoder
                ?: throw SerializationException("Shape can only be encoded to JSON")
            when (value) {
                is Circle -> jsonEncoder.encodeJsonElement(
                    jsonEncoder.json
                        .encodeToJsonElement(
                            Circle.serializer(),
                            value,
                        )
                        .withObjectType("circle"),
                )
            }
        }
    }
}
