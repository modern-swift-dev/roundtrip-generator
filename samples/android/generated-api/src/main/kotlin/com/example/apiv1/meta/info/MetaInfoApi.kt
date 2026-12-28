// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.apiv1.meta.info

import com.example.api.ApiOperationResult
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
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
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<ApiMeta>(typeName = "ApiMeta", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
