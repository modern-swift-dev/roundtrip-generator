// Generated code. Do not edit.
package com.example.apiv1.meta.info

import com.example.apiv1.ApiRequest
import com.example.apiv1.ApiRequestConvertible
import com.example.apiv1.ApiRequestPath

object GetOperation {
    class Request : ApiRequestConvertible {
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

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/api/meta")

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> = emptyMap()
    }
}
