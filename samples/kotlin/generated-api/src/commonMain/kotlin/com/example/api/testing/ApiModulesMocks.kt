// Generated code. Do not edit. Generator: KotlinApiGenerator.
package com.example.api.testing

import com.example.api.AdminApiModule
import com.example.api.ApiModules
import com.example.api.ApiOperationResult
import com.example.api.ApiProgress
import com.example.api.ApiResponse
import com.example.api.CatalogApiModule
import com.example.api.IdObject
import com.example.api.LocationApiModule
import com.example.api.MessageChannel
import com.example.api.MessageChannelClosedException
import com.example.api.MetaApiModule
import com.example.api.PagedResults
import com.example.api.ShowcaseApiModule
import com.example.api.StreamMessage
import com.example.api.TenantApiModule
import com.example.api.admin.consent.AdminConsentApi
import com.example.api.admin.consent.models.IdConsent
import com.example.api.admin.consent.models.IdentifiedConsent
import com.example.api.admin.group.AdminGroupApi
import com.example.api.admin.group.models.IdGroup
import com.example.api.admin.group.models.IdentifiedGroup
import com.example.api.admin.role.AdminRoleApi
import com.example.api.admin.role.models.IdRole
import com.example.api.admin.role.models.IdentifiedRole
import com.example.api.admin.user.AdminUserApi
import com.example.api.admin.user.models.IdUser
import com.example.api.admin.user.models.IdentifiedUser
import com.example.api.catalog.products.CatalogProductsApi
import com.example.api.catalog.products.models.Product
import com.example.api.catalog.shared.ProductCategory
import com.example.api.location.structure.LocationStructureApi
import com.example.api.location.structure.models.IdStructure
import com.example.api.location.structure.models.IdentifiedStructure
import com.example.api.meta.info.MetaInfoApi
import com.example.api.meta.shared.ApiMeta
import com.example.api.showcase.agreements.ShowcaseAgreementsApi
import com.example.api.showcase.agreements.models.Agreement
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsApi
import com.example.api.showcase.notes.ShowcaseNotesApi
import com.example.api.showcase.notes.models.NotePair
import com.example.api.showcase.parameters.ShowcaseParametersApi
import com.example.api.showcase.parameters.models.DateEcho
import com.example.api.showcase.parameters.models.TimeEcho
import com.example.api.showcase.parameters.models.ValueEcho
import com.example.api.showcase.partialpaths.ShowcasePartialPathsApi
import com.example.api.showcase.paths.ShowcasePathsApi
import com.example.api.showcase.routes.ShowcaseRoutesApi
import com.example.api.showcase.routes.models.RouteEcho
import com.example.api.showcase.samplemodels.ShowcaseSampleModelsApi
import com.example.api.showcase.samplemodels.models.PrimitiveMatrix
import com.example.api.showcase.shared.NotificationEnvelope
import com.example.api.showcase.transport.ShowcaseTransportApi
import com.example.api.showcase.transport.models.UploadReceipt
import com.example.api.showcase.websockets.ShowcaseWebSocketsApi
import com.example.api.tenant.project.TenantProjectApi
import com.example.api.tenant.project.models.IdProject
import com.example.api.tenant.project.models.IdentifiedProject
import com.example.api.tenant.projecttask.TenantProjectTaskApi
import com.example.api.tenant.projecttask.models.IdTask
import com.example.api.tenant.projecttask.models.IdentifiedTask
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.update

class AdminUserApiMock : AdminUserApi {
    val createCalls = mutableListOf<com.example.api.admin.user.CreateOperation.Request>()

    var createHandler: suspend (com.example.api.admin.user.CreateOperation.Request) -> ApiOperationResult<IdUser> = {
        error("No mock handler for create")
    }

    override suspend fun create(request: com.example.api.admin.user.CreateOperation.Request): ApiOperationResult<IdUser> {
        createCalls += request
        return createHandler(request)
    }

    val updateCalls = mutableListOf<com.example.api.admin.user.UpdateOperation.Request>()

    var updateHandler: suspend (com.example.api.admin.user.UpdateOperation.Request) -> ApiOperationResult<IdUser> = {
        error("No mock handler for update")
    }

    override suspend fun update(request: com.example.api.admin.user.UpdateOperation.Request): ApiOperationResult<IdUser> {
        updateCalls += request
        return updateHandler(request)
    }

    val patchCalls = mutableListOf<com.example.api.admin.user.PatchOperation.Request>()

    var patchHandler: suspend (com.example.api.admin.user.PatchOperation.Request) -> ApiOperationResult<IdUser> = {
        error("No mock handler for patch")
    }

    override suspend fun patch(request: com.example.api.admin.user.PatchOperation.Request): ApiOperationResult<IdUser> {
        patchCalls += request
        return patchHandler(request)
    }

    val deleteCalls = mutableListOf<com.example.api.admin.user.DeleteOperation.Request>()

    var deleteHandler: suspend (com.example.api.admin.user.DeleteOperation.Request) -> ApiResponse = {
        error("No mock handler for delete")
    }

    override suspend fun delete(request: com.example.api.admin.user.DeleteOperation.Request): ApiResponse {
        deleteCalls += request
        return deleteHandler(request)
    }

    val listCalls = mutableListOf<com.example.api.admin.user.ListOperation.Request>()

    var listHandler: suspend (com.example.api.admin.user.ListOperation.Request) -> ApiOperationResult<PagedResults<IdentifiedUser>> = {
        error("No mock handler for list")
    }

    override suspend fun list(request: com.example.api.admin.user.ListOperation.Request): ApiOperationResult<PagedResults<IdentifiedUser>> {
        listCalls += request
        return listHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.admin.user.GetOperation.Request>()

    var getHandler: suspend (com.example.api.admin.user.GetOperation.Request) -> ApiOperationResult<IdentifiedUser> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(request: com.example.api.admin.user.GetOperation.Request): ApiOperationResult<IdentifiedUser> {
        getCalls += request
        return getHandler(request)
    }

    data class GetNextPageForListOperationCall(
        val currentPage: PagedResults<IdentifiedUser>,
        val request: com.example.api.admin.user.ListOperation.Request,
    )
    val getNextPageForListOperationCalls = mutableListOf<GetNextPageForListOperationCall>()

    var getNextPageForListOperationHandler: suspend (
        PagedResults<IdentifiedUser>,
        com.example.api.admin.user.ListOperation.Request,
    ) -> ApiOperationResult<PagedResults<IdentifiedUser>> = { _, _ ->
        error("No mock handler for getNextPage")
    }

    override suspend fun getNextPage(currentPage: PagedResults<IdentifiedUser>, request: com.example.api.admin.user.ListOperation.Request): ApiOperationResult<PagedResults<IdentifiedUser>> {
        getNextPageForListOperationCalls += GetNextPageForListOperationCall(currentPage, request)
        return getNextPageForListOperationHandler(currentPage, request)
    }

    fun resetMock() {
        createCalls.clear()
        createHandler = { error("No mock handler for create") }
        updateCalls.clear()
        updateHandler = { error("No mock handler for update") }
        patchCalls.clear()
        patchHandler = { error("No mock handler for patch") }
        deleteCalls.clear()
        deleteHandler = { error("No mock handler for delete") }
        listCalls.clear()
        listHandler = { error("No mock handler for list") }
        getNextPageForListOperationCalls.clear()
        getNextPageForListOperationHandler = { _, _ -> error("No mock handler for getNextPage") }
        getCalls.clear()
        getHandler = { error("No mock handler for `get`") }
    }
}

class AdminRoleApiMock : AdminRoleApi {
    val createCalls = mutableListOf<com.example.api.admin.role.CreateOperation.Request>()

    var createHandler: suspend (com.example.api.admin.role.CreateOperation.Request) -> ApiOperationResult<IdRole> = {
        error("No mock handler for create")
    }

    override suspend fun create(request: com.example.api.admin.role.CreateOperation.Request): ApiOperationResult<IdRole> {
        createCalls += request
        return createHandler(request)
    }

    val updateCalls = mutableListOf<com.example.api.admin.role.UpdateOperation.Request>()

    var updateHandler: suspend (com.example.api.admin.role.UpdateOperation.Request) -> ApiOperationResult<IdRole> = {
        error("No mock handler for update")
    }

    override suspend fun update(request: com.example.api.admin.role.UpdateOperation.Request): ApiOperationResult<IdRole> {
        updateCalls += request
        return updateHandler(request)
    }

    val patchCalls = mutableListOf<com.example.api.admin.role.PatchOperation.Request>()

    var patchHandler: suspend (com.example.api.admin.role.PatchOperation.Request) -> ApiOperationResult<IdRole> = {
        error("No mock handler for patch")
    }

    override suspend fun patch(request: com.example.api.admin.role.PatchOperation.Request): ApiOperationResult<IdRole> {
        patchCalls += request
        return patchHandler(request)
    }

    val deleteCalls = mutableListOf<com.example.api.admin.role.DeleteOperation.Request>()

    var deleteHandler: suspend (com.example.api.admin.role.DeleteOperation.Request) -> ApiResponse = {
        error("No mock handler for delete")
    }

    override suspend fun delete(request: com.example.api.admin.role.DeleteOperation.Request): ApiResponse {
        deleteCalls += request
        return deleteHandler(request)
    }

    val listCalls = mutableListOf<com.example.api.admin.role.ListOperation.Request>()

    var listHandler: suspend (com.example.api.admin.role.ListOperation.Request) -> ApiOperationResult<PagedResults<IdentifiedRole>> = {
        error("No mock handler for list")
    }

    override suspend fun list(request: com.example.api.admin.role.ListOperation.Request): ApiOperationResult<PagedResults<IdentifiedRole>> {
        listCalls += request
        return listHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.admin.role.GetOperation.Request>()

    var getHandler: suspend (com.example.api.admin.role.GetOperation.Request) -> ApiOperationResult<IdentifiedRole> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(request: com.example.api.admin.role.GetOperation.Request): ApiOperationResult<IdentifiedRole> {
        getCalls += request
        return getHandler(request)
    }

    data class GetNextPageForListOperationCall(
        val currentPage: PagedResults<IdentifiedRole>,
        val request: com.example.api.admin.role.ListOperation.Request,
    )
    val getNextPageForListOperationCalls = mutableListOf<GetNextPageForListOperationCall>()

    var getNextPageForListOperationHandler: suspend (
        PagedResults<IdentifiedRole>,
        com.example.api.admin.role.ListOperation.Request,
    ) -> ApiOperationResult<PagedResults<IdentifiedRole>> = { _, _ ->
        error("No mock handler for getNextPage")
    }

    override suspend fun getNextPage(currentPage: PagedResults<IdentifiedRole>, request: com.example.api.admin.role.ListOperation.Request): ApiOperationResult<PagedResults<IdentifiedRole>> {
        getNextPageForListOperationCalls += GetNextPageForListOperationCall(currentPage, request)
        return getNextPageForListOperationHandler(currentPage, request)
    }

    fun resetMock() {
        createCalls.clear()
        createHandler = { error("No mock handler for create") }
        updateCalls.clear()
        updateHandler = { error("No mock handler for update") }
        patchCalls.clear()
        patchHandler = { error("No mock handler for patch") }
        deleteCalls.clear()
        deleteHandler = { error("No mock handler for delete") }
        listCalls.clear()
        listHandler = { error("No mock handler for list") }
        getNextPageForListOperationCalls.clear()
        getNextPageForListOperationHandler = { _, _ -> error("No mock handler for getNextPage") }
        getCalls.clear()
        getHandler = { error("No mock handler for `get`") }
    }
}

class AdminGroupApiMock : AdminGroupApi {
    val createCalls = mutableListOf<com.example.api.admin.group.CreateOperation.Request>()

    var createHandler: suspend (com.example.api.admin.group.CreateOperation.Request) -> ApiOperationResult<IdGroup> = {
        error("No mock handler for create")
    }

    override suspend fun create(request: com.example.api.admin.group.CreateOperation.Request): ApiOperationResult<IdGroup> {
        createCalls += request
        return createHandler(request)
    }

    val updateCalls = mutableListOf<com.example.api.admin.group.UpdateOperation.Request>()

    var updateHandler: suspend (com.example.api.admin.group.UpdateOperation.Request) -> ApiOperationResult<IdGroup> = {
        error("No mock handler for update")
    }

    override suspend fun update(request: com.example.api.admin.group.UpdateOperation.Request): ApiOperationResult<IdGroup> {
        updateCalls += request
        return updateHandler(request)
    }

    val patchCalls = mutableListOf<com.example.api.admin.group.PatchOperation.Request>()

    var patchHandler: suspend (com.example.api.admin.group.PatchOperation.Request) -> ApiOperationResult<IdGroup> = {
        error("No mock handler for patch")
    }

    override suspend fun patch(request: com.example.api.admin.group.PatchOperation.Request): ApiOperationResult<IdGroup> {
        patchCalls += request
        return patchHandler(request)
    }

    val deleteCalls = mutableListOf<com.example.api.admin.group.DeleteOperation.Request>()

    var deleteHandler: suspend (com.example.api.admin.group.DeleteOperation.Request) -> ApiResponse = {
        error("No mock handler for delete")
    }

    override suspend fun delete(request: com.example.api.admin.group.DeleteOperation.Request): ApiResponse {
        deleteCalls += request
        return deleteHandler(request)
    }

    val listCalls = mutableListOf<com.example.api.admin.group.ListOperation.Request>()

    var listHandler: suspend (com.example.api.admin.group.ListOperation.Request) -> ApiOperationResult<PagedResults<IdentifiedGroup>> = {
        error("No mock handler for list")
    }

    override suspend fun list(request: com.example.api.admin.group.ListOperation.Request): ApiOperationResult<PagedResults<IdentifiedGroup>> {
        listCalls += request
        return listHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.admin.group.GetOperation.Request>()

    var getHandler: suspend (com.example.api.admin.group.GetOperation.Request) -> ApiOperationResult<IdentifiedGroup> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(request: com.example.api.admin.group.GetOperation.Request): ApiOperationResult<IdentifiedGroup> {
        getCalls += request
        return getHandler(request)
    }

    data class GetNextPageForListOperationCall(
        val currentPage: PagedResults<IdentifiedGroup>,
        val request: com.example.api.admin.group.ListOperation.Request,
    )
    val getNextPageForListOperationCalls = mutableListOf<GetNextPageForListOperationCall>()

    var getNextPageForListOperationHandler: suspend (
        PagedResults<IdentifiedGroup>,
        com.example.api.admin.group.ListOperation.Request,
    ) -> ApiOperationResult<PagedResults<IdentifiedGroup>> = { _, _ ->
        error("No mock handler for getNextPage")
    }

    override suspend fun getNextPage(currentPage: PagedResults<IdentifiedGroup>, request: com.example.api.admin.group.ListOperation.Request): ApiOperationResult<PagedResults<IdentifiedGroup>> {
        getNextPageForListOperationCalls += GetNextPageForListOperationCall(currentPage, request)
        return getNextPageForListOperationHandler(currentPage, request)
    }

    fun resetMock() {
        createCalls.clear()
        createHandler = { error("No mock handler for create") }
        updateCalls.clear()
        updateHandler = { error("No mock handler for update") }
        patchCalls.clear()
        patchHandler = { error("No mock handler for patch") }
        deleteCalls.clear()
        deleteHandler = { error("No mock handler for delete") }
        listCalls.clear()
        listHandler = { error("No mock handler for list") }
        getNextPageForListOperationCalls.clear()
        getNextPageForListOperationHandler = { _, _ -> error("No mock handler for getNextPage") }
        getCalls.clear()
        getHandler = { error("No mock handler for `get`") }
    }
}

class AdminConsentApiMock : AdminConsentApi {
    val createCalls = mutableListOf<com.example.api.admin.consent.CreateOperation.Request>()

    var createHandler: suspend (com.example.api.admin.consent.CreateOperation.Request) -> ApiOperationResult<IdConsent> = {
        error("No mock handler for create")
    }

    override suspend fun create(request: com.example.api.admin.consent.CreateOperation.Request): ApiOperationResult<IdConsent> {
        createCalls += request
        return createHandler(request)
    }

    val patchCalls = mutableListOf<com.example.api.admin.consent.PatchOperation.Request>()

    var patchHandler: suspend (com.example.api.admin.consent.PatchOperation.Request) -> ApiOperationResult<IdConsent> = {
        error("No mock handler for patch")
    }

    override suspend fun patch(request: com.example.api.admin.consent.PatchOperation.Request): ApiOperationResult<IdConsent> {
        patchCalls += request
        return patchHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.admin.consent.GetOperation.Request>()

    var getHandler: suspend (com.example.api.admin.consent.GetOperation.Request) -> ApiOperationResult<IdentifiedConsent> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(request: com.example.api.admin.consent.GetOperation.Request): ApiOperationResult<IdentifiedConsent> {
        getCalls += request
        return getHandler(request)
    }

    fun resetMock() {
        createCalls.clear()
        createHandler = { error("No mock handler for create") }
        patchCalls.clear()
        patchHandler = { error("No mock handler for patch") }
        getCalls.clear()
        getHandler = { error("No mock handler for `get`") }
    }
}

class LocationStructureApiMock : LocationStructureApi {
    val createCalls = mutableListOf<com.example.api.location.structure.CreateOperation.Request>()

    var createHandler: suspend (com.example.api.location.structure.CreateOperation.Request) -> ApiOperationResult<IdStructure> = {
        error("No mock handler for create")
    }

    override suspend fun create(request: com.example.api.location.structure.CreateOperation.Request): ApiOperationResult<IdStructure> {
        createCalls += request
        return createHandler(request)
    }

    val updateCalls = mutableListOf<com.example.api.location.structure.UpdateOperation.Request>()

    var updateHandler: suspend (com.example.api.location.structure.UpdateOperation.Request) -> ApiOperationResult<IdStructure> = {
        error("No mock handler for update")
    }

    override suspend fun update(request: com.example.api.location.structure.UpdateOperation.Request): ApiOperationResult<IdStructure> {
        updateCalls += request
        return updateHandler(request)
    }

    val patchCalls = mutableListOf<com.example.api.location.structure.PatchOperation.Request>()

    var patchHandler: suspend (com.example.api.location.structure.PatchOperation.Request) -> ApiOperationResult<IdStructure> = {
        error("No mock handler for patch")
    }

    override suspend fun patch(request: com.example.api.location.structure.PatchOperation.Request): ApiOperationResult<IdStructure> {
        patchCalls += request
        return patchHandler(request)
    }

    val deleteCalls = mutableListOf<com.example.api.location.structure.DeleteOperation.Request>()

    var deleteHandler: suspend (com.example.api.location.structure.DeleteOperation.Request) -> ApiResponse = {
        error("No mock handler for delete")
    }

    override suspend fun delete(request: com.example.api.location.structure.DeleteOperation.Request): ApiResponse {
        deleteCalls += request
        return deleteHandler(request)
    }

    val listCalls = mutableListOf<com.example.api.location.structure.ListOperation.Request>()

    var listHandler: suspend (com.example.api.location.structure.ListOperation.Request) -> ApiOperationResult<PagedResults<IdentifiedStructure>> = {
        error("No mock handler for list")
    }

    override suspend fun list(request: com.example.api.location.structure.ListOperation.Request): ApiOperationResult<PagedResults<IdentifiedStructure>> {
        listCalls += request
        return listHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.location.structure.GetOperation.Request>()

    var getHandler: suspend (com.example.api.location.structure.GetOperation.Request) -> ApiOperationResult<IdentifiedStructure> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(request: com.example.api.location.structure.GetOperation.Request): ApiOperationResult<IdentifiedStructure> {
        getCalls += request
        return getHandler(request)
    }

    data class GetNextPageForListOperationCall(
        val currentPage: PagedResults<IdentifiedStructure>,
        val request: com.example.api.location.structure.ListOperation.Request,
    )
    val getNextPageForListOperationCalls = mutableListOf<GetNextPageForListOperationCall>()

    var getNextPageForListOperationHandler: suspend (
        PagedResults<IdentifiedStructure>,
        com.example.api.location.structure.ListOperation.Request,
    ) -> ApiOperationResult<PagedResults<IdentifiedStructure>> = { _, _ ->
        error("No mock handler for getNextPage")
    }

    override suspend fun getNextPage(currentPage: PagedResults<IdentifiedStructure>, request: com.example.api.location.structure.ListOperation.Request): ApiOperationResult<PagedResults<IdentifiedStructure>> {
        getNextPageForListOperationCalls += GetNextPageForListOperationCall(currentPage, request)
        return getNextPageForListOperationHandler(currentPage, request)
    }

    fun resetMock() {
        createCalls.clear()
        createHandler = { error("No mock handler for create") }
        updateCalls.clear()
        updateHandler = { error("No mock handler for update") }
        patchCalls.clear()
        patchHandler = { error("No mock handler for patch") }
        deleteCalls.clear()
        deleteHandler = { error("No mock handler for delete") }
        listCalls.clear()
        listHandler = { error("No mock handler for list") }
        getNextPageForListOperationCalls.clear()
        getNextPageForListOperationHandler = { _, _ -> error("No mock handler for getNextPage") }
        getCalls.clear()
        getHandler = { error("No mock handler for `get`") }
    }
}

class ShowcaseSampleModelsApiMock : ShowcaseSampleModelsApi {
    val getMatrixCalls = mutableListOf<com.example.api.showcase.samplemodels.GetMatrixOperation.Request>()

    var getMatrixHandler: suspend (com.example.api.showcase.samplemodels.GetMatrixOperation.Request) -> ApiOperationResult<PrimitiveMatrix> = {
        error("No mock handler for getMatrix")
    }

    override suspend fun getMatrix(request: com.example.api.showcase.samplemodels.GetMatrixOperation.Request): ApiOperationResult<PrimitiveMatrix> {
        getMatrixCalls += request
        return getMatrixHandler(request)
    }

    val createNotificationCalls = mutableListOf<com.example.api.showcase.samplemodels.CreateNotificationOperation.Request>()

    var createNotificationHandler: suspend (com.example.api.showcase.samplemodels.CreateNotificationOperation.Request) -> ApiOperationResult<NotificationEnvelope> = {
        error("No mock handler for createNotification")
    }

    override suspend fun createNotification(
        request: com.example.api.showcase.samplemodels.CreateNotificationOperation.Request,
    ): ApiOperationResult<NotificationEnvelope> {
        createNotificationCalls += request
        return createNotificationHandler(request)
    }

    val followRuntimeUrlCalls = mutableListOf<com.example.api.showcase.samplemodels.FollowRuntimeUrlOperation.Request>()

    var followRuntimeUrlHandler: suspend (com.example.api.showcase.samplemodels.FollowRuntimeUrlOperation.Request) -> ApiOperationResult<PagedResults<PrimitiveMatrix>> = {
        error("No mock handler for followRuntimeUrl")
    }

    override suspend fun followRuntimeUrl(
        request: com.example.api.showcase.samplemodels.FollowRuntimeUrlOperation.Request,
    ): ApiOperationResult<PagedResults<PrimitiveMatrix>> {
        followRuntimeUrlCalls += request
        return followRuntimeUrlHandler(request)
    }

    data class GetNextPageForFollowRuntimeUrlOperationCall(
        val currentPage: PagedResults<PrimitiveMatrix>,
        val request: com.example.api.showcase.samplemodels.FollowRuntimeUrlOperation.Request,
    )
    val getNextPageForFollowRuntimeUrlOperationCalls = mutableListOf<GetNextPageForFollowRuntimeUrlOperationCall>()

    var getNextPageForFollowRuntimeUrlOperationHandler: suspend (
        PagedResults<PrimitiveMatrix>,
        com.example.api.showcase.samplemodels.FollowRuntimeUrlOperation.Request,
    ) -> ApiOperationResult<PagedResults<PrimitiveMatrix>> = { _, _ ->
        error("No mock handler for getNextPage")
    }

    override suspend fun getNextPage(currentPage: PagedResults<PrimitiveMatrix>, request: com.example.api.showcase.samplemodels.FollowRuntimeUrlOperation.Request): ApiOperationResult<PagedResults<PrimitiveMatrix>> {
        getNextPageForFollowRuntimeUrlOperationCalls += GetNextPageForFollowRuntimeUrlOperationCall(currentPage, request)
        return getNextPageForFollowRuntimeUrlOperationHandler(currentPage, request)
    }

    fun resetMock() {
        getMatrixCalls.clear()
        getMatrixHandler = { error("No mock handler for getMatrix") }
        createNotificationCalls.clear()
        createNotificationHandler = { error("No mock handler for createNotification") }
        followRuntimeUrlCalls.clear()
        followRuntimeUrlHandler = { error("No mock handler for followRuntimeUrl") }
        getNextPageForFollowRuntimeUrlOperationCalls.clear()
        getNextPageForFollowRuntimeUrlOperationHandler = { _, _ -> error("No mock handler for getNextPage") }
    }
}

class ShowcaseTransportApiMock : ShowcaseTransportApi {
    data class UploadMultipartOperationCall(
        val request: com.example.api.showcase.transport.UploadMultipartOperation.Request,
        val progress: ApiProgress?,
    )
    val uploadMultipartCalls = mutableListOf<UploadMultipartOperationCall>()

    var uploadMultipartHandler: suspend (com.example.api.showcase.transport.UploadMultipartOperation.Request, ApiProgress?) -> ApiOperationResult<UploadReceipt> = { _, _ ->
        error("No mock handler for uploadMultipart")
    }

    override suspend fun uploadMultipart(
        request: com.example.api.showcase.transport.UploadMultipartOperation.Request,
        progress: ApiProgress?,
    ): ApiOperationResult<UploadReceipt> {
        uploadMultipartCalls += UploadMultipartOperationCall(request, progress)
        return uploadMultipartHandler(request, progress)
    }

    data class UploadFileOperationCall(
        val request: com.example.api.showcase.transport.UploadFileOperation.Request,
        val progress: ApiProgress?,
    )
    val uploadFileCalls = mutableListOf<UploadFileOperationCall>()

    var uploadFileHandler: suspend (com.example.api.showcase.transport.UploadFileOperation.Request, ApiProgress?) -> ApiOperationResult<UploadReceipt> = { _, _ ->
        error("No mock handler for uploadFile")
    }

    override suspend fun uploadFile(
        request: com.example.api.showcase.transport.UploadFileOperation.Request,
        progress: ApiProgress?,
    ): ApiOperationResult<UploadReceipt> {
        uploadFileCalls += UploadFileOperationCall(request, progress)
        return uploadFileHandler(request, progress)
    }

    val uploadBinaryCalls = mutableListOf<com.example.api.showcase.transport.UploadBinaryOperation.Request>()

    var uploadBinaryHandler: suspend (com.example.api.showcase.transport.UploadBinaryOperation.Request) -> ApiResponse = {
        error("No mock handler for uploadBinary")
    }

    override suspend fun uploadBinary(request: com.example.api.showcase.transport.UploadBinaryOperation.Request): ApiResponse {
        uploadBinaryCalls += request
        return uploadBinaryHandler(request)
    }

    val uploadImageCalls = mutableListOf<com.example.api.showcase.transport.UploadImageOperation.Request>()

    var uploadImageHandler: suspend (com.example.api.showcase.transport.UploadImageOperation.Request) -> ApiOperationResult<UploadReceipt> = {
        error("No mock handler for uploadImage")
    }

    override suspend fun uploadImage(request: com.example.api.showcase.transport.UploadImageOperation.Request): ApiOperationResult<UploadReceipt> {
        uploadImageCalls += request
        return uploadImageHandler(request)
    }

    val deleteWithBodyCalls = mutableListOf<com.example.api.showcase.transport.DeleteWithBodyOperation.Request>()

    var deleteWithBodyHandler: suspend (com.example.api.showcase.transport.DeleteWithBodyOperation.Request) -> ApiOperationResult<UploadReceipt> = {
        error("No mock handler for deleteWithBody")
    }

    override suspend fun deleteWithBody(request: com.example.api.showcase.transport.DeleteWithBodyOperation.Request): ApiOperationResult<UploadReceipt> {
        deleteWithBodyCalls += request
        return deleteWithBodyHandler(request)
    }

    fun resetMock() {
        uploadMultipartCalls.clear()
        uploadMultipartHandler = { _, _ -> error("No mock handler for uploadMultipart") }
        uploadFileCalls.clear()
        uploadFileHandler = { _, _ -> error("No mock handler for uploadFile") }
        uploadBinaryCalls.clear()
        uploadBinaryHandler = { error("No mock handler for uploadBinary") }
        uploadImageCalls.clear()
        uploadImageHandler = { error("No mock handler for uploadImage") }
        deleteWithBodyCalls.clear()
        deleteWithBodyHandler = { error("No mock handler for deleteWithBody") }
    }
}

class ShowcaseEventStreamsApiMock : ShowcaseEventStreamsApi {
    val watchNotificationsCalls = mutableListOf<com.example.api.showcase.eventstreams.WatchNotificationsOperation.Request>()

    var watchNotificationsHandler: (com.example.api.showcase.eventstreams.WatchNotificationsOperation.Request) -> Flow<StreamMessage<com.example.api.showcase.eventstreams.WatchNotificationsOperation.Event>> = {
        error("No mock handler for watchNotifications")
    }

    override fun watchNotifications(
        request: com.example.api.showcase.eventstreams.WatchNotificationsOperation.Request,
    ): Flow<StreamMessage<com.example.api.showcase.eventstreams.WatchNotificationsOperation.Event>> {
        watchNotificationsCalls += request
        return watchNotificationsHandler(request)
    }

    val generateReportCalls = mutableListOf<com.example.api.showcase.eventstreams.GenerateReportOperation.Request>()

    var generateReportHandler: (com.example.api.showcase.eventstreams.GenerateReportOperation.Request) -> Flow<com.example.api.showcase.eventstreams.GenerateReportOperation.Event> = {
        error("No mock handler for generateReport")
    }

    override fun generateReport(request: com.example.api.showcase.eventstreams.GenerateReportOperation.Request): Flow<com.example.api.showcase.eventstreams.GenerateReportOperation.Event> {
        generateReportCalls += request
        return generateReportHandler(request)
    }

    fun resetMock() {
        watchNotificationsCalls.clear()
        watchNotificationsHandler = { error("No mock handler for watchNotifications") }
        generateReportCalls.clear()
        generateReportHandler = { error("No mock handler for generateReport") }
    }
}

class ShowcaseWebSocketsApiMock : ShowcaseWebSocketsApi {
    val chatCalls = mutableListOf<com.example.api.showcase.websockets.ChatOperation.Request>()

    var chatHandler: suspend (com.example.api.showcase.websockets.ChatOperation.Request) -> TestMessageChannel<com.example.api.showcase.websockets.ChatOperation.ClientMessage, com.example.api.showcase.websockets.ChatOperation.ServerMessage> = {
        error("No mock handler for chat")
    }

    override suspend fun chat(
        request: com.example.api.showcase.websockets.ChatOperation.Request,
    ): MessageChannel<com.example.api.showcase.websockets.ChatOperation.ClientMessage, com.example.api.showcase.websockets.ChatOperation.ServerMessage> {
        chatCalls += request
        return chatHandler(request)
    }

    fun resetMock() {
        chatCalls.clear()
        chatHandler = { error("No mock handler for chat") }
    }
}

class ShowcaseParametersApiMock : ShowcaseParametersApi {
    val echoDatesCalls = mutableListOf<com.example.api.showcase.parameters.EchoDatesOperation.Request>()

    var echoDatesHandler: suspend (com.example.api.showcase.parameters.EchoDatesOperation.Request) -> ApiOperationResult<DateEcho> = {
        error("No mock handler for echoDates")
    }

    override suspend fun echoDates(request: com.example.api.showcase.parameters.EchoDatesOperation.Request): ApiOperationResult<DateEcho> {
        echoDatesCalls += request
        return echoDatesHandler(request)
    }

    val echoValuesCalls = mutableListOf<com.example.api.showcase.parameters.EchoValuesOperation.Request>()

    var echoValuesHandler: suspend (com.example.api.showcase.parameters.EchoValuesOperation.Request) -> ApiOperationResult<ValueEcho> = {
        error("No mock handler for echoValues")
    }

    override suspend fun echoValues(request: com.example.api.showcase.parameters.EchoValuesOperation.Request): ApiOperationResult<ValueEcho> {
        echoValuesCalls += request
        return echoValuesHandler(request)
    }

    val echoTimesCalls = mutableListOf<com.example.api.showcase.parameters.EchoTimesOperation.Request>()

    var echoTimesHandler: suspend (com.example.api.showcase.parameters.EchoTimesOperation.Request) -> ApiOperationResult<TimeEcho> = {
        error("No mock handler for echoTimes")
    }

    override suspend fun echoTimes(request: com.example.api.showcase.parameters.EchoTimesOperation.Request): ApiOperationResult<TimeEcho> {
        echoTimesCalls += request
        return echoTimesHandler(request)
    }

    val echoNamesCalls = mutableListOf<com.example.api.showcase.parameters.EchoNamesOperation.Request>()

    var echoNamesHandler: (com.example.api.showcase.parameters.EchoNamesOperation.Request) -> Flow<com.example.api.showcase.parameters.EchoNamesOperation.Event> = {
        error("No mock handler for echoNames")
    }

    override fun echoNames(request: com.example.api.showcase.parameters.EchoNamesOperation.Request): Flow<com.example.api.showcase.parameters.EchoNamesOperation.Event> {
        echoNamesCalls += request
        return echoNamesHandler(request)
    }

    data class EchoPartsOperationCall(
        val request: com.example.api.showcase.parameters.EchoPartsOperation.Request,
        val progress: ApiProgress?,
    )
    val echoPartsCalls = mutableListOf<EchoPartsOperationCall>()

    var echoPartsHandler: suspend (com.example.api.showcase.parameters.EchoPartsOperation.Request, ApiProgress?) -> ApiOperationResult<List<String>> = { _, _ ->
        error("No mock handler for echoParts")
    }

    override suspend fun echoParts(
        request: com.example.api.showcase.parameters.EchoPartsOperation.Request,
        progress: ApiProgress?,
    ): ApiOperationResult<List<String>> {
        echoPartsCalls += EchoPartsOperationCall(request, progress)
        return echoPartsHandler(request, progress)
    }

    fun resetMock() {
        echoDatesCalls.clear()
        echoDatesHandler = { error("No mock handler for echoDates") }
        echoValuesCalls.clear()
        echoValuesHandler = { error("No mock handler for echoValues") }
        echoTimesCalls.clear()
        echoTimesHandler = { error("No mock handler for echoTimes") }
        echoNamesCalls.clear()
        echoNamesHandler = { error("No mock handler for echoNames") }
        echoPartsCalls.clear()
        echoPartsHandler = { _, _ -> error("No mock handler for echoParts") }
    }
}

class ShowcaseRoutesApiMock : ShowcaseRoutesApi {
    val getUserCalls = mutableListOf<com.example.api.showcase.routes.GetUserOperation.Request>()

    var getUserHandler: suspend (com.example.api.showcase.routes.GetUserOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for getUser")
    }

    override suspend fun getUser(request: com.example.api.showcase.routes.GetUserOperation.Request): ApiOperationResult<RouteEcho> {
        getUserCalls += request
        return getUserHandler(request)
    }

    val deleteUserCalls = mutableListOf<com.example.api.showcase.routes.DeleteUserOperation.Request>()

    var deleteUserHandler: suspend (com.example.api.showcase.routes.DeleteUserOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for deleteUser")
    }

    override suspend fun deleteUser(request: com.example.api.showcase.routes.DeleteUserOperation.Request): ApiOperationResult<RouteEcho> {
        deleteUserCalls += request
        return deleteUserHandler(request)
    }

    val listPostsCalls = mutableListOf<com.example.api.showcase.routes.ListPostsOperation.Request>()

    var listPostsHandler: suspend (com.example.api.showcase.routes.ListPostsOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for listPosts")
    }

    override suspend fun listPosts(request: com.example.api.showcase.routes.ListPostsOperation.Request): ApiOperationResult<RouteEcho> {
        listPostsCalls += request
        return listPostsHandler(request)
    }

    val getPostCalls = mutableListOf<com.example.api.showcase.routes.GetPostOperation.Request>()

    var getPostHandler: suspend (com.example.api.showcase.routes.GetPostOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for getPost")
    }

    override suspend fun getPost(request: com.example.api.showcase.routes.GetPostOperation.Request): ApiOperationResult<RouteEcho> {
        getPostCalls += request
        return getPostHandler(request)
    }

    val getMeCalls = mutableListOf<com.example.api.showcase.routes.GetMeOperation.Request>()

    var getMeHandler: suspend (com.example.api.showcase.routes.GetMeOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for getMe")
    }

    override suspend fun getMe(request: com.example.api.showcase.routes.GetMeOperation.Request): ApiOperationResult<RouteEcho> {
        getMeCalls += request
        return getMeHandler(request)
    }

    val getMyTeamSectionCalls = mutableListOf<com.example.api.showcase.routes.GetMyTeamSectionOperation.Request>()

    var getMyTeamSectionHandler: suspend (com.example.api.showcase.routes.GetMyTeamSectionOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for getMyTeamSection")
    }

    override suspend fun getMyTeamSection(request: com.example.api.showcase.routes.GetMyTeamSectionOperation.Request): ApiOperationResult<RouteEcho> {
        getMyTeamSectionCalls += request
        return getMyTeamSectionHandler(request)
    }

    val getTeamEntryCalls = mutableListOf<com.example.api.showcase.routes.GetTeamEntryOperation.Request>()

    var getTeamEntryHandler: suspend (com.example.api.showcase.routes.GetTeamEntryOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for getTeamEntry")
    }

    override suspend fun getTeamEntry(request: com.example.api.showcase.routes.GetTeamEntryOperation.Request): ApiOperationResult<RouteEcho> {
        getTeamEntryCalls += request
        return getTeamEntryHandler(request)
    }

    fun resetMock() {
        getUserCalls.clear()
        getUserHandler = { error("No mock handler for getUser") }
        deleteUserCalls.clear()
        deleteUserHandler = { error("No mock handler for deleteUser") }
        listPostsCalls.clear()
        listPostsHandler = { error("No mock handler for listPosts") }
        getPostCalls.clear()
        getPostHandler = { error("No mock handler for getPost") }
        getMeCalls.clear()
        getMeHandler = { error("No mock handler for getMe") }
        getMyTeamSectionCalls.clear()
        getMyTeamSectionHandler = { error("No mock handler for getMyTeamSection") }
        getTeamEntryCalls.clear()
        getTeamEntryHandler = { error("No mock handler for getTeamEntry") }
    }
}

class ShowcasePathsApiMock : ShowcasePathsApi {
    val plainCalls = mutableListOf<com.example.api.showcase.paths.PlainOperation.Request>()

    var plainHandler: suspend (com.example.api.showcase.paths.PlainOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for plain")
    }

    override suspend fun plain(request: com.example.api.showcase.paths.PlainOperation.Request): ApiOperationResult<RouteEcho> {
        plainCalls += request
        return plainHandler(request)
    }

    val encodedCalls = mutableListOf<com.example.api.showcase.paths.EncodedOperation.Request>()

    var encodedHandler: suspend (com.example.api.showcase.paths.EncodedOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for encoded")
    }

    override suspend fun encoded(request: com.example.api.showcase.paths.EncodedOperation.Request): ApiOperationResult<RouteEcho> {
        encodedCalls += request
        return encodedHandler(request)
    }

    val punctuationCalls = mutableListOf<com.example.api.showcase.paths.PunctuationOperation.Request>()

    var punctuationHandler: suspend (com.example.api.showcase.paths.PunctuationOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for punctuation")
    }

    override suspend fun punctuation(request: com.example.api.showcase.paths.PunctuationOperation.Request): ApiOperationResult<RouteEcho> {
        punctuationCalls += request
        return punctuationHandler(request)
    }

    val punctuationEncodedCalls = mutableListOf<com.example.api.showcase.paths.PunctuationEncodedOperation.Request>()

    var punctuationEncodedHandler: suspend (com.example.api.showcase.paths.PunctuationEncodedOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for punctuationEncoded")
    }

    override suspend fun punctuationEncoded(request: com.example.api.showcase.paths.PunctuationEncodedOperation.Request): ApiOperationResult<RouteEcho> {
        punctuationEncodedCalls += request
        return punctuationEncodedHandler(request)
    }

    val reservedCalls = mutableListOf<com.example.api.showcase.paths.ReservedOperation.Request>()

    var reservedHandler: suspend (com.example.api.showcase.paths.ReservedOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for reserved")
    }

    override suspend fun reserved(request: com.example.api.showcase.paths.ReservedOperation.Request): ApiOperationResult<RouteEcho> {
        reservedCalls += request
        return reservedHandler(request)
    }

    val quotedCalls = mutableListOf<com.example.api.showcase.paths.QuotedOperation.Request>()

    var quotedHandler: suspend (com.example.api.showcase.paths.QuotedOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for quoted")
    }

    override suspend fun quoted(request: com.example.api.showcase.paths.QuotedOperation.Request): ApiOperationResult<RouteEcho> {
        quotedCalls += request
        return quotedHandler(request)
    }

    val percentCalls = mutableListOf<com.example.api.showcase.paths.PercentOperation.Request>()

    var percentHandler: suspend (com.example.api.showcase.paths.PercentOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for percent")
    }

    override suspend fun percent(request: com.example.api.showcase.paths.PercentOperation.Request): ApiOperationResult<RouteEcho> {
        percentCalls += request
        return percentHandler(request)
    }

    val wildcardsCalls = mutableListOf<com.example.api.showcase.paths.WildcardsOperation.Request>()

    var wildcardsHandler: suspend (com.example.api.showcase.paths.WildcardsOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for wildcards")
    }

    override suspend fun wildcards(request: com.example.api.showcase.paths.WildcardsOperation.Request): ApiOperationResult<RouteEcho> {
        wildcardsCalls += request
        return wildcardsHandler(request)
    }

    val batchCalls = mutableListOf<com.example.api.showcase.paths.BatchOperation.Request>()

    var batchHandler: suspend (com.example.api.showcase.paths.BatchOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for batch")
    }

    override suspend fun batch(request: com.example.api.showcase.paths.BatchOperation.Request): ApiOperationResult<RouteEcho> {
        batchCalls += request
        return batchHandler(request)
    }

    val upperCalls = mutableListOf<com.example.api.showcase.paths.UpperOperation.Request>()

    var upperHandler: suspend (com.example.api.showcase.paths.UpperOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for upper")
    }

    override suspend fun upper(request: com.example.api.showcase.paths.UpperOperation.Request): ApiOperationResult<RouteEcho> {
        upperCalls += request
        return upperHandler(request)
    }

    val lowerCalls = mutableListOf<com.example.api.showcase.paths.LowerOperation.Request>()

    var lowerHandler: suspend (com.example.api.showcase.paths.LowerOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for lower")
    }

    override suspend fun lower(request: com.example.api.showcase.paths.LowerOperation.Request): ApiOperationResult<RouteEcho> {
        lowerCalls += request
        return lowerHandler(request)
    }

    val hyphenCalls = mutableListOf<com.example.api.showcase.paths.HyphenOperation.Request>()

    var hyphenHandler: suspend (com.example.api.showcase.paths.HyphenOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for hyphen")
    }

    override suspend fun hyphen(request: com.example.api.showcase.paths.HyphenOperation.Request): ApiOperationResult<RouteEcho> {
        hyphenCalls += request
        return hyphenHandler(request)
    }

    val symbolsCalls = mutableListOf<com.example.api.showcase.paths.SymbolsOperation.Request>()

    var symbolsHandler: suspend (com.example.api.showcase.paths.SymbolsOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for symbols")
    }

    override suspend fun symbols(request: com.example.api.showcase.paths.SymbolsOperation.Request): ApiOperationResult<RouteEcho> {
        symbolsCalls += request
        return symbolsHandler(request)
    }

    fun resetMock() {
        plainCalls.clear()
        plainHandler = { error("No mock handler for plain") }
        encodedCalls.clear()
        encodedHandler = { error("No mock handler for encoded") }
        punctuationCalls.clear()
        punctuationHandler = { error("No mock handler for punctuation") }
        punctuationEncodedCalls.clear()
        punctuationEncodedHandler = { error("No mock handler for punctuationEncoded") }
        reservedCalls.clear()
        reservedHandler = { error("No mock handler for reserved") }
        quotedCalls.clear()
        quotedHandler = { error("No mock handler for quoted") }
        percentCalls.clear()
        percentHandler = { error("No mock handler for percent") }
        wildcardsCalls.clear()
        wildcardsHandler = { error("No mock handler for wildcards") }
        batchCalls.clear()
        batchHandler = { error("No mock handler for batch") }
        upperCalls.clear()
        upperHandler = { error("No mock handler for upper") }
        lowerCalls.clear()
        lowerHandler = { error("No mock handler for lower") }
        hyphenCalls.clear()
        hyphenHandler = { error("No mock handler for hyphen") }
        symbolsCalls.clear()
        symbolsHandler = { error("No mock handler for symbols") }
    }
}

class ShowcasePartialPathsApiMock : ShowcasePartialPathsApi {
    val itemCalls = mutableListOf<com.example.api.showcase.partialpaths.ItemOperation.Request>()

    var itemHandler: suspend (com.example.api.showcase.partialpaths.ItemOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for item")
    }

    override suspend fun item(request: com.example.api.showcase.partialpaths.ItemOperation.Request): ApiOperationResult<RouteEcho> {
        itemCalls += request
        return itemHandler(request)
    }

    val itemCancelCalls = mutableListOf<com.example.api.showcase.partialpaths.ItemCancelOperation.Request>()

    var itemCancelHandler: suspend (com.example.api.showcase.partialpaths.ItemCancelOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for itemCancel")
    }

    override suspend fun itemCancel(request: com.example.api.showcase.partialpaths.ItemCancelOperation.Request): ApiOperationResult<RouteEcho> {
        itemCancelCalls += request
        return itemCancelHandler(request)
    }

    val fileCalls = mutableListOf<com.example.api.showcase.partialpaths.FileOperation.Request>()

    var fileHandler: suspend (com.example.api.showcase.partialpaths.FileOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for `file`")
    }

    override suspend fun `file`(request: com.example.api.showcase.partialpaths.FileOperation.Request): ApiOperationResult<RouteEcho> {
        fileCalls += request
        return fileHandler(request)
    }

    val priceCalls = mutableListOf<com.example.api.showcase.partialpaths.PriceOperation.Request>()

    var priceHandler: suspend (com.example.api.showcase.partialpaths.PriceOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for price")
    }

    override suspend fun price(request: com.example.api.showcase.partialpaths.PriceOperation.Request): ApiOperationResult<RouteEcho> {
        priceCalls += request
        return priceHandler(request)
    }

    val rangeCalls = mutableListOf<com.example.api.showcase.partialpaths.RangeOperation.Request>()

    var rangeHandler: suspend (com.example.api.showcase.partialpaths.RangeOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for range")
    }

    override suspend fun range(request: com.example.api.showcase.partialpaths.RangeOperation.Request): ApiOperationResult<RouteEcho> {
        rangeCalls += request
        return rangeHandler(request)
    }

    fun resetMock() {
        itemCalls.clear()
        itemHandler = { error("No mock handler for item") }
        itemCancelCalls.clear()
        itemCancelHandler = { error("No mock handler for itemCancel") }
        fileCalls.clear()
        fileHandler = { error("No mock handler for `file`") }
        priceCalls.clear()
        priceHandler = { error("No mock handler for price") }
        rangeCalls.clear()
        rangeHandler = { error("No mock handler for range") }
    }
}

class ShowcaseNotesApiMock : ShowcaseNotesApi {
    val echoNotesCalls = mutableListOf<com.example.api.showcase.notes.EchoNotesOperation.Request>()

    var echoNotesHandler: suspend (com.example.api.showcase.notes.EchoNotesOperation.Request) -> ApiOperationResult<NotePair> = {
        error("No mock handler for echoNotes")
    }

    override suspend fun echoNotes(request: com.example.api.showcase.notes.EchoNotesOperation.Request): ApiOperationResult<NotePair> {
        echoNotesCalls += request
        return echoNotesHandler(request)
    }

    fun resetMock() {
        echoNotesCalls.clear()
        echoNotesHandler = { error("No mock handler for echoNotes") }
    }
}

class ShowcaseAgreementsApiMock : ShowcaseAgreementsApi {
    val createAgreementCalls = mutableListOf<com.example.api.showcase.agreements.CreateAgreementOperation.Request>()

    var createAgreementHandler: suspend (com.example.api.showcase.agreements.CreateAgreementOperation.Request) -> ApiOperationResult<Agreement> = {
        error("No mock handler for createAgreement")
    }

    override suspend fun createAgreement(request: com.example.api.showcase.agreements.CreateAgreementOperation.Request): ApiOperationResult<Agreement> {
        createAgreementCalls += request
        return createAgreementHandler(request)
    }

    val replaceAgreementsCalls = mutableListOf<com.example.api.showcase.agreements.ReplaceAgreementsOperation.Request>()

    var replaceAgreementsHandler: suspend (com.example.api.showcase.agreements.ReplaceAgreementsOperation.Request) -> ApiOperationResult<List<Agreement>> = {
        error("No mock handler for replaceAgreements")
    }

    override suspend fun replaceAgreements(request: com.example.api.showcase.agreements.ReplaceAgreementsOperation.Request): ApiOperationResult<List<Agreement>> {
        replaceAgreementsCalls += request
        return replaceAgreementsHandler(request)
    }

    fun resetMock() {
        createAgreementCalls.clear()
        createAgreementHandler = { error("No mock handler for createAgreement") }
        replaceAgreementsCalls.clear()
        replaceAgreementsHandler = { error("No mock handler for replaceAgreements") }
    }
}

class MetaInfoApiMock : MetaInfoApi {
    val getCalls = mutableListOf<com.example.api.meta.info.GetOperation.Request>()

    var getHandler: suspend (com.example.api.meta.info.GetOperation.Request) -> ApiOperationResult<ApiMeta> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(request: com.example.api.meta.info.GetOperation.Request): ApiOperationResult<ApiMeta> {
        getCalls += request
        return getHandler(request)
    }

    fun resetMock() {
        getCalls.clear()
        getHandler = { error("No mock handler for `get`") }
    }
}

class CatalogProductsApiMock : CatalogProductsApi {
    val listCategoriesCalls = mutableListOf<com.example.api.catalog.products.ListCategoriesOperation.Request>()

    var listCategoriesHandler: suspend (com.example.api.catalog.products.ListCategoriesOperation.Request) -> ApiOperationResult<List<ProductCategory>> = {
        error("No mock handler for listCategories")
    }

    override suspend fun listCategories(request: com.example.api.catalog.products.ListCategoriesOperation.Request): ApiOperationResult<List<ProductCategory>> {
        listCategoriesCalls += request
        return listCategoriesHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.catalog.products.GetOperation.Request>()

    var getHandler: suspend (com.example.api.catalog.products.GetOperation.Request) -> ApiOperationResult<Product> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(request: com.example.api.catalog.products.GetOperation.Request): ApiOperationResult<Product> {
        getCalls += request
        return getHandler(request)
    }

    fun resetMock() {
        listCategoriesCalls.clear()
        listCategoriesHandler = { error("No mock handler for listCategories") }
        getCalls.clear()
        getHandler = { error("No mock handler for `get`") }
    }
}

class TenantProjectApiMock : TenantProjectApi {
    val createCalls = mutableListOf<com.example.api.tenant.project.CreateOperation.Request>()

    var createHandler: suspend (com.example.api.tenant.project.CreateOperation.Request) -> ApiOperationResult<IdProject> = {
        error("No mock handler for create")
    }

    override suspend fun create(request: com.example.api.tenant.project.CreateOperation.Request): ApiOperationResult<IdProject> {
        createCalls += request
        return createHandler(request)
    }

    val updateCalls = mutableListOf<com.example.api.tenant.project.UpdateOperation.Request>()

    var updateHandler: suspend (com.example.api.tenant.project.UpdateOperation.Request) -> ApiOperationResult<IdProject> = {
        error("No mock handler for update")
    }

    override suspend fun update(request: com.example.api.tenant.project.UpdateOperation.Request): ApiOperationResult<IdProject> {
        updateCalls += request
        return updateHandler(request)
    }

    val deleteCalls = mutableListOf<com.example.api.tenant.project.DeleteOperation.Request>()

    var deleteHandler: suspend (com.example.api.tenant.project.DeleteOperation.Request) -> ApiResponse = {
        error("No mock handler for delete")
    }

    override suspend fun delete(request: com.example.api.tenant.project.DeleteOperation.Request): ApiResponse {
        deleteCalls += request
        return deleteHandler(request)
    }

    val listCalls = mutableListOf<com.example.api.tenant.project.ListOperation.Request>()

    var listHandler: suspend (com.example.api.tenant.project.ListOperation.Request) -> ApiOperationResult<List<IdentifiedProject>> = {
        error("No mock handler for list")
    }

    override suspend fun list(request: com.example.api.tenant.project.ListOperation.Request): ApiOperationResult<List<IdentifiedProject>> {
        listCalls += request
        return listHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.tenant.project.GetOperation.Request>()

    var getHandler: suspend (com.example.api.tenant.project.GetOperation.Request) -> ApiOperationResult<IdentifiedProject> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(request: com.example.api.tenant.project.GetOperation.Request): ApiOperationResult<IdentifiedProject> {
        getCalls += request
        return getHandler(request)
    }

    val archiveCalls = mutableListOf<com.example.api.tenant.project.ArchiveOperation.Request>()

    var archiveHandler: suspend (com.example.api.tenant.project.ArchiveOperation.Request) -> ApiOperationResult<IdObject> = {
        error("No mock handler for archive")
    }

    override suspend fun archive(request: com.example.api.tenant.project.ArchiveOperation.Request): ApiOperationResult<IdObject> {
        archiveCalls += request
        return archiveHandler(request)
    }

    fun resetMock() {
        createCalls.clear()
        createHandler = { error("No mock handler for create") }
        updateCalls.clear()
        updateHandler = { error("No mock handler for update") }
        deleteCalls.clear()
        deleteHandler = { error("No mock handler for delete") }
        listCalls.clear()
        listHandler = { error("No mock handler for list") }
        getCalls.clear()
        getHandler = { error("No mock handler for `get`") }
        archiveCalls.clear()
        archiveHandler = { error("No mock handler for archive") }
    }
}

class TenantProjectTaskApiMock : TenantProjectTaskApi {
    val createCalls = mutableListOf<com.example.api.tenant.projecttask.CreateOperation.Request>()

    var createHandler: suspend (com.example.api.tenant.projecttask.CreateOperation.Request) -> ApiOperationResult<IdTask> = {
        error("No mock handler for create")
    }

    override suspend fun create(request: com.example.api.tenant.projecttask.CreateOperation.Request): ApiOperationResult<IdTask> {
        createCalls += request
        return createHandler(request)
    }

    val patchCalls = mutableListOf<com.example.api.tenant.projecttask.PatchOperation.Request>()

    var patchHandler: suspend (com.example.api.tenant.projecttask.PatchOperation.Request) -> ApiOperationResult<IdTask> = {
        error("No mock handler for patch")
    }

    override suspend fun patch(request: com.example.api.tenant.projecttask.PatchOperation.Request): ApiOperationResult<IdTask> {
        patchCalls += request
        return patchHandler(request)
    }

    val listCalls = mutableListOf<com.example.api.tenant.projecttask.ListOperation.Request>()

    var listHandler: suspend (com.example.api.tenant.projecttask.ListOperation.Request) -> ApiOperationResult<PagedResults<IdentifiedTask>> = {
        error("No mock handler for list")
    }

    override suspend fun list(request: com.example.api.tenant.projecttask.ListOperation.Request): ApiOperationResult<PagedResults<IdentifiedTask>> {
        listCalls += request
        return listHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.tenant.projecttask.GetOperation.Request>()

    var getHandler: suspend (com.example.api.tenant.projecttask.GetOperation.Request) -> ApiOperationResult<IdentifiedTask> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(request: com.example.api.tenant.projecttask.GetOperation.Request): ApiOperationResult<IdentifiedTask> {
        getCalls += request
        return getHandler(request)
    }

    val completeCalls = mutableListOf<com.example.api.tenant.projecttask.CompleteOperation.Request>()

    var completeHandler: suspend (com.example.api.tenant.projecttask.CompleteOperation.Request) -> ApiOperationResult<IdObject> = {
        error("No mock handler for complete")
    }

    override suspend fun complete(request: com.example.api.tenant.projecttask.CompleteOperation.Request): ApiOperationResult<IdObject> {
        completeCalls += request
        return completeHandler(request)
    }

    data class GetNextPageForListOperationCall(
        val currentPage: PagedResults<IdentifiedTask>,
        val request: com.example.api.tenant.projecttask.ListOperation.Request,
    )
    val getNextPageForListOperationCalls = mutableListOf<GetNextPageForListOperationCall>()

    var getNextPageForListOperationHandler: suspend (
        PagedResults<IdentifiedTask>,
        com.example.api.tenant.projecttask.ListOperation.Request,
    ) -> ApiOperationResult<PagedResults<IdentifiedTask>> = { _, _ ->
        error("No mock handler for getNextPage")
    }

    override suspend fun getNextPage(currentPage: PagedResults<IdentifiedTask>, request: com.example.api.tenant.projecttask.ListOperation.Request): ApiOperationResult<PagedResults<IdentifiedTask>> {
        getNextPageForListOperationCalls += GetNextPageForListOperationCall(currentPage, request)
        return getNextPageForListOperationHandler(currentPage, request)
    }

    fun resetMock() {
        createCalls.clear()
        createHandler = { error("No mock handler for create") }
        patchCalls.clear()
        patchHandler = { error("No mock handler for patch") }
        listCalls.clear()
        listHandler = { error("No mock handler for list") }
        getNextPageForListOperationCalls.clear()
        getNextPageForListOperationHandler = { _, _ -> error("No mock handler for getNextPage") }
        getCalls.clear()
        getHandler = { error("No mock handler for `get`") }
        completeCalls.clear()
        completeHandler = { error("No mock handler for complete") }
    }
}

class ApiModulesMocks {
    lateinit var adminUserApi: AdminUserApiMock
    lateinit var adminRoleApi: AdminRoleApiMock
    lateinit var adminGroupApi: AdminGroupApiMock
    lateinit var adminConsentApi: AdminConsentApiMock
    lateinit var locationStructureApi: LocationStructureApiMock
    lateinit var showcaseSampleModelsApi: ShowcaseSampleModelsApiMock
    lateinit var showcaseTransportApi: ShowcaseTransportApiMock
    lateinit var showcaseEventStreamsApi: ShowcaseEventStreamsApiMock
    lateinit var showcaseWebSocketsApi: ShowcaseWebSocketsApiMock
    lateinit var showcaseParametersApi: ShowcaseParametersApiMock
    lateinit var showcaseRoutesApi: ShowcaseRoutesApiMock
    lateinit var showcasePathsApi: ShowcasePathsApiMock
    lateinit var showcasePartialPathsApi: ShowcasePartialPathsApiMock
    lateinit var showcaseNotesApi: ShowcaseNotesApiMock
    lateinit var showcaseAgreementsApi: ShowcaseAgreementsApiMock
    lateinit var metaInfoApi: MetaInfoApiMock
    lateinit var catalogProductsApi: CatalogProductsApiMock
    lateinit var tenantProjectApi: TenantProjectApiMock
    lateinit var tenantProjectTaskApi: TenantProjectTaskApiMock
    lateinit var adminModule: AdminApiModule
    lateinit var locationModule: LocationApiModule
    lateinit var showcaseModule: ShowcaseApiModule
    lateinit var metaModule: MetaApiModule
    lateinit var catalogModule: CatalogApiModule
    lateinit var tenantModule: TenantApiModule
    lateinit var apiModules: ApiModules

    fun setUp() {
        adminUserApi = AdminUserApiMock()
        adminRoleApi = AdminRoleApiMock()
        adminGroupApi = AdminGroupApiMock()
        adminConsentApi = AdminConsentApiMock()
        locationStructureApi = LocationStructureApiMock()
        showcaseSampleModelsApi = ShowcaseSampleModelsApiMock()
        showcaseTransportApi = ShowcaseTransportApiMock()
        showcaseEventStreamsApi = ShowcaseEventStreamsApiMock()
        showcaseWebSocketsApi = ShowcaseWebSocketsApiMock()
        showcaseParametersApi = ShowcaseParametersApiMock()
        showcaseRoutesApi = ShowcaseRoutesApiMock()
        showcasePathsApi = ShowcasePathsApiMock()
        showcasePartialPathsApi = ShowcasePartialPathsApiMock()
        showcaseNotesApi = ShowcaseNotesApiMock()
        showcaseAgreementsApi = ShowcaseAgreementsApiMock()
        metaInfoApi = MetaInfoApiMock()
        catalogProductsApi = CatalogProductsApiMock()
        tenantProjectApi = TenantProjectApiMock()
        tenantProjectTaskApi = TenantProjectTaskApiMock()
        adminModule = AdminApiModule(userApi = adminUserApi, roleApi = adminRoleApi, groupApi = adminGroupApi, consentApi = adminConsentApi)
        locationModule = LocationApiModule(structureApi = locationStructureApi)
        showcaseModule = ShowcaseApiModule(sampleModelsApi = showcaseSampleModelsApi, transportApi = showcaseTransportApi, eventStreamsApi = showcaseEventStreamsApi, webSocketsApi = showcaseWebSocketsApi, parametersApi = showcaseParametersApi, routesApi = showcaseRoutesApi, pathsApi = showcasePathsApi, partialPathsApi = showcasePartialPathsApi, notesApi = showcaseNotesApi, agreementsApi = showcaseAgreementsApi)
        metaModule = MetaApiModule(infoApi = metaInfoApi)
        catalogModule = CatalogApiModule(productsApi = catalogProductsApi)
        tenantModule = TenantApiModule(projectApi = tenantProjectApi, projectTaskApi = tenantProjectTaskApi)
        apiModules = ApiModules(adminModule = adminModule, locationModule = locationModule, showcaseModule = showcaseModule, metaModule = metaModule, catalogModule = catalogModule, tenantModule = tenantModule)
    }

    fun tearDown() {
        adminUserApi.resetMock()
        adminRoleApi.resetMock()
        adminGroupApi.resetMock()
        adminConsentApi.resetMock()
        locationStructureApi.resetMock()
        showcaseSampleModelsApi.resetMock()
        showcaseTransportApi.resetMock()
        showcaseEventStreamsApi.resetMock()
        showcaseWebSocketsApi.resetMock()
        showcaseParametersApi.resetMock()
        showcaseRoutesApi.resetMock()
        showcasePathsApi.resetMock()
        showcasePartialPathsApi.resetMock()
        showcaseNotesApi.resetMock()
        showcaseAgreementsApi.resetMock()
        metaInfoApi.resetMock()
        catalogProductsApi.resetMock()
        tenantProjectApi.resetMock()
        tenantProjectTaskApi.resetMock()
    }
}

/**
 * A message channel for tests: it records the client messages sent through it in [sent], while [emit] and
 * [close] play the server's side.
 */
class TestMessageChannel<C : Any, S : Any> : MessageChannel<C, S> {
    private val messages = Channel<S>(Channel.UNLIMITED)
    private val sentMessages = MutableStateFlow(emptyList<C>())
    private val ending = MutableStateFlow<MessageChannelClosedException?>(null)

    /** The client messages sent so far, in order. */
    val sent: List<C>
        get() = sentMessages.value

    override val incoming: Flow<S> =
        flow {
            for (message in messages) emit(message)
            ending.value?.takeIf { it.code != 1000 }?.let { throw it }
        }

    override suspend fun send(message: C) {
        ending.value?.let { throw it }
        sentMessages.update { it + message }
    }

    override fun close() = close(1000)

    /** Delivers a server message to [incoming]. */
    fun emit(message: S) {
        check(messages.trySend(message).isSuccess) { "The message channel is closed" }
    }

    /** Closes the channel as the server would: `1000` completes [incoming] and any other code fails it. */
    fun close(
        code: Int,
        reason: String = "",
    ) {
        if (ending.compareAndSet(null, MessageChannelClosedException(code, reason))) messages.close()
    }
}
