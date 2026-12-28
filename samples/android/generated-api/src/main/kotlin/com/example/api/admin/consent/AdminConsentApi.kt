// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.admin.consent

import com.example.api.ApiOperationResult
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.admin.consent.models.Consent
import com.example.api.admin.consent.models.IdConsent
import com.example.api.admin.consent.models.IdentifiedConsent
import com.example.api.admin.consent.models.PatchedConsent
import com.example.api.apiBodySerializer
import com.example.api.toApiPathSegment
import kotlinx.serialization.serializer

interface AdminConsentApi {
    suspend fun create(
        body: Consent,
    ): ApiOperationResult<IdConsent>

    suspend fun patch(
        consentId: String,
        body: PatchedConsent,
    ): ApiOperationResult<IdConsent>

    suspend fun `get`(
        consentId: String,
    ): ApiOperationResult<IdentifiedConsent>
}


class AdminConsentApiService(
    private val client: RestClient,
) : AdminConsentApi {
    override suspend fun create(
        body: Consent,
    ): ApiOperationResult<IdConsent> {
        val request = CreateOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<IdConsent>(typeName = "IdConsent", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200, 201),
        )
    }

    override suspend fun patch(
        consentId: String,
        body: PatchedConsent,
    ): ApiOperationResult<IdConsent> {
        val request = PatchOperation.Request(consentId = consentId, body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<IdConsent>(typeName = "IdConsent", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun `get`(
        consentId: String,
    ): ApiOperationResult<IdentifiedConsent> {
        val request = GetOperation.Request(consentId = consentId)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<IdentifiedConsent>(typeName = "IdentifiedConsent", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
