// Generated code. Do not edit.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.parameters

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.toApiFormValue
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("WireWireParametersDefaultsOperation")
object DefaultsOperation {
    data class Request(
        val optional: UInt? = null,
        val optionalList: List<ULong>? = null,
        val defaulted: UInt = 4000000000u,
        val defaultedList: List<ULong> = listOf(1uL, 18446744073709551615uL),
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

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/wire/parameters/defaults")

        private fun queryParameters(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            optional?.let { values["optional"] = it.toApiFormValue() }
            optionalList?.takeIf { it.isNotEmpty() }?.let {
                values["optional_list"] = it.toApiFormValue()
            }
            values["defaulted"] = defaulted.toApiFormValue()
            values["defaulted_list"] = defaultedList.toApiFormValue()
            return values
        }

        private fun headers(): Map<String, String> = emptyMap()
    }
}
