// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.agreements

import com.example.api.ApiOperationResult
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.apiBodySerializer
import com.example.api.showcase.agreements.models.Agreement
import kotlinx.serialization.serializer

interface ShowcaseAgreementsApi {
    suspend fun createAgreement(
        body: Agreement,
    ): ApiOperationResult<Agreement>

    suspend fun replaceAgreements(
        body: List<Agreement>,
    ): ApiOperationResult<List<Agreement>>
}


class ShowcaseAgreementsApiService(
    private val client: RestClient,
) : ShowcaseAgreementsApi {
    override suspend fun createAgreement(
        body: Agreement,
    ): ApiOperationResult<Agreement> {
        val request = CreateAgreementOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Agreement>(typeName = "Agreement", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun replaceAgreements(
        body: List<Agreement>,
    ): ApiOperationResult<List<Agreement>> {
        val request = ReplaceAgreementsOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<List<Agreement>>(typeName = "List<Agreement>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
