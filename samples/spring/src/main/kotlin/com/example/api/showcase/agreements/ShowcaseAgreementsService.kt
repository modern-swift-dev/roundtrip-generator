// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.agreements

import com.example.api.GeneratedResponse
import com.example.api.showcase.agreements.models.Agreement
import org.springframework.context.annotation.Fallback
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface ShowcaseAgreementsService {
    suspend fun createAgreement(request: ShowcaseAgreementsCreateAgreementRequest): GeneratedResponse<Agreement>

    suspend fun replaceAgreements(request: ShowcaseAgreementsReplaceAgreementsRequest): GeneratedResponse<List<Agreement>>
}

@Fallback
@Service
class NotImplementedShowcaseAgreementsService : ShowcaseAgreementsService {
    override suspend fun createAgreement(request: ShowcaseAgreementsCreateAgreementRequest): GeneratedResponse<Agreement> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun replaceAgreements(request: ShowcaseAgreementsReplaceAgreementsRequest): GeneratedResponse<List<Agreement>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
