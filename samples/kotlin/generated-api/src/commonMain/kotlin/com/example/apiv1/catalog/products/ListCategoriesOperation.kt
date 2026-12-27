// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.apiv1.catalog.products

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("V1CatalogProductsListCategoriesOperation")
object ListCategoriesOperation {
    class Request : ApiRequestConvertible {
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

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/api/v1/categories")

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> = emptyMap()
    }
}
