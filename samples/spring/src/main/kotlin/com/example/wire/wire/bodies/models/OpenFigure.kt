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
import com.example.wire.wire.bodies.models.Circle as ModelsCircle
import com.example.wire.wire.bodies.models.Square as ModelsSquare
import kotlin.String as KotlinString

// Generated code. Modify at your own risk.
@OptIn(ExperimentalSerializationApi::class)
@Serializable(with = OpenFigure.Serializer::class)
@JsonClassDiscriminator("kind")
sealed class OpenFigure {
    @SerialName("circle")
    @Serializable
    data class Circle(
        @SerialName("value")
        val payload: ModelsCircle,
    ) : OpenFigure()

    @SerialName("box")
    @Serializable
    data class Box(
        @SerialName("value")
        val payload: ModelsSquare,
    ) : OpenFigure()

    @SerialName("square")
    @Serializable
    data class Square(
        @SerialName("value")
        val payload: List<ModelsCircle>,
    ) : OpenFigure()

    @SerialName("string")
    @Serializable
    data class String(
        @SerialName("value")
        val payload: KotlinString,
    ) : OpenFigure()

    @Serializable
    data class Garbage(
        val raw: JsonElement? = null,
    ) : OpenFigure()


    object Serializer : KSerializer<OpenFigure> {
        override val descriptor: SerialDescriptor = buildClassSerialDescriptor("OpenFigure")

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

        private fun JsonElement.withObjectType(objectType: KotlinString): JsonObject =
            JsonObject(
                jsonObject.toMutableMap().apply {
                    put("kind", JsonPrimitive(objectType))
                },
            )

        override fun deserialize(decoder: Decoder): OpenFigure {
            val jsonDecoder = decoder as? JsonDecoder
                ?: throw SerializationException("OpenFigure can only be decoded from JSON")
            val element = jsonDecoder.decodeJsonElement()
            val objectType = ((element as? JsonObject)?.get("kind") as? JsonPrimitive)?.takeIf { it.isString }?.content
                ?: throw SerializationException("OpenFigure must be an object with a text discriminator")
            return when (objectType) {
                "circle" -> jsonDecoder.json.decodeFromJsonElement(Circle.serializer(), element.withoutObjectType())
                "box" -> jsonDecoder.json.decodeFromJsonElement(Box.serializer(), element.withoutObjectType())
                "square" -> jsonDecoder.json.decodeFromJsonElement(Square.serializer(), element.withoutObjectType())
                "string" -> jsonDecoder.json.decodeFromJsonElement(String.serializer(), element.withoutObjectType())
                else -> Garbage(element)
            }
        }

        override fun serialize(
            encoder: Encoder,
            value: OpenFigure,
        ) {
            val jsonEncoder = encoder as? JsonEncoder
                ?: throw SerializationException("OpenFigure can only be encoded to JSON")
            when (value) {
                is Circle -> jsonEncoder.encodeJsonElement(
                    jsonEncoder.json
                        .encodeToJsonElement(
                            Circle.serializer(),
                            value,
                        )
                        .withObjectType("circle"),
                )
                is Box -> jsonEncoder.encodeJsonElement(
                    jsonEncoder.json
                        .encodeToJsonElement(
                            Box.serializer(),
                            value,
                        )
                        .withObjectType("box"),
                )
                is Square -> jsonEncoder.encodeJsonElement(
                    jsonEncoder.json
                        .encodeToJsonElement(
                            Square.serializer(),
                            value,
                        )
                        .withObjectType("square"),
                )
                is String -> jsonEncoder.encodeJsonElement(
                    jsonEncoder.json
                        .encodeToJsonElement(
                            String.serializer(),
                            value,
                        )
                        .withObjectType("string"),
                )
                is Garbage -> jsonEncoder.encodeJsonElement(value.raw ?: JsonObject(emptyMap()))
            }
        }
    }
}
