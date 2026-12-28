// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.parameters

import com.example.api.GeneratedStreamEvent
import com.example.api.GeneratedWireEvent
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import kotlinx.serialization.serializer

@Serializable
sealed interface ShowcaseParametersEchoNamesEvent : GeneratedStreamEvent {
    @Serializable
    @SerialName("names")
    data class Names(
        val data: List<String>,
    ) : ShowcaseParametersEchoNamesEvent

    override fun toWireEvent(json: Json): GeneratedWireEvent =
        when (this) {
            is Names -> GeneratedWireEvent("names", json.encodeToJsonElement(serializer<List<String>>(), data))
        }
}
