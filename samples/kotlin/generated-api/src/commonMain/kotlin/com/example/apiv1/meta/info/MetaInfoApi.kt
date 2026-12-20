// Generated code. Do not edit.
package com.example.apiv1.meta.info

import com.example.api.ApiOperationResult
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.apiv1.meta.shared.ApiMeta
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.serialization.serializer

interface MetaInfoApi {
    @NativeCoroutines
    suspend fun `get`(request: GetOperation.Request): ApiOperationResult<ApiMeta>
}


class MetaInfoApiService(
    private val client: RestClient,
) : MetaInfoApi {
    override suspend fun `get`(request: GetOperation.Request): ApiOperationResult<ApiMeta> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<ApiMeta>(typeName = "ApiMeta", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
