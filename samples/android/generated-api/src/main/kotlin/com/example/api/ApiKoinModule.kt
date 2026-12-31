// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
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
import okhttp3.OkHttpClient
import org.koin.core.module.Module
import org.koin.dsl.module
import kotlin.time.Duration
import kotlin.time.Duration.Companion.seconds

fun apiKoinModule(
    httpClient: OkHttpClient,
    baseUrlProvider: BaseUrlProvider,
    apiKeyProvider: ApiKeyProvider = ApiKeyProvider { null },
    bodyCodec: BodyCodec = JsonBodyCodec(),
    defaultHttpHeaderProvider: DefaultHttpHeaderProvider = DefaultHttpHeaderProvider { emptyMap() },
    eventStreamIdleTimeout: Duration = 60.seconds,
    maxChannelMessageSize: Int = 1_048_576,
    channelMessageBufferSize: Int = 64,
): Module =
    module {
        single<OkHttpClient> { httpClient }
        single<BaseUrlProvider> { baseUrlProvider }
        single<ApiKeyProvider> { apiKeyProvider }
        single<DefaultHttpHeaderProvider> { defaultHttpHeaderProvider }
        single<BodyCodec> { bodyCodec }
        single<RestClient> {
            RetrofitRestClient(
                httpClient = get(),
                baseUrlProvider = get(),
                apiKeyProvider = get(),
                bodyCodec = get(),
                defaultHttpHeaderProvider = get(),
                eventStreamIdleTimeout = eventStreamIdleTimeout,
                maxChannelMessageSize = maxChannelMessageSize,
                channelMessageBufferSize = channelMessageBufferSize,
            )
        }
        single<AdminUserApi> {
            AdminUserApiService(client = get())
        }
        single<AdminRoleApi> {
            AdminRoleApiService(client = get())
        }
        single<AdminGroupApi> {
            AdminGroupApiService(client = get())
        }
        single<AdminConsentApi> {
            AdminConsentApiService(client = get())
        }
        single<LocationStructureApi> {
            LocationStructureApiService(client = get())
        }
        single<ShowcaseSampleModelsApi> {
            ShowcaseSampleModelsApiService(client = get())
        }
        single<ShowcaseTransportApi> {
            ShowcaseTransportApiService(client = get())
        }
        single<ShowcaseEventStreamsApi> {
            ShowcaseEventStreamsApiService(client = get())
        }
        single<ShowcaseWebSocketsApi> {
            ShowcaseWebSocketsApiService(client = get())
        }
        single<ShowcaseParametersApi> {
            ShowcaseParametersApiService(client = get())
        }
        single<ShowcaseRoutesApi> {
            ShowcaseRoutesApiService(client = get())
        }
        single<ShowcasePathsApi> {
            ShowcasePathsApiService(client = get())
        }
        single<ShowcasePartialPathsApi> {
            ShowcasePartialPathsApiService(client = get())
        }
        single<ShowcaseNotesApi> {
            ShowcaseNotesApiService(client = get())
        }
        single<ShowcaseAgreementsApi> {
            ShowcaseAgreementsApiService(client = get())
        }
        single<MetaInfoApi> {
            MetaInfoApiService(client = get())
        }
        single<CatalogProductsApi> {
            CatalogProductsApiService(client = get())
        }
        single<TenantProjectApi> {
            TenantProjectApiService(client = get())
        }
        single<TenantProjectTaskApi> {
            TenantProjectTaskApiService(client = get())
        }
        single { AdminApiModule(userApi = get(), roleApi = get(), groupApi = get(), consentApi = get()) }
        single { LocationApiModule(structureApi = get()) }
        single { ShowcaseApiModule(sampleModelsApi = get(), transportApi = get(), eventStreamsApi = get(), webSocketsApi = get(), parametersApi = get(), routesApi = get(), pathsApi = get(), partialPathsApi = get(), notesApi = get(), agreementsApi = get()) }
        single { MetaApiModule(infoApi = get()) }
        single { CatalogApiModule(productsApi = get()) }
        single { TenantApiModule(projectApi = get(), projectTaskApi = get()) }
        single { ApiModules(adminModule = get(), locationModule = get(), showcaseModule = get(), metaModule = get(), catalogModule = get(), tenantModule = get(), errors = get<RestClient>().errors) }
    }
