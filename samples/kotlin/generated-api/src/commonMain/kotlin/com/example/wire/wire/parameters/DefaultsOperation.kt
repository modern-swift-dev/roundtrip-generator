// Generated code. Do not edit. Generator: KotlinApiGenerator.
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
        val optional: ULong? = null,
        val optionalList: List<ULong>? = null,
        val defaulted: UInt = 4000000000u,
        val defaultedList: List<ULong> = listOf(1uL, 18446744073709551615uL),
        val defaultedInt: Long = 5000000000L,
        val defaultedInts: List<Long> = listOf(Long.MIN_VALUE, 9223372036854775807L),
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
            this.optional?.let { values["optional"] = it.toApiFormValue() }
            this.optionalList?.let { values["optional_list"] = it.toApiFormValue() }
            values["defaulted"] = this.defaulted.toApiFormValue()
            values["defaulted_list"] = this.defaultedList.toApiFormValue()
            values["defaulted_int"] = this.defaultedInt.toApiFormValue()
            values["defaulted_ints"] = this.defaultedInts.toApiFormValue()
            return values
        }

        private fun headers(): Map<String, String> = emptyMap()
    }
}
