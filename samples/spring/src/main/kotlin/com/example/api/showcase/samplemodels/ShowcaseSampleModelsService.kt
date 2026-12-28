// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.samplemodels

import com.example.api.GeneratedResponse
import com.example.api.showcase.samplemodels.models.PrimitiveMatrix
import com.example.api.showcase.shared.NotificationEnvelope
import org.springframework.context.annotation.Fallback
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface ShowcaseSampleModelsService {
    suspend fun getMatrix(request: ShowcaseSampleModelsGetMatrixRequest): GeneratedResponse<PrimitiveMatrix>

    suspend fun createNotification(request: ShowcaseSampleModelsCreateNotificationRequest): GeneratedResponse<NotificationEnvelope>
}

@Fallback
@Service
class NotImplementedShowcaseSampleModelsService : ShowcaseSampleModelsService {
    override suspend fun getMatrix(request: ShowcaseSampleModelsGetMatrixRequest): GeneratedResponse<PrimitiveMatrix> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun createNotification(request: ShowcaseSampleModelsCreateNotificationRequest): GeneratedResponse<NotificationEnvelope> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
