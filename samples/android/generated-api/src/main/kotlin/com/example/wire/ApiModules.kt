// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.wire

import com.example.api.ApiError
import com.example.api.RestClient
import com.example.wire.wire.bodies.WireBodiesApi
import com.example.wire.wire.bodies.WireBodiesApiService
import com.example.wire.wire.parameters.WireParametersApi
import com.example.wire.wire.parameters.WireParametersApiService
import com.example.wire.wire.streams.WireStreamsApi
import com.example.wire.wire.streams.WireStreamsApiService
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.SharedFlow

data class WireApiModule(
    val bodiesApi: WireBodiesApi,
    val parametersApi: WireParametersApi,
    val streamsApi: WireStreamsApi,
) {
    constructor(client: RestClient) : this(
        bodiesApi = WireBodiesApiService(client = client),
        parametersApi = WireParametersApiService(client = client),
        streamsApi = WireStreamsApiService(client = client),
    )
}

data class ApiModules(
    val wireModule: WireApiModule,
    val errors: SharedFlow<ApiError> = MutableSharedFlow(),
) {
    constructor(client: RestClient) : this(
        wireModule = WireApiModule(client = client),
        errors = client.errors,
    )
}
