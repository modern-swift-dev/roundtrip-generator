// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.routes

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.toApiPathSegment
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("ShowcaseRoutesGetPostOperation")
object GetPostOperation {
    data class Request(
        val owner: String,
        val id: String,
    ) : ApiRequestConvertible {
        override fun toApiRequest(): ApiRequest =
            ApiRequest(
                method = "GET",
                path = requestPath(),
                queryParameters = queryParameters(),
                headers = headers(),
                body = null,
                bodyType = null,
                contentType = null,
                accept = "application/json",
            )

        private fun requestPath(): ApiRequestPath {
            val path =
                "/showcase/routes/users/{owner}/posts/{id}"
                    .replace("{owner}", this.owner.toApiPathSegment())
                    .replace("{id}", this.id.toApiPathSegment())
            return ApiRequestPath.Relative(path = path)
        }

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> = emptyMap()
    }
}
