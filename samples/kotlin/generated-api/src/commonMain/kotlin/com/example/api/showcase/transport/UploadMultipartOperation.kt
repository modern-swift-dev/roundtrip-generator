// Generated code. Do not edit.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.transport

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.MultipartBody
import com.example.api.toApiFormValue
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("ShowcaseTransportUploadMultipartOperation")
object UploadMultipartOperation {
    data class Request(
        val compress: Boolean? = false,
        val apiKey: String? = null,
        val body: MultipartBody = MultipartBody(),
    ) : ApiRequestConvertible {
        fun withFile(part: MultipartBody.Part): Request =
            copy(body = body.copy(parts = body.parts + ("file" to part), additionalParts = body.additionalParts.filterNot { it.first == "file" }))
        fun appendFile(part: MultipartBody.Part): Request =
            if (body.parts.containsKey("file")) copy(body = body.copy(additionalParts = body.additionalParts + ("file" to part))) else withFile(part)

        fun withMetadata(part: MultipartBody.Part): Request =
            copy(body = body.copy(parts = body.parts + ("metadata" to part), additionalParts = body.additionalParts.filterNot { it.first == "metadata" }))
        fun appendMetadata(part: MultipartBody.Part): Request =
            if (body.parts.containsKey("metadata")) copy(body = body.copy(additionalParts = body.additionalParts + ("metadata" to part))) else withMetadata(part)

        fun withAttachments(part: MultipartBody.Part): Request =
            copy(body = body.copy(parts = body.parts + ("attachments" to part), additionalParts = body.additionalParts.filterNot { it.first == "attachments" }))
        fun appendAttachments(part: MultipartBody.Part): Request =
            if (body.parts.containsKey("attachments")) copy(body = body.copy(additionalParts = body.additionalParts + ("attachments" to part))) else withAttachments(part)

        override fun toApiRequest(): ApiRequest =
            ApiRequest(
                method = "POST",
                path = requestPath(),
                queryParameters = queryParameters(),
                headers = headers(),
                body = body.also { require(body.parts.containsKey("file")); require(body.parts.containsKey("metadata")) },
                bodyType = null,
                contentType = null,
                accept = "application/json",
            )

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/showcase/uploads/multipart")

        private fun queryParameters(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            compress?.let { values["compress"] = it.toApiFormValue() }
            return values
        }

        private fun headers(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            apiKey?.takeIf { it.isNotBlank() }?.let { values["Authorization"] = it.toApiFormValue() }
            return values
        }
    }
}
