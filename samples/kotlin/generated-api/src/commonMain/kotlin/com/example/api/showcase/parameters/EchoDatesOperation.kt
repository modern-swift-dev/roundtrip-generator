// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.parameters

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.toApiFormValue
import com.example.api.toApiPathSegment
import com.example.api.toCookieHeader
import kotlinx.datetime.LocalDate
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName
import kotlin.time.Instant

@ObjCName("ShowcaseParametersEchoDatesOperation")
object EchoDatesOperation {
    data class Request(
        val pathDay: LocalDate,
        val pathInstant: Instant,
        val queryDay: LocalDate,
        val queryInstant: Instant? = null,
        val headerDay: LocalDate? = null,
        val headerInstant: Instant,
        val cookieDay: LocalDate,
        val cookieInstant: Instant? = null,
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
                "/showcase/parameters/dates/{path_day}/{path_instant}"
                    .replace("{path_day}", this.pathDay.toApiPathSegment())
                    .replace("{path_instant}", this.pathInstant.toApiPathSegment())
            return ApiRequestPath.Relative(path = path)
        }

        private fun queryParameters(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            values["query_day"] = this.queryDay.toApiFormValue()
            this.queryInstant?.let { values["query_instant"] = it.toApiFormValue() }
            return values
        }

        private fun headers(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            this.headerDay?.let { values["X-Day"] = it.toApiFormValue() }
            values["X-Instant"] = this.headerInstant.toApiFormValue()
            val cookies = mutableMapOf<String, String>()
            cookies["cookie_day"] = this.cookieDay.toApiFormValue()
            this.cookieInstant?.let { cookies["cookie_instant"] = it.toApiFormValue() }
            cookies.toCookieHeader()?.let { values["Cookie"] = it }
            return values
        }
    }
}
