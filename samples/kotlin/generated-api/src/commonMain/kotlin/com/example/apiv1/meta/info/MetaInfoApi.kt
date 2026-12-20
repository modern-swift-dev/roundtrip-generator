// Generated code. Do not edit.
package com.example.apiv1.meta.info

import com.example.apiv1.ApiOperationResult
import com.example.apiv1.ApiResponse
import com.example.apiv1.ApiResponseType
import com.example.apiv1.RestClient
import com.example.apiv1.meta.shared.ApiMeta
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines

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
            responseType = ApiResponseType<ApiMeta>(typeName = "ApiMeta", mimeType = "application/json"),
            validStatusCodes = setOf(200),
        )
    }
}
