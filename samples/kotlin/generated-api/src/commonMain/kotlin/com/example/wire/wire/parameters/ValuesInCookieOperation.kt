// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.parameters

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.toApiFormValue
import com.example.api.toCookieHeader
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("WireWireParametersValuesInCookieOperation")
object ValuesInCookieOperation {
    data class Request(
        val values: String,
        val cookies: String? = null,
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

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/wire/parameters/values_in_cookie")

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            val cookies = mutableMapOf<String, String>()
            cookies["values"] = this.values.toApiFormValue()
            this.cookies?.let { cookies["cookies"] = it.toApiFormValue() }
            cookies.toCookieHeader()?.let { values["Cookie"] = it }
            return values
        }
    }
}
