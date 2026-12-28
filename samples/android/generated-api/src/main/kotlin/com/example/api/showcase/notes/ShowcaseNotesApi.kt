// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.notes

import com.example.api.ApiOperationResult
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.apiBodySerializer
import com.example.api.showcase.notes.models.NotePair
import kotlinx.serialization.serializer

interface ShowcaseNotesApi {
    suspend fun echoNotes(
        body: NotePair,
    ): ApiOperationResult<NotePair>
}


class ShowcaseNotesApiService(
    private val client: RestClient,
) : ShowcaseNotesApi {
    override suspend fun echoNotes(
        body: NotePair,
    ): ApiOperationResult<NotePair> {
        val request = EchoNotesOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<NotePair>(typeName = "NotePair", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
