// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.transport

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.apiContentEquals
import com.example.api.apiContentHashCode
import com.example.api.toApiFormValue
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("ShowcaseTransportUploadImageOperation")
object UploadImageOperation {
    data class Request(
        val apiKey: String? = null,
        val contentType: String,
        val body: ByteArray,
    ) : ApiRequestConvertible {
        override fun equals(other: Any?): Boolean {
            if (this === other) return true
            if (other !is Request) return false
            if (apiKey != other.apiKey) return false
            if (contentType != other.contentType) return false
            if (!body.apiContentEquals(other.body)) return false
            return true
        }

        override fun hashCode(): Int {
            var result = (apiKey?.hashCode() ?: 0)
            result = 31 * result + contentType.hashCode()
            result = 31 * result + body.apiContentHashCode()
            return result
        }

        override fun toApiRequest(): ApiRequest =
            ApiRequest(
                method = "POST",
                path = requestPath(),
                queryParameters = queryParameters(),
                headers = headers(),
                body = body,
                bodyType = null,
                contentType = contentType,
                accept = "application/json",
            )

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/showcase/uploads/image")

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            this.apiKey?.takeIf { it.isNotBlank() }?.let { values["Authorization"] = it.toApiFormValue() }
            return values
        }
    }
}
