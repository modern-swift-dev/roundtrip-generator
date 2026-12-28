// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.notes.models

import kotlinx.serialization.ExperimentalSerializationApi
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonClassDiscriminator

// Generated code. Modify at your own risk.
@OptIn(ExperimentalSerializationApi::class)
@Serializable
@JsonClassDiscriminator("kind")
sealed class SameNote {
    @SerialName("text")
    @Serializable
    data class Text(
        val author: String,
        @SerialName("data")
        val payload: NoteText,
    ) : SameNote()

}
