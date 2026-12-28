// Generated code. Do not edit. Generator: KotlinApiGenerator.
package com.example.api.showcase.notes

import com.example.api.ApiOperationResult
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.showcase.notes.models.NotePair
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.serialization.serializer

interface ShowcaseNotesApi {
    @NativeCoroutines
    suspend fun echoNotes(request: EchoNotesOperation.Request): ApiOperationResult<NotePair>
}


class ShowcaseNotesApiService(
    private val client: RestClient,
) : ShowcaseNotesApi {
    override suspend fun echoNotes(request: EchoNotesOperation.Request): ApiOperationResult<NotePair> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<NotePair>(typeName = "NotePair", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
