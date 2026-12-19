// Generated code. Do not edit.
package com.example.api.showcase.eventstreams

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponseType
import com.example.api.ServerSentEvent
import com.example.api.ServerSentEventDataDecoder
import com.example.api.showcase.samplemodels.models.EmailNotification
import com.example.api.showcase.samplemodels.models.NotificationEnvelope
import com.example.api.showcase.samplemodels.models.PushNotification
import com.example.api.showcase.shared.SampleVisibility
import com.example.api.toApiFormValue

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
            lastEventId?.let { values["Last-Event-ID"] = it }
            return values
        }
    }

    suspend fun decodeEvent(
        event: ServerSentEvent,
        decoder: ServerSentEventDataDecoder,
    ): WatchNotificationsEvent? =
        when (event.event) {
            "notification" -> WatchNotificationsEvent.Notification(decoder.decode(event.data, ApiResponseType<NotificationEnvelope>(typeName = "NotificationEnvelope", mimeType = "application/json")))
            "heartbeat" -> WatchNotificationsEvent.Heartbeat
            else -> null
        }
}

sealed interface WatchNotificationsEvent {
    data class Notification(
        val data: NotificationEnvelope,
    ) : WatchNotificationsEvent

    data object Heartbeat : WatchNotificationsEvent
}
