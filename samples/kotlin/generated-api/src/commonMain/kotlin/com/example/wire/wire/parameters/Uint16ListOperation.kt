// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.parameters

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.toApiFormValue
import com.example.api.toApiPathSegment
import com.example.api.toCookieHeader
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("WireWireParametersUint16ListOperation")
object Uint16ListOperation {
    data class Request(
        val inPath: List<UShort>,
        val inQuery: List<UShort>,
        val xInHeader: List<UShort>,
        val inCookie: List<UShort>,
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
                "/wire/parameters/uint16_list/{in_path}"
                    .replace("{in_path}", this.inPath.toApiPathSegment())
            return ApiRequestPath.Relative(path = path)
        }

        private fun queryParameters(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            values["in_query"] = this.inQuery.toApiFormValue()
            return values
        }

        private fun headers(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            values["X-In-Header"] = this.xInHeader.toApiFormValue()
            val cookies = mutableMapOf<String, String>()
            cookies["in_cookie"] = this.inCookie.toApiFormValue()
            cookies.toCookieHeader()?.let { values["Cookie"] = it }
            return values
        }
    }
}
