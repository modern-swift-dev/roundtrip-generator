// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.eventstreams

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponseType
import com.example.api.ServerSentEvent
import com.example.api.ServerSentEventDataDecoder
import com.example.api.showcase.shared.EmailNotification
import com.example.api.showcase.shared.NotificationEnvelope
import com.example.api.showcase.shared.PushNotification
import com.example.api.showcase.shared.SampleVisibility
import com.example.api.toApiFormValue
import com.rickclephas.kmp.nativecoroutines.NativeCoroutinesIgnore
import kotlinx.serialization.serializer
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("ShowcaseEventStreamsWatchNotificationsOperation")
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
    }

    @NativeCoroutinesIgnore
    suspend fun decodeEvent(
        event: ServerSentEvent,
        decoder: ServerSentEventDataDecoder,
    ): Event? =
        when (event.event) {
            "notification" -> Event.Notification(decoder.decode(event.data, ApiResponseType<NotificationEnvelope>(typeName = "NotificationEnvelope", mimeType = "application/json", serializer = serializer())))
            "heartbeat" -> Event.Heartbeat
            else -> null
        }
}
