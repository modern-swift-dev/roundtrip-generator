// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.parameters

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.toApiFormValue
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("WireWireParametersValuesInQueryOperation")
object ValuesInQueryOperation {
    data class Request(
        val values: String,
        val cookies: List<String>? = null,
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

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/wire/parameters/values_in_query")

        private fun queryParameters(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            values["values"] = this.values.toApiFormValue()
            this.cookies?.let { values["cookies"] = it.toApiFormValue() }
            return values
        }

        private fun headers(): Map<String, String> = emptyMap()
    }
}
