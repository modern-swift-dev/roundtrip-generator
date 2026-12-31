// Generated code. Do not edit. Generator: KotlinApiGenerator.
package com.example.api.showcase.agreements

import com.example.api.ApiOperationResult
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.showcase.agreements.models.Agreement
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.serialization.serializer

interface ShowcaseAgreementsApi {
    @NativeCoroutines
    suspend fun createAgreement(request: CreateAgreementOperation.Request): ApiOperationResult<Agreement>

    @NativeCoroutines
    suspend fun replaceAgreements(request: ReplaceAgreementsOperation.Request): ApiOperationResult<List<Agreement>>
}


class ShowcaseAgreementsApiService(
    private val client: RestClient,
) : ShowcaseAgreementsApi {
    override suspend fun createAgreement(request: CreateAgreementOperation.Request): ApiOperationResult<Agreement> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Agreement>(typeName = "Agreement", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun replaceAgreements(request: ReplaceAgreementsOperation.Request): ApiOperationResult<List<Agreement>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<Agreement>>(typeName = "List<Agreement>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
