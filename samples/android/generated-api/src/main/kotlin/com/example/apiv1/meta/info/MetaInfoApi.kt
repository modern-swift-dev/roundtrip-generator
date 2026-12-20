// Generated code. Do not edit.
package com.example.apiv1.meta.info

import com.example.apiv1.ApiOperationResult
import com.example.apiv1.ApiRequest
import com.example.apiv1.ApiRequestConvertible
import com.example.apiv1.ApiRequestPath
import com.example.apiv1.ApiResponse
import com.example.apiv1.ApiResponseType
import com.example.apiv1.RestClient
import com.example.apiv1.meta.shared.ApiMeta
import kotlinx.serialization.serializer

interface MetaInfoApi {
    suspend fun `get`(

    ): ApiOperationResult<ApiMeta>
}


class MetaInfoApiService(
    private val client: RestClient,
) : MetaInfoApi {
    override suspend fun `get`(

    ): ApiOperationResult<ApiMeta> {
        val request = GetOperation.Request()
        return client.execute(
            request = request,
            responseType = ApiResponseType<ApiMeta>(typeName = "ApiMeta", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
