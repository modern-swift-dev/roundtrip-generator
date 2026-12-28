// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.admin.role

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.toApiFormValue
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("AdminRoleListOperation")
object ListOperation {
    data class Request(
        val text: String? = null,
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

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/role")

        private fun queryParameters(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            this.text?.let { values["text"] = it.toApiFormValue() }
            return values
        }

        private fun headers(): Map<String, String> = emptyMap()
    }
}
