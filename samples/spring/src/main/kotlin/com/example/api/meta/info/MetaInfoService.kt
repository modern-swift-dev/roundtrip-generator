// Generated code. Do not edit.
package com.example.api.meta.info

import com.example.api.GeneratedResponse
import com.example.api.meta.shared.ApiMeta
import org.springframework.boot.autoconfigure.condition.ConditionalOnMissingBean
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface MetaInfoService {
    suspend fun `get`(request: MetaInfoGetRequest): GeneratedResponse<ApiMeta>
}

@ConditionalOnMissingBean(MetaInfoService::class)
@Service
class NotImplementedMetaInfoService : MetaInfoService {
    override suspend fun `get`(request: MetaInfoGetRequest): GeneratedResponse<ApiMeta> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
