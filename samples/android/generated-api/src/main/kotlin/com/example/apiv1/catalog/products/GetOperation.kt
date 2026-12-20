// Generated code. Do not edit.
package com.example.apiv1.catalog.products

import com.example.apiv1.ApiRequest
import com.example.apiv1.ApiRequestConvertible
import com.example.apiv1.ApiRequestPath
import com.example.apiv1.toApiPathSegment

object GetOperation {
    data class Request(
        val productId: String,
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
                "/api/v1/products/{product_id}"
                    .replace("{product_id}", productId.toApiPathSegment())
            return ApiRequestPath.Relative(path = path)
        }

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> = emptyMap()
    }
}
