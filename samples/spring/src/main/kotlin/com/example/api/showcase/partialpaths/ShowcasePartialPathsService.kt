// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.partialpaths

import com.example.api.GeneratedResponse
import com.example.api.showcase.routes.models.RouteEcho
import org.springframework.context.annotation.Fallback
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface ShowcasePartialPathsService {
    suspend fun item(request: ShowcasePartialPathsItemRequest): GeneratedResponse<RouteEcho>

    suspend fun itemCancel(request: ShowcasePartialPathsItemCancelRequest): GeneratedResponse<RouteEcho>

    suspend fun `file`(request: ShowcasePartialPathsFileRequest): GeneratedResponse<RouteEcho>

    suspend fun price(request: ShowcasePartialPathsPriceRequest): GeneratedResponse<RouteEcho>

    suspend fun range(request: ShowcasePartialPathsRangeRequest): GeneratedResponse<RouteEcho>
}

@Fallback
@Service
class NotImplementedShowcasePartialPathsService : ShowcasePartialPathsService {
    override suspend fun item(request: ShowcasePartialPathsItemRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun itemCancel(request: ShowcasePartialPathsItemCancelRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun `file`(request: ShowcasePartialPathsFileRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun price(request: ShowcasePartialPathsPriceRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun range(request: ShowcasePartialPathsRangeRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
