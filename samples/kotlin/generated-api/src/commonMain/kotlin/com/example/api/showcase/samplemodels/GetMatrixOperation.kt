// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.samplemodels

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.showcase.samplemodels.models.SampleScore
import com.example.api.showcase.shared.SampleVisibility
import com.example.api.toApiFormValue
import com.example.api.toApiPathSegment
import com.example.api.toCookieHeader
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("ShowcaseSampleModelsGetMatrixOperation")
object GetMatrixOperation {
    data class Request(
        val matrixId: String,
        val visible: Boolean = true,
        val visibility: SampleVisibility = SampleVisibility.fromValue("public"),
        val scores: List<SampleScore>? = listOf(SampleScore.fromValue(100L)),
        val traceId: String? = null,
        val sampleSession: String? = null,
        val apiKey: String? = null,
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
                "/showcase/matrix/{matrix_id}"
                    .replace("{matrix_id}", this.matrixId.toApiPathSegment())
            return ApiRequestPath.Relative(path = path)
        }

        private fun queryParameters(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            values["visible"] = this.visible.toApiFormValue()
            values["visibility"] = this.visibility.rawValue.toApiFormValue()
            this.scores?.let { values["scores"] = it.joinToString(",") { it.rawValue.toApiFormValue() } }
            return values
        }

        private fun headers(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            this.traceId?.let { values["X-Trace-Id"] = it.toApiFormValue() }
            this.apiKey?.takeIf { it.isNotBlank() }?.let { values["Authorization"] = it.toApiFormValue() }
            val cookies = mutableMapOf<String, String>()
            this.sampleSession?.let { cookies["sample_session"] = it.toApiFormValue() }
            cookies.toCookieHeader()?.let { values["Cookie"] = it }
            return values
        }
    }
}
