// Generated code. Do not edit. Generator: KotlinApiGenerator.
package com.example.api.admin.consent

import com.example.api.ApiOperationResult
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.admin.consent.models.IdConsent
import com.example.api.admin.consent.models.IdentifiedConsent
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.serialization.serializer

interface AdminConsentApi {
    @NativeCoroutines
    suspend fun create(request: CreateOperation.Request): ApiOperationResult<IdConsent>

    @NativeCoroutines
    suspend fun patch(request: PatchOperation.Request): ApiOperationResult<IdConsent>

    @NativeCoroutines
    suspend fun `get`(request: GetOperation.Request): ApiOperationResult<IdentifiedConsent>
}


class AdminConsentApiService(
    private val client: RestClient,
) : AdminConsentApi {
    override suspend fun create(request: CreateOperation.Request): ApiOperationResult<IdConsent> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<IdConsent>(typeName = "IdConsent", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200, 201),
        )
    }

    override suspend fun patch(request: PatchOperation.Request): ApiOperationResult<IdConsent> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<IdConsent>(typeName = "IdConsent", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun `get`(request: GetOperation.Request): ApiOperationResult<IdentifiedConsent> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<IdentifiedConsent>(typeName = "IdentifiedConsent", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
