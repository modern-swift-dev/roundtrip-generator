// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.eventstreams

import com.example.api.GeneratedStreamEvent
import com.example.api.GeneratedWireEvent
import com.example.api.showcase.shared.EmailNotification
import com.example.api.showcase.shared.NotificationEnvelope
import com.example.api.showcase.shared.PushNotification
import com.example.api.showcase.shared.SampleVisibility
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import kotlinx.serialization.serializer

@Serializable
sealed interface ShowcaseEventStreamsWatchNotificationsEvent : GeneratedStreamEvent {
    @Serializable
    @SerialName("notification")
    data class Notification(
        val data: NotificationEnvelope,
    ) : ShowcaseEventStreamsWatchNotificationsEvent

    @Serializable
    @SerialName("heartbeat")
    data object Heartbeat : ShowcaseEventStreamsWatchNotificationsEvent

    override fun toWireEvent(json: Json): GeneratedWireEvent =
        when (this) {
            is Notification -> GeneratedWireEvent("notification", json.encodeToJsonElement(serializer<NotificationEnvelope>(), data))
            is Heartbeat -> GeneratedWireEvent("heartbeat")
        }
}
