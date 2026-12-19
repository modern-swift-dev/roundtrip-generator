// Generated code. Do not edit.
package com.example.api.showcase.eventstreams

import com.example.api.showcase.samplemodels.models.EmailNotification
import com.example.api.showcase.samplemodels.models.NotificationEnvelope
import com.example.api.showcase.samplemodels.models.PushNotification
import com.example.api.showcase.shared.SampleVisibility
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

@Serializable
sealed interface ShowcaseEventStreamsWatchNotificationsEvent {
    @Serializable
    @SerialName("notification")
    data class Notification(
        val data: NotificationEnvelope,
    ) : ShowcaseEventStreamsWatchNotificationsEvent

    @Serializable
    @SerialName("heartbeat")
    data object Heartbeat : ShowcaseEventStreamsWatchNotificationsEvent
}
