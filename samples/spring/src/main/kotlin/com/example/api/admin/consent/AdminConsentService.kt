// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.admin.consent

import com.example.api.GeneratedResponse
import com.example.api.admin.consent.models.IdConsent
import com.example.api.admin.consent.models.IdentifiedConsent
import org.springframework.context.annotation.Fallback
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface AdminConsentService {
    suspend fun create(request: AdminConsentCreateRequest): GeneratedResponse<IdConsent>

    suspend fun patch(request: AdminConsentPatchRequest): GeneratedResponse<IdConsent>

    suspend fun `get`(request: AdminConsentGetRequest): GeneratedResponse<IdentifiedConsent>
}

@Fallback
@Service
class NotImplementedAdminConsentService : AdminConsentService {
    override suspend fun create(request: AdminConsentCreateRequest): GeneratedResponse<IdConsent> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun patch(request: AdminConsentPatchRequest): GeneratedResponse<IdConsent> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun `get`(request: AdminConsentGetRequest): GeneratedResponse<IdentifiedConsent> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
