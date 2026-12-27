// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.eventstreams

import com.example.api.GeneratedResponse
import com.example.api.StreamMessage
import kotlinx.coroutines.flow.Flow
import org.springframework.context.annotation.Fallback
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface ShowcaseEventStreamsService {
    suspend fun watchNotifications(request: ShowcaseEventStreamsWatchNotificationsRequest): GeneratedResponse<Flow<StreamMessage<ShowcaseEventStreamsWatchNotificationsEvent>>>

    suspend fun generateReport(request: ShowcaseEventStreamsGenerateReportRequest): GeneratedResponse<Flow<ShowcaseEventStreamsGenerateReportEvent>>
}

@Fallback
@Service
class NotImplementedShowcaseEventStreamsService : ShowcaseEventStreamsService {
    override suspend fun watchNotifications(request: ShowcaseEventStreamsWatchNotificationsRequest): GeneratedResponse<Flow<StreamMessage<ShowcaseEventStreamsWatchNotificationsEvent>>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun generateReport(request: ShowcaseEventStreamsGenerateReportRequest): GeneratedResponse<Flow<ShowcaseEventStreamsGenerateReportEvent>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
