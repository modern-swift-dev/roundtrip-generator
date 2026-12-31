// Generated code. Do not edit. Generator: KotlinApiGenerator.
package com.example.api

import com.example.api.admin.consent.AdminConsentApi
import com.example.api.admin.consent.AdminConsentApiService
import com.example.api.admin.group.AdminGroupApi
import com.example.api.admin.group.AdminGroupApiService
import com.example.api.admin.role.AdminRoleApi
import com.example.api.admin.role.AdminRoleApiService
import com.example.api.admin.user.AdminUserApi
import com.example.api.admin.user.AdminUserApiService
import com.example.api.catalog.products.CatalogProductsApi
import com.example.api.catalog.products.CatalogProductsApiService
import com.example.api.location.structure.LocationStructureApi
import com.example.api.location.structure.LocationStructureApiService
import com.example.api.meta.info.MetaInfoApi
import com.example.api.meta.info.MetaInfoApiService
import com.example.api.showcase.agreements.ShowcaseAgreementsApi
import com.example.api.showcase.agreements.ShowcaseAgreementsApiService
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsApi
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsApiService
import com.example.api.showcase.notes.ShowcaseNotesApi
import com.example.api.showcase.notes.ShowcaseNotesApiService
import com.example.api.showcase.parameters.ShowcaseParametersApi
import com.example.api.showcase.parameters.ShowcaseParametersApiService
import com.example.api.showcase.partialpaths.ShowcasePartialPathsApi
import com.example.api.showcase.partialpaths.ShowcasePartialPathsApiService
import com.example.api.showcase.paths.ShowcasePathsApi
import com.example.api.showcase.paths.ShowcasePathsApiService
import com.example.api.showcase.routes.ShowcaseRoutesApi
import com.example.api.showcase.routes.ShowcaseRoutesApiService
import com.example.api.showcase.samplemodels.ShowcaseSampleModelsApi
import com.example.api.showcase.samplemodels.ShowcaseSampleModelsApiService
import com.example.api.showcase.transport.ShowcaseTransportApi
import com.example.api.showcase.transport.ShowcaseTransportApiService
import com.example.api.showcase.websockets.ShowcaseWebSocketsApi
import com.example.api.showcase.websockets.ShowcaseWebSocketsApiService
import com.example.api.tenant.project.TenantProjectApi
import com.example.api.tenant.project.TenantProjectApiService
import com.example.api.tenant.projecttask.TenantProjectTaskApi
import com.example.api.tenant.projecttask.TenantProjectTaskApiService
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.SharedFlow

data class AdminApiModule(
    val userApi: AdminUserApi,
    val roleApi: AdminRoleApi,
    val groupApi: AdminGroupApi,
    val consentApi: AdminConsentApi,
) {
    constructor(client: RestClient) : this(
        userApi = AdminUserApiService(client = client),
        roleApi = AdminRoleApiService(client = client),
        groupApi = AdminGroupApiService(client = client),
        consentApi = AdminConsentApiService(client = client),
    )
}

data class LocationApiModule(
    val structureApi: LocationStructureApi,
) {
    constructor(client: RestClient) : this(
        structureApi = LocationStructureApiService(client = client),
    )
}

data class ShowcaseApiModule(
    val sampleModelsApi: ShowcaseSampleModelsApi,
    val transportApi: ShowcaseTransportApi,
    val eventStreamsApi: ShowcaseEventStreamsApi,
    val webSocketsApi: ShowcaseWebSocketsApi,
    val parametersApi: ShowcaseParametersApi,
    val routesApi: ShowcaseRoutesApi,
    val pathsApi: ShowcasePathsApi,
    val partialPathsApi: ShowcasePartialPathsApi,
    val notesApi: ShowcaseNotesApi,
    val agreementsApi: ShowcaseAgreementsApi,
) {
    constructor(client: RestClient) : this(
        sampleModelsApi = ShowcaseSampleModelsApiService(client = client),
        transportApi = ShowcaseTransportApiService(client = client),
        eventStreamsApi = ShowcaseEventStreamsApiService(client = client),
        webSocketsApi = ShowcaseWebSocketsApiService(client = client),
        parametersApi = ShowcaseParametersApiService(client = client),
        routesApi = ShowcaseRoutesApiService(client = client),
        pathsApi = ShowcasePathsApiService(client = client),
        partialPathsApi = ShowcasePartialPathsApiService(client = client),
        notesApi = ShowcaseNotesApiService(client = client),
        agreementsApi = ShowcaseAgreementsApiService(client = client),
    )
}

data class MetaApiModule(
    val infoApi: MetaInfoApi,
) {
    constructor(client: RestClient) : this(
        infoApi = MetaInfoApiService(client = client),
    )
}

data class CatalogApiModule(
    val productsApi: CatalogProductsApi,
) {
    constructor(client: RestClient) : this(
        productsApi = CatalogProductsApiService(client = client),
    )
}

data class TenantApiModule(
    val projectApi: TenantProjectApi,
    val projectTaskApi: TenantProjectTaskApi,
) {
    constructor(client: RestClient) : this(
        projectApi = TenantProjectApiService(client = client),
        projectTaskApi = TenantProjectTaskApiService(client = client),
    )
}

data class ApiModules(
    val adminModule: AdminApiModule,
    val locationModule: LocationApiModule,
    val showcaseModule: ShowcaseApiModule,
    val metaModule: MetaApiModule,
    val catalogModule: CatalogApiModule,
    val tenantModule: TenantApiModule,
    @NativeCoroutines
    val errors: SharedFlow<ApiError> = MutableSharedFlow(),
) {
    constructor(client: RestClient) : this(
        adminModule = AdminApiModule(client = client),
        locationModule = LocationApiModule(client = client),
        showcaseModule = ShowcaseApiModule(client = client),
        metaModule = MetaApiModule(client = client),
        catalogModule = CatalogApiModule(client = client),
        tenantModule = TenantApiModule(client = client),
        errors = client.errors,
    )
}
