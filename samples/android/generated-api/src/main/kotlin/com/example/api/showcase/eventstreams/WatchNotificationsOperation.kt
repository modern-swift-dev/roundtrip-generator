// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.eventstreams

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiStreamEventType
import com.example.api.showcase.shared.EmailNotification
import com.example.api.showcase.shared.NotificationEnvelope
import com.example.api.showcase.shared.PushNotification
import com.example.api.showcase.shared.SampleVisibility
import com.example.api.toApiFormValue
import kotlinx.serialization.serializer

object WatchNotificationsOperation {
    data class Request(
        val channel: String? = null,
        val lastEventId: String? = null,
    ) : ApiRequestConvertible {
        override fun toApiRequest(): ApiRequest =
            ApiRequest(
                method = "GET",
                path = requestPath(),
                queryParameters = queryParameters(),
                headers = headers(),
                body = null,
                bodyType = null,
                contentType = null,
                accept = "text/event-stream",
            )

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/showcase/events/notifications")

        private fun queryParameters(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            channel?.let { values["channel"] = it.toApiFormValue() }
            return values
        }

        private fun headers(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            lastEventId?.takeIf { it.isNotEmpty() }?.let { values["Last-Event-ID"] = it }
            return values
        }
    }

    sealed interface Event {
        data class Notification(
            val data: NotificationEnvelope,
        ) : Event

        data object Heartbeat : Event

        companion object {
            internal val streamEvents: List<ApiStreamEventType<Event>> =
                listOf(
                    ApiStreamEventType.Data("notification", serializer<NotificationEnvelope>()) { Notification(it) },
                    ApiStreamEventType.Empty("heartbeat", Heartbeat),
                )
        }
    }
}
