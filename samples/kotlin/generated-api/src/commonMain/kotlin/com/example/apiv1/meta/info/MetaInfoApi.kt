// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.apiv1.meta.info

import com.example.api.ApiOperationResult
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.apiv1.meta.shared.ApiMeta
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.serialization.serializer
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("V1MetaInfoApi")
interface MetaInfoApi {
    @NativeCoroutines
    suspend fun `get`(request: GetOperation.Request): ApiOperationResult<ApiMeta>
}


@ObjCName("V1MetaInfoApiService")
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
