// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.parameters

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.showcase.shared.SampleVisibility
import com.example.api.toApiFormValue
import com.example.api.toApiPathSegment
import com.example.api.toCookieHeader
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("ShowcaseParametersEchoValuesOperation")
object EchoValuesOperation {
    data class Request(
        val pathNumbers: List<Long>,
        val count: Int,
        val signed: Int? = null,
        val unsigned: UInt? = null,
        val wide: ULong? = null,
        val whole: Long? = null,
        val flag: Boolean? = null,
        val visibility: SampleVisibility? = null,
        val text: String? = null,
        val filterName: String? = null,
        val numbers: List<Long>? = null,
        val unsignedNumbers: List<UInt>? = null,
        val texts: List<String>? = null,
        val defaulted: List<String>? = listOf("a", "b"),
        val headerNumber: Int? = null,
        val headerText: String? = null,
        val headerNumbers: List<Long>? = null,
        val headerTexts: List<String>? = null,
        val cookieNumber: Int? = null,
        val cookieNumbers: List<Long>? = null,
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
                "/showcase/parameters/values/{path_numbers}"
                    .replace("{path_numbers}", pathNumbers.toApiPathSegment())
            return ApiRequestPath.Relative(path = path)
        }

        private fun queryParameters(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            values["count"] = count.toApiFormValue()
            signed?.let { values["signed"] = it.toApiFormValue() }
            unsigned?.let { values["unsigned"] = it.toApiFormValue() }
            wide?.let { values["wide"] = it.toApiFormValue() }
            whole?.let { values["whole"] = it.toApiFormValue() }
            flag?.let { values["flag"] = it.toApiFormValue() }
            visibility?.let { values["visibility"] = it.rawValue.toApiFormValue() }
            text?.let { values["text"] = it.toApiFormValue() }
            filterName?.let { values["filter[name]"] = it.toApiFormValue() }
            numbers?.let { values["numbers"] = it.toApiFormValue() }
            unsignedNumbers?.let { values["unsigned_numbers"] = it.toApiFormValue() }
            texts?.let { values["texts"] = it.toApiFormValue() }
            defaulted?.let { values["defaulted"] = it.toApiFormValue() }
            return values
        }

        private fun headers(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            headerNumber?.let { values["X-Number"] = it.toApiFormValue() }
            headerText?.let { values["X-Text"] = it.toApiFormValue() }
            headerNumbers?.let { values["X-Numbers"] = it.toApiFormValue() }
            headerTexts?.let { values["X-Texts"] = it.toApiFormValue() }
            val cookies = mutableMapOf<String, String>()
            cookieNumber?.let { cookies["cookie_number"] = it.toApiFormValue() }
            cookieNumbers?.let { cookies["cookie_numbers"] = it.toApiFormValue() }
            cookies.toCookieHeader()?.let { values["Cookie"] = it }
            return values
        }
    }
}
