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
                    .replace("{path_numbers}", this.pathNumbers.toApiPathSegment())
            return ApiRequestPath.Relative(path = path)
        }

        private fun queryParameters(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            values["count"] = this.count.toApiFormValue()
            this.signed?.let { values["signed"] = it.toApiFormValue() }
            this.unsigned?.let { values["unsigned"] = it.toApiFormValue() }
            this.wide?.let { values["wide"] = it.toApiFormValue() }
            this.whole?.let { values["whole"] = it.toApiFormValue() }
            this.flag?.let { values["flag"] = it.toApiFormValue() }
            this.visibility?.let { values["visibility"] = it.rawValue.toApiFormValue() }
            this.text?.let { values["text"] = it.toApiFormValue() }
            this.filterName?.let { values["filter[name]"] = it.toApiFormValue() }
            this.numbers?.let { values["numbers"] = it.toApiFormValue() }
            this.unsignedNumbers?.let { values["unsigned_numbers"] = it.toApiFormValue() }
            this.texts?.let { values["texts"] = it.toApiFormValue() }
            this.defaulted?.let { values["defaulted"] = it.toApiFormValue() }
            return values
        }

        private fun headers(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            this.headerNumber?.let { values["X-Number"] = it.toApiFormValue() }
            this.headerText?.let { values["X-Text"] = it.toApiFormValue() }
            this.headerNumbers?.let { values["X-Numbers"] = it.toApiFormValue() }
            this.headerTexts?.let { values["X-Texts"] = it.toApiFormValue() }
            val cookies = mutableMapOf<String, String>()
            this.cookieNumber?.let { cookies["cookie_number"] = it.toApiFormValue() }
            this.cookieNumbers?.let { cookies["cookie_numbers"] = it.toApiFormValue() }
            cookies.toCookieHeader()?.let { values["Cookie"] = it }
            return values
        }
    }
}
