// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.wire.wire.parameters

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.toApiFormValue
import com.example.api.toCookieHeader

object ValuesInOptionalHeaderOperation {
    data class Request(
        val values: String? = null,
        val cookies: String,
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

        private fun requestPath(): ApiRequestPath =
            ApiRequestPath.Relative(
                path = "/wire/parameters/values_in_optional_header",
            )

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            this.values?.let { values["X-values"] = it.toApiFormValue() }
            val cookies = mutableMapOf<String, String>()
            cookies["cookies"] = this.cookies.toApiFormValue()
            cookies.toCookieHeader()?.let { values["Cookie"] = it }
            return values
        }
    }
}
