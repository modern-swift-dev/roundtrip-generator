// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.testing

import com.example.api.AdminApiModule
import com.example.api.ApiError
import com.example.api.ApiModules
import com.example.api.ApiOperationResult
import com.example.api.ApiProgress
import com.example.api.ApiResponse
import com.example.api.ApiUploadSource
import com.example.api.CatalogApiModule
import com.example.api.IdObject
import com.example.api.LocationApiModule
import com.example.api.MessageChannel
import com.example.api.MessageChannelClosedException
import com.example.api.MetaApiModule
import com.example.api.MultipartBody
import com.example.api.PagedResults
import com.example.api.ShowcaseApiModule
import com.example.api.StreamMessage
import com.example.api.StructureType
import com.example.api.TenantApiModule
import com.example.api.admin.consent.AdminConsentApi
import com.example.api.admin.consent.models.Consent
import com.example.api.admin.consent.models.IdConsent
import com.example.api.admin.consent.models.IdentifiedConsent
import com.example.api.admin.consent.models.PatchedConsent
import com.example.api.admin.group.AdminGroupApi
import com.example.api.admin.group.models.Group
import com.example.api.admin.group.models.IdGroup
import com.example.api.admin.group.models.IdentifiedGroup
import com.example.api.admin.group.models.PatchedGroup
import com.example.api.admin.role.AdminRoleApi
import com.example.api.admin.role.models.IdRole
import com.example.api.admin.role.models.IdentifiedRole
import com.example.api.admin.role.models.PatchedRole
import com.example.api.admin.role.models.Role
import com.example.api.admin.user.AdminUserApi
import com.example.api.admin.user.models.IdUser
import com.example.api.admin.user.models.IdentifiedUser
import com.example.api.admin.user.models.PatchedUser
import com.example.api.admin.user.models.User
import com.example.api.catalog.products.CatalogProductsApi
import com.example.api.catalog.products.models.Product
import com.example.api.catalog.shared.ProductCategory
import com.example.api.location.structure.LocationStructureApi
import com.example.api.location.structure.models.IdStructure
import com.example.api.location.structure.models.IdentifiedStructure
import com.example.api.location.structure.models.PatchedStructure
import com.example.api.location.structure.models.Structure
import com.example.api.meta.info.MetaInfoApi
import com.example.api.meta.shared.ApiMeta
import com.example.api.showcase.agreements.ShowcaseAgreementsApi
import com.example.api.showcase.agreements.models.Agreement
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsApi
import com.example.api.showcase.eventstreams.models.ReportRequest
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
import com.example.api.showcase.samplemodels.models.SampleScore
import com.example.api.showcase.shared.NotificationEnvelope
import com.example.api.showcase.shared.SampleVisibility
import com.example.api.showcase.transport.ShowcaseTransportApi
import com.example.api.showcase.transport.models.DeleteReceiptRequest
import com.example.api.showcase.transport.models.UploadReceipt
import com.example.api.showcase.websockets.ShowcaseWebSocketsApi
import com.example.api.tenant.project.TenantProjectApi
import com.example.api.tenant.project.models.IdProject
import com.example.api.tenant.project.models.IdentifiedProject
import com.example.api.tenant.project.models.Project
import com.example.api.tenant.projecttask.TenantProjectTaskApi
import com.example.api.tenant.projecttask.models.CompleteTaskRequest
import com.example.api.tenant.projecttask.models.IdTask
import com.example.api.tenant.projecttask.models.IdentifiedTask
import com.example.api.tenant.projecttask.models.PatchedTask
import com.example.api.tenant.projecttask.models.Task
import com.example.api.tenant.shared.TenantStatus
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
import kotlinx.datetime.LocalDate
import kotlinx.datetime.LocalTime
import kotlin.time.Instant

class AdminUserApiMock : AdminUserApi {
    val createCalls = mutableListOf<com.example.api.admin.user.CreateOperation.Request>()

    var createHandler: suspend (com.example.api.admin.user.CreateOperation.Request) -> ApiOperationResult<IdUser> = {
        error("No mock handler for create")
    }

    override suspend fun create(
        body: User,
    ): ApiOperationResult<IdUser> {
            val request = com.example.api.admin.user.CreateOperation.Request(body = body)
        this.createCalls += request
        return this.createHandler(request)
    }

    val updateCalls = mutableListOf<com.example.api.admin.user.UpdateOperation.Request>()

    var updateHandler: suspend (com.example.api.admin.user.UpdateOperation.Request) -> ApiOperationResult<IdUser> = {
        error("No mock handler for update")
    }

    override suspend fun update(
        userId: Long,
        body: User,
    ): ApiOperationResult<IdUser> {
            val request = com.example.api.admin.user.UpdateOperation.Request(userId = userId, body = body)
        this.updateCalls += request
        return this.updateHandler(request)
    }

    val patchCalls = mutableListOf<com.example.api.admin.user.PatchOperation.Request>()

    var patchHandler: suspend (com.example.api.admin.user.PatchOperation.Request) -> ApiOperationResult<IdUser> = {
        error("No mock handler for patch")
    }

    override suspend fun patch(
        userId: Long,
        body: PatchedUser,
    ): ApiOperationResult<IdUser> {
            val request = com.example.api.admin.user.PatchOperation.Request(userId = userId, body = body)
        this.patchCalls += request
        return this.patchHandler(request)
    }

    val deleteCalls = mutableListOf<com.example.api.admin.user.DeleteOperation.Request>()

    var deleteHandler: suspend (com.example.api.admin.user.DeleteOperation.Request) -> ApiResponse = {
        error("No mock handler for delete")
    }

    override suspend fun delete(
        userId: Long,
    ): ApiResponse {
            val request = com.example.api.admin.user.DeleteOperation.Request(userId = userId)
        this.deleteCalls += request
        return this.deleteHandler(request)
    }

    val listCalls = mutableListOf<com.example.api.admin.user.ListOperation.Request>()

    var listHandler: suspend (com.example.api.admin.user.ListOperation.Request) -> ApiOperationResult<PagedResults<IdentifiedUser>> = {
        error("No mock handler for list")
    }

    override suspend fun list(
        text: String?,
    ): ApiOperationResult<PagedResults<IdentifiedUser>> {
            val request = com.example.api.admin.user.ListOperation.Request(text = text)
        this.listCalls += request
        return this.listHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.admin.user.GetOperation.Request>()

    var getHandler: suspend (com.example.api.admin.user.GetOperation.Request) -> ApiOperationResult<IdentifiedUser> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(
        userId: Long,
    ): ApiOperationResult<IdentifiedUser> {
            val request = com.example.api.admin.user.GetOperation.Request(userId = userId)
        this.getCalls += request
        return this.getHandler(request)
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

    override suspend fun getNextPageForListOperation(
        currentPage: PagedResults<IdentifiedUser>,
        text: String?,
    ): ApiOperationResult<PagedResults<IdentifiedUser>> {
        val request = com.example.api.admin.user.ListOperation.Request(text = text)
        this.getNextPageForListOperationCalls += GetNextPageForListOperationCall(currentPage, request)
        return this.getNextPageForListOperationHandler(currentPage, request)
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

    override suspend fun create(
        body: Role,
    ): ApiOperationResult<IdRole> {
            val request = com.example.api.admin.role.CreateOperation.Request(body = body)
        this.createCalls += request
        return this.createHandler(request)
    }

    val updateCalls = mutableListOf<com.example.api.admin.role.UpdateOperation.Request>()

    var updateHandler: suspend (com.example.api.admin.role.UpdateOperation.Request) -> ApiOperationResult<IdRole> = {
        error("No mock handler for update")
    }

    override suspend fun update(
        roleId: Long,
        body: Role,
    ): ApiOperationResult<IdRole> {
            val request = com.example.api.admin.role.UpdateOperation.Request(roleId = roleId, body = body)
        this.updateCalls += request
        return this.updateHandler(request)
    }

    val patchCalls = mutableListOf<com.example.api.admin.role.PatchOperation.Request>()

    var patchHandler: suspend (com.example.api.admin.role.PatchOperation.Request) -> ApiOperationResult<IdRole> = {
        error("No mock handler for patch")
    }

    override suspend fun patch(
        roleId: Long,
        body: PatchedRole,
    ): ApiOperationResult<IdRole> {
            val request = com.example.api.admin.role.PatchOperation.Request(roleId = roleId, body = body)
        this.patchCalls += request
        return this.patchHandler(request)
    }

    val deleteCalls = mutableListOf<com.example.api.admin.role.DeleteOperation.Request>()

    var deleteHandler: suspend (com.example.api.admin.role.DeleteOperation.Request) -> ApiResponse = {
        error("No mock handler for delete")
    }

    override suspend fun delete(
        roleId: Long,
    ): ApiResponse {
            val request = com.example.api.admin.role.DeleteOperation.Request(roleId = roleId)
        this.deleteCalls += request
        return this.deleteHandler(request)
    }

    val listCalls = mutableListOf<com.example.api.admin.role.ListOperation.Request>()

    var listHandler: suspend (com.example.api.admin.role.ListOperation.Request) -> ApiOperationResult<PagedResults<IdentifiedRole>> = {
        error("No mock handler for list")
    }

    override suspend fun list(
        text: String?,
    ): ApiOperationResult<PagedResults<IdentifiedRole>> {
            val request = com.example.api.admin.role.ListOperation.Request(text = text)
        this.listCalls += request
        return this.listHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.admin.role.GetOperation.Request>()

    var getHandler: suspend (com.example.api.admin.role.GetOperation.Request) -> ApiOperationResult<IdentifiedRole> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(
        roleId: Long,
    ): ApiOperationResult<IdentifiedRole> {
            val request = com.example.api.admin.role.GetOperation.Request(roleId = roleId)
        this.getCalls += request
        return this.getHandler(request)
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

    override suspend fun getNextPageForListOperation(
        currentPage: PagedResults<IdentifiedRole>,
        text: String?,
    ): ApiOperationResult<PagedResults<IdentifiedRole>> {
        val request = com.example.api.admin.role.ListOperation.Request(text = text)
        this.getNextPageForListOperationCalls += GetNextPageForListOperationCall(currentPage, request)
        return this.getNextPageForListOperationHandler(currentPage, request)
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

    override suspend fun create(
        body: Group,
    ): ApiOperationResult<IdGroup> {
            val request = com.example.api.admin.group.CreateOperation.Request(body = body)
        this.createCalls += request
        return this.createHandler(request)
    }

    val updateCalls = mutableListOf<com.example.api.admin.group.UpdateOperation.Request>()

    var updateHandler: suspend (com.example.api.admin.group.UpdateOperation.Request) -> ApiOperationResult<IdGroup> = {
        error("No mock handler for update")
    }

    override suspend fun update(
        groupId: Long,
        body: Group,
    ): ApiOperationResult<IdGroup> {
            val request = com.example.api.admin.group.UpdateOperation.Request(groupId = groupId, body = body)
        this.updateCalls += request
        return this.updateHandler(request)
    }

    val patchCalls = mutableListOf<com.example.api.admin.group.PatchOperation.Request>()

    var patchHandler: suspend (com.example.api.admin.group.PatchOperation.Request) -> ApiOperationResult<IdGroup> = {
        error("No mock handler for patch")
    }

    override suspend fun patch(
        groupId: Long,
        body: PatchedGroup,
    ): ApiOperationResult<IdGroup> {
            val request = com.example.api.admin.group.PatchOperation.Request(groupId = groupId, body = body)
        this.patchCalls += request
        return this.patchHandler(request)
    }

    val deleteCalls = mutableListOf<com.example.api.admin.group.DeleteOperation.Request>()

    var deleteHandler: suspend (com.example.api.admin.group.DeleteOperation.Request) -> ApiResponse = {
        error("No mock handler for delete")
    }

    override suspend fun delete(
        groupId: Long,
    ): ApiResponse {
            val request = com.example.api.admin.group.DeleteOperation.Request(groupId = groupId)
        this.deleteCalls += request
        return this.deleteHandler(request)
    }

    val listCalls = mutableListOf<com.example.api.admin.group.ListOperation.Request>()

    var listHandler: suspend (com.example.api.admin.group.ListOperation.Request) -> ApiOperationResult<PagedResults<IdentifiedGroup>> = {
        error("No mock handler for list")
    }

    override suspend fun list(
        text: String?,
    ): ApiOperationResult<PagedResults<IdentifiedGroup>> {
            val request = com.example.api.admin.group.ListOperation.Request(text = text)
        this.listCalls += request
        return this.listHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.admin.group.GetOperation.Request>()

    var getHandler: suspend (com.example.api.admin.group.GetOperation.Request) -> ApiOperationResult<IdentifiedGroup> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(
        groupId: Long,
    ): ApiOperationResult<IdentifiedGroup> {
            val request = com.example.api.admin.group.GetOperation.Request(groupId = groupId)
        this.getCalls += request
        return this.getHandler(request)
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

    override suspend fun getNextPageForListOperation(
        currentPage: PagedResults<IdentifiedGroup>,
        text: String?,
    ): ApiOperationResult<PagedResults<IdentifiedGroup>> {
        val request = com.example.api.admin.group.ListOperation.Request(text = text)
        this.getNextPageForListOperationCalls += GetNextPageForListOperationCall(currentPage, request)
        return this.getNextPageForListOperationHandler(currentPage, request)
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

    override suspend fun create(
        body: Consent,
    ): ApiOperationResult<IdConsent> {
            val request = com.example.api.admin.consent.CreateOperation.Request(body = body)
        this.createCalls += request
        return this.createHandler(request)
    }

    val patchCalls = mutableListOf<com.example.api.admin.consent.PatchOperation.Request>()

    var patchHandler: suspend (com.example.api.admin.consent.PatchOperation.Request) -> ApiOperationResult<IdConsent> = {
        error("No mock handler for patch")
    }

    override suspend fun patch(
        consentId: String,
        body: PatchedConsent,
    ): ApiOperationResult<IdConsent> {
            val request = com.example.api.admin.consent.PatchOperation.Request(consentId = consentId, body = body)
        this.patchCalls += request
        return this.patchHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.admin.consent.GetOperation.Request>()

    var getHandler: suspend (com.example.api.admin.consent.GetOperation.Request) -> ApiOperationResult<IdentifiedConsent> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(
        consentId: String,
    ): ApiOperationResult<IdentifiedConsent> {
            val request = com.example.api.admin.consent.GetOperation.Request(consentId = consentId)
        this.getCalls += request
        return this.getHandler(request)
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

    override suspend fun create(
        body: Structure,
    ): ApiOperationResult<IdStructure> {
            val request = com.example.api.location.structure.CreateOperation.Request(body = body)
        this.createCalls += request
        return this.createHandler(request)
    }

    val updateCalls = mutableListOf<com.example.api.location.structure.UpdateOperation.Request>()

    var updateHandler: suspend (com.example.api.location.structure.UpdateOperation.Request) -> ApiOperationResult<IdStructure> = {
        error("No mock handler for update")
    }

    override suspend fun update(
        structureId: Long,
        body: Structure,
    ): ApiOperationResult<IdStructure> {
            val request = com.example.api.location.structure.UpdateOperation.Request(structureId = structureId, body = body)
        this.updateCalls += request
        return this.updateHandler(request)
    }

    val patchCalls = mutableListOf<com.example.api.location.structure.PatchOperation.Request>()

    var patchHandler: suspend (com.example.api.location.structure.PatchOperation.Request) -> ApiOperationResult<IdStructure> = {
        error("No mock handler for patch")
    }

    override suspend fun patch(
        structureId: Long,
        body: PatchedStructure,
    ): ApiOperationResult<IdStructure> {
            val request = com.example.api.location.structure.PatchOperation.Request(structureId = structureId, body = body)
        this.patchCalls += request
        return this.patchHandler(request)
    }

    val deleteCalls = mutableListOf<com.example.api.location.structure.DeleteOperation.Request>()

    var deleteHandler: suspend (com.example.api.location.structure.DeleteOperation.Request) -> ApiResponse = {
        error("No mock handler for delete")
    }

    override suspend fun delete(
        structureId: Long,
    ): ApiResponse {
            val request = com.example.api.location.structure.DeleteOperation.Request(structureId = structureId)
        this.deleteCalls += request
        return this.deleteHandler(request)
    }

    val listCalls = mutableListOf<com.example.api.location.structure.ListOperation.Request>()

    var listHandler: suspend (com.example.api.location.structure.ListOperation.Request) -> ApiOperationResult<PagedResults<IdentifiedStructure>> = {
        error("No mock handler for list")
    }

    override suspend fun list(
        text: String?,
        type: List<StructureType>,
    ): ApiOperationResult<PagedResults<IdentifiedStructure>> {
            val request = com.example.api.location.structure.ListOperation.Request(text = text, type = type)
        this.listCalls += request
        return this.listHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.location.structure.GetOperation.Request>()

    var getHandler: suspend (com.example.api.location.structure.GetOperation.Request) -> ApiOperationResult<IdentifiedStructure> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(
        structureId: Long,
    ): ApiOperationResult<IdentifiedStructure> {
            val request = com.example.api.location.structure.GetOperation.Request(structureId = structureId)
        this.getCalls += request
        return this.getHandler(request)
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

    override suspend fun getNextPageForListOperation(
        currentPage: PagedResults<IdentifiedStructure>,
        text: String?,
        type: List<StructureType>,
    ): ApiOperationResult<PagedResults<IdentifiedStructure>> {
        val request = com.example.api.location.structure.ListOperation.Request(text = text, type = type)
        this.getNextPageForListOperationCalls += GetNextPageForListOperationCall(currentPage, request)
        return this.getNextPageForListOperationHandler(currentPage, request)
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

    override suspend fun getMatrix(
        matrixId: String,
        visible: Boolean,
        visibility: SampleVisibility,
        scores: List<SampleScore>?,
        traceId: String?,
        sampleSession: String?,
        apiKey: String?,
    ): ApiOperationResult<PrimitiveMatrix> {
            val request = com.example.api.showcase.samplemodels.GetMatrixOperation.Request(matrixId = matrixId, visible = visible, visibility = visibility, scores = scores, traceId = traceId, sampleSession = sampleSession, apiKey = apiKey)
        this.getMatrixCalls += request
        return this.getMatrixHandler(request)
    }

    val createNotificationCalls = mutableListOf<com.example.api.showcase.samplemodels.CreateNotificationOperation.Request>()

    var createNotificationHandler: suspend (com.example.api.showcase.samplemodels.CreateNotificationOperation.Request) -> ApiOperationResult<NotificationEnvelope> = {
        error("No mock handler for createNotification")
    }

    override suspend fun createNotification(
        idempotencyKey: String?,
        apiKey: String?,
        body: NotificationEnvelope,
    ): ApiOperationResult<NotificationEnvelope> {
            val request = com.example.api.showcase.samplemodels.CreateNotificationOperation.Request(idempotencyKey = idempotencyKey, apiKey = apiKey, body = body)
        this.createNotificationCalls += request
        return this.createNotificationHandler(request)
    }

    val followRuntimeUrlCalls = mutableListOf<com.example.api.showcase.samplemodels.FollowRuntimeUrlOperation.Request>()

    var followRuntimeUrlHandler: suspend (com.example.api.showcase.samplemodels.FollowRuntimeUrlOperation.Request) -> ApiOperationResult<PagedResults<PrimitiveMatrix>> = {
        error("No mock handler for followRuntimeUrl")
    }

    override suspend fun followRuntimeUrl(
        requestUrl: String,
        traceId: String?,
        sampleSession: String?,
        apiKey: String?,
    ): ApiOperationResult<PagedResults<PrimitiveMatrix>> {
            val request = com.example.api.showcase.samplemodels.FollowRuntimeUrlOperation.Request(requestUrl = requestUrl, traceId = traceId, sampleSession = sampleSession, apiKey = apiKey)
        this.followRuntimeUrlCalls += request
        return this.followRuntimeUrlHandler(request)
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

    override suspend fun getNextPageForFollowRuntimeUrlOperation(
        currentPage: PagedResults<PrimitiveMatrix>,
        requestUrl: String,
        traceId: String?,
        sampleSession: String?,
        apiKey: String?,
    ): ApiOperationResult<PagedResults<PrimitiveMatrix>> {
        val request = com.example.api.showcase.samplemodels.FollowRuntimeUrlOperation.Request(requestUrl = requestUrl, traceId = traceId, sampleSession = sampleSession, apiKey = apiKey)
        this.getNextPageForFollowRuntimeUrlOperationCalls += GetNextPageForFollowRuntimeUrlOperationCall(currentPage, request)
        return this.getNextPageForFollowRuntimeUrlOperationHandler(currentPage, request)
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
        compress: Boolean?,
        apiKey: String?,
        body: MultipartBody,
        progress: ApiProgress?,
    ): ApiOperationResult<UploadReceipt> {
        val request = com.example.api.showcase.transport.UploadMultipartOperation.Request(compress = compress, apiKey = apiKey, body = body)
        this.uploadMultipartCalls += UploadMultipartOperationCall(request, progress)
        return this.uploadMultipartHandler(request, progress)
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
        apiKey: String?,
        body: ApiUploadSource,
        progress: ApiProgress?,
    ): ApiOperationResult<UploadReceipt> {
        val request = com.example.api.showcase.transport.UploadFileOperation.Request(apiKey = apiKey, body = body)
        this.uploadFileCalls += UploadFileOperationCall(request, progress)
        return this.uploadFileHandler(request, progress)
    }

    data class UploadBinaryOperationCall(
        val request: com.example.api.showcase.transport.UploadBinaryOperation.Request,
        val progress: ApiProgress?,
    )
    val uploadBinaryCalls = mutableListOf<UploadBinaryOperationCall>()

    var uploadBinaryHandler: suspend (com.example.api.showcase.transport.UploadBinaryOperation.Request, ApiProgress?) -> ApiResponse = { _, _ ->
        error("No mock handler for uploadBinary")
    }

    override suspend fun uploadBinary(
        contentMd5: String?,
        apiKey: String?,
        body: ByteArray,
        progress: ApiProgress?,
    ): ApiResponse {
        val request = com.example.api.showcase.transport.UploadBinaryOperation.Request(contentMd5 = contentMd5, apiKey = apiKey, body = body)
        this.uploadBinaryCalls += UploadBinaryOperationCall(request, progress)
        return this.uploadBinaryHandler(request, progress)
    }

    data class UploadImageOperationCall(
        val request: com.example.api.showcase.transport.UploadImageOperation.Request,
        val progress: ApiProgress?,
    )
    val uploadImageCalls = mutableListOf<UploadImageOperationCall>()

    var uploadImageHandler: suspend (com.example.api.showcase.transport.UploadImageOperation.Request, ApiProgress?) -> ApiOperationResult<UploadReceipt> = { _, _ ->
        error("No mock handler for uploadImage")
    }

    override suspend fun uploadImage(
        apiKey: String?,
        contentType: String,
        body: ByteArray,
        progress: ApiProgress?,
    ): ApiOperationResult<UploadReceipt> {
        val request = com.example.api.showcase.transport.UploadImageOperation.Request(apiKey = apiKey, contentType = contentType, body = body)
        this.uploadImageCalls += UploadImageOperationCall(request, progress)
        return this.uploadImageHandler(request, progress)
    }

    val deleteWithBodyCalls = mutableListOf<com.example.api.showcase.transport.DeleteWithBodyOperation.Request>()

    var deleteWithBodyHandler: suspend (com.example.api.showcase.transport.DeleteWithBodyOperation.Request) -> ApiOperationResult<UploadReceipt> = {
        error("No mock handler for deleteWithBody")
    }

    override suspend fun deleteWithBody(
        apiKey: String?,
        body: DeleteReceiptRequest,
    ): ApiOperationResult<UploadReceipt> {
            val request = com.example.api.showcase.transport.DeleteWithBodyOperation.Request(apiKey = apiKey, body = body)
        this.deleteWithBodyCalls += request
        return this.deleteWithBodyHandler(request)
    }

    fun resetMock() {
        uploadMultipartCalls.clear()
        uploadMultipartHandler = { _, _ -> error("No mock handler for uploadMultipart") }
        uploadFileCalls.clear()
        uploadFileHandler = { _, _ -> error("No mock handler for uploadFile") }
        uploadBinaryCalls.clear()
        uploadBinaryHandler = { _, _ -> error("No mock handler for uploadBinary") }
        uploadImageCalls.clear()
        uploadImageHandler = { _, _ -> error("No mock handler for uploadImage") }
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
        channel: String?,
        lastEventId: String?,
    ): Flow<StreamMessage<com.example.api.showcase.eventstreams.WatchNotificationsOperation.Event>> {
            val request = com.example.api.showcase.eventstreams.WatchNotificationsOperation.Request(channel = channel, lastEventId = lastEventId)
        this.watchNotificationsCalls += request
        return this.watchNotificationsHandler(request)
    }

    val generateReportCalls = mutableListOf<com.example.api.showcase.eventstreams.GenerateReportOperation.Request>()

    var generateReportHandler: (com.example.api.showcase.eventstreams.GenerateReportOperation.Request) -> Flow<com.example.api.showcase.eventstreams.GenerateReportOperation.Event> = {
        error("No mock handler for generateReport")
    }

    override fun generateReport(
        apiKey: String?,
        body: ReportRequest,
    ): Flow<com.example.api.showcase.eventstreams.GenerateReportOperation.Event> {
            val request = com.example.api.showcase.eventstreams.GenerateReportOperation.Request(apiKey = apiKey, body = body)
        this.generateReportCalls += request
        return this.generateReportHandler(request)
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
        roomId: String,
        nickname: String?,
        clientVersion: String?,
        apiKey: String?,
    ): MessageChannel<com.example.api.showcase.websockets.ChatOperation.ClientMessage, com.example.api.showcase.websockets.ChatOperation.ServerMessage> {
            val request = com.example.api.showcase.websockets.ChatOperation.Request(roomId = roomId, nickname = nickname, clientVersion = clientVersion, apiKey = apiKey)
        this.chatCalls += request
        return this.chatHandler(request)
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

    override suspend fun echoDates(
        pathDay: LocalDate,
        pathInstant: Instant,
        queryDay: LocalDate,
        queryInstant: Instant?,
        headerDay: LocalDate?,
        headerInstant: Instant,
        cookieDay: LocalDate,
        cookieInstant: Instant?,
    ): ApiOperationResult<DateEcho> {
            val request = com.example.api.showcase.parameters.EchoDatesOperation.Request(pathDay = pathDay, pathInstant = pathInstant, queryDay = queryDay, queryInstant = queryInstant, headerDay = headerDay, headerInstant = headerInstant, cookieDay = cookieDay, cookieInstant = cookieInstant)
        this.echoDatesCalls += request
        return this.echoDatesHandler(request)
    }

    val echoValuesCalls = mutableListOf<com.example.api.showcase.parameters.EchoValuesOperation.Request>()

    var echoValuesHandler: suspend (com.example.api.showcase.parameters.EchoValuesOperation.Request) -> ApiOperationResult<ValueEcho> = {
        error("No mock handler for echoValues")
    }

    override suspend fun echoValues(
        pathNumbers: List<Long>,
        count: Int,
        signed: Int?,
        unsigned: UInt?,
        wide: ULong?,
        whole: Long?,
        flag: Boolean?,
        visibility: SampleVisibility?,
        text: String?,
        filterName: String?,
        numbers: List<Long>?,
        unsignedNumbers: List<UInt>?,
        texts: List<String>?,
        defaulted: List<String>?,
        headerNumber: Int?,
        headerText: String?,
        headerNumbers: List<Long>?,
        headerTexts: List<String>?,
        cookieNumber: Int?,
        cookieNumbers: List<Long>?,
    ): ApiOperationResult<ValueEcho> {
            val request = com.example.api.showcase.parameters.EchoValuesOperation.Request(pathNumbers = pathNumbers, count = count, signed = signed, unsigned = unsigned, wide = wide, whole = whole, flag = flag, visibility = visibility, text = text, filterName = filterName, numbers = numbers, unsignedNumbers = unsignedNumbers, texts = texts, defaulted = defaulted, headerNumber = headerNumber, headerText = headerText, headerNumbers = headerNumbers, headerTexts = headerTexts, cookieNumber = cookieNumber, cookieNumbers = cookieNumbers)
        this.echoValuesCalls += request
        return this.echoValuesHandler(request)
    }

    val echoTimesCalls = mutableListOf<com.example.api.showcase.parameters.EchoTimesOperation.Request>()

    var echoTimesHandler: suspend (com.example.api.showcase.parameters.EchoTimesOperation.Request) -> ApiOperationResult<TimeEcho> = {
        error("No mock handler for echoTimes")
    }

    override suspend fun echoTimes(
        pathTime: LocalTime,
        queryTime: LocalTime,
        headerTime: LocalTime,
        cookieTime: LocalTime?,
        body: TimeEcho,
    ): ApiOperationResult<TimeEcho> {
            val request = com.example.api.showcase.parameters.EchoTimesOperation.Request(pathTime = pathTime, queryTime = queryTime, headerTime = headerTime, cookieTime = cookieTime, body = body)
        this.echoTimesCalls += request
        return this.echoTimesHandler(request)
    }

    val echoNamesCalls = mutableListOf<com.example.api.showcase.parameters.EchoNamesOperation.Request>()

    var echoNamesHandler: (com.example.api.showcase.parameters.EchoNamesOperation.Request) -> Flow<com.example.api.showcase.parameters.EchoNamesOperation.Event> = {
        error("No mock handler for echoNames")
    }

    override fun echoNames(
        service: String,
        values: List<String>,
        security: String,
        request: String?,
        eventStreams: String,
        client: String?,
        cookies: String,
        headers: String?,
        apiKey: String?,
    ): Flow<com.example.api.showcase.parameters.EchoNamesOperation.Event> {
            val request = com.example.api.showcase.parameters.EchoNamesOperation.Request(service = service, values = values, security = security, request = request, eventStreams = eventStreams, client = client, cookies = cookies, headers = headers, apiKey = apiKey)
        this.echoNamesCalls += request
        return this.echoNamesHandler(request)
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
        apiKey: String?,
        body: MultipartBody,
        progress: ApiProgress?,
    ): ApiOperationResult<List<String>> {
        val request = com.example.api.showcase.parameters.EchoPartsOperation.Request(apiKey = apiKey, body = body)
        this.echoPartsCalls += EchoPartsOperationCall(request, progress)
        return this.echoPartsHandler(request, progress)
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

    override suspend fun getUser(
        id: String,
    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.routes.GetUserOperation.Request(id = id)
        this.getUserCalls += request
        return this.getUserHandler(request)
    }

    val deleteUserCalls = mutableListOf<com.example.api.showcase.routes.DeleteUserOperation.Request>()

    var deleteUserHandler: suspend (com.example.api.showcase.routes.DeleteUserOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for deleteUser")
    }

    override suspend fun deleteUser(
        userId: String,
    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.routes.DeleteUserOperation.Request(userId = userId)
        this.deleteUserCalls += request
        return this.deleteUserHandler(request)
    }

    val listPostsCalls = mutableListOf<com.example.api.showcase.routes.ListPostsOperation.Request>()

    var listPostsHandler: suspend (com.example.api.showcase.routes.ListPostsOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for listPosts")
    }

    override suspend fun listPosts(
        userId: String,
    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.routes.ListPostsOperation.Request(userId = userId)
        this.listPostsCalls += request
        return this.listPostsHandler(request)
    }

    val getPostCalls = mutableListOf<com.example.api.showcase.routes.GetPostOperation.Request>()

    var getPostHandler: suspend (com.example.api.showcase.routes.GetPostOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for getPost")
    }

    override suspend fun getPost(
        owner: String,
        id: String,
    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.routes.GetPostOperation.Request(owner = owner, id = id)
        this.getPostCalls += request
        return this.getPostHandler(request)
    }

    val getMeCalls = mutableListOf<com.example.api.showcase.routes.GetMeOperation.Request>()

    var getMeHandler: suspend (com.example.api.showcase.routes.GetMeOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for getMe")
    }

    override suspend fun getMe(

    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.routes.GetMeOperation.Request()
        this.getMeCalls += request
        return this.getMeHandler(request)
    }

    val getMyTeamSectionCalls = mutableListOf<com.example.api.showcase.routes.GetMyTeamSectionOperation.Request>()

    var getMyTeamSectionHandler: suspend (com.example.api.showcase.routes.GetMyTeamSectionOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for getMyTeamSection")
    }

    override suspend fun getMyTeamSection(
        section: String,
    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.routes.GetMyTeamSectionOperation.Request(section = section)
        this.getMyTeamSectionCalls += request
        return this.getMyTeamSectionHandler(request)
    }

    val getTeamEntryCalls = mutableListOf<com.example.api.showcase.routes.GetTeamEntryOperation.Request>()

    var getTeamEntryHandler: suspend (com.example.api.showcase.routes.GetTeamEntryOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for getTeamEntry")
    }

    override suspend fun getTeamEntry(
        team: String,
        kind: String,
        entry: String,
    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.routes.GetTeamEntryOperation.Request(team = team, kind = kind, entry = entry)
        this.getTeamEntryCalls += request
        return this.getTeamEntryHandler(request)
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

    override suspend fun plain(

    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.paths.PlainOperation.Request()
        this.plainCalls += request
        return this.plainHandler(request)
    }

    val encodedCalls = mutableListOf<com.example.api.showcase.paths.EncodedOperation.Request>()

    var encodedHandler: suspend (com.example.api.showcase.paths.EncodedOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for encoded")
    }

    override suspend fun encoded(

    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.paths.EncodedOperation.Request()
        this.encodedCalls += request
        return this.encodedHandler(request)
    }

    val punctuationCalls = mutableListOf<com.example.api.showcase.paths.PunctuationOperation.Request>()

    var punctuationHandler: suspend (com.example.api.showcase.paths.PunctuationOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for punctuation")
    }

    override suspend fun punctuation(

    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.paths.PunctuationOperation.Request()
        this.punctuationCalls += request
        return this.punctuationHandler(request)
    }

    val punctuationEncodedCalls = mutableListOf<com.example.api.showcase.paths.PunctuationEncodedOperation.Request>()

    var punctuationEncodedHandler: suspend (com.example.api.showcase.paths.PunctuationEncodedOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for punctuationEncoded")
    }

    override suspend fun punctuationEncoded(

    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.paths.PunctuationEncodedOperation.Request()
        this.punctuationEncodedCalls += request
        return this.punctuationEncodedHandler(request)
    }

    val reservedCalls = mutableListOf<com.example.api.showcase.paths.ReservedOperation.Request>()

    var reservedHandler: suspend (com.example.api.showcase.paths.ReservedOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for reserved")
    }

    override suspend fun reserved(

    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.paths.ReservedOperation.Request()
        this.reservedCalls += request
        return this.reservedHandler(request)
    }

    val quotedCalls = mutableListOf<com.example.api.showcase.paths.QuotedOperation.Request>()

    var quotedHandler: suspend (com.example.api.showcase.paths.QuotedOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for quoted")
    }

    override suspend fun quoted(

    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.paths.QuotedOperation.Request()
        this.quotedCalls += request
        return this.quotedHandler(request)
    }

    val percentCalls = mutableListOf<com.example.api.showcase.paths.PercentOperation.Request>()

    var percentHandler: suspend (com.example.api.showcase.paths.PercentOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for percent")
    }

    override suspend fun percent(

    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.paths.PercentOperation.Request()
        this.percentCalls += request
        return this.percentHandler(request)
    }

    val wildcardsCalls = mutableListOf<com.example.api.showcase.paths.WildcardsOperation.Request>()

    var wildcardsHandler: suspend (com.example.api.showcase.paths.WildcardsOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for wildcards")
    }

    override suspend fun wildcards(

    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.paths.WildcardsOperation.Request()
        this.wildcardsCalls += request
        return this.wildcardsHandler(request)
    }

    val batchCalls = mutableListOf<com.example.api.showcase.paths.BatchOperation.Request>()

    var batchHandler: suspend (com.example.api.showcase.paths.BatchOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for batch")
    }

    override suspend fun batch(

    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.paths.BatchOperation.Request()
        this.batchCalls += request
        return this.batchHandler(request)
    }

    val upperCalls = mutableListOf<com.example.api.showcase.paths.UpperOperation.Request>()

    var upperHandler: suspend (com.example.api.showcase.paths.UpperOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for upper")
    }

    override suspend fun upper(

    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.paths.UpperOperation.Request()
        this.upperCalls += request
        return this.upperHandler(request)
    }

    val lowerCalls = mutableListOf<com.example.api.showcase.paths.LowerOperation.Request>()

    var lowerHandler: suspend (com.example.api.showcase.paths.LowerOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for lower")
    }

    override suspend fun lower(

    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.paths.LowerOperation.Request()
        this.lowerCalls += request
        return this.lowerHandler(request)
    }

    val hyphenCalls = mutableListOf<com.example.api.showcase.paths.HyphenOperation.Request>()

    var hyphenHandler: suspend (com.example.api.showcase.paths.HyphenOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for hyphen")
    }

    override suspend fun hyphen(
        userId: String,
    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.paths.HyphenOperation.Request(userId = userId)
        this.hyphenCalls += request
        return this.hyphenHandler(request)
    }

    val symbolsCalls = mutableListOf<com.example.api.showcase.paths.SymbolsOperation.Request>()

    var symbolsHandler: suspend (com.example.api.showcase.paths.SymbolsOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for symbols")
    }

    override suspend fun symbols(
        groupId: String,
    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.paths.SymbolsOperation.Request(groupId = groupId)
        this.symbolsCalls += request
        return this.symbolsHandler(request)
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

    override suspend fun item(
        id: String,
    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.partialpaths.ItemOperation.Request(id = id)
        this.itemCalls += request
        return this.itemHandler(request)
    }

    val itemCancelCalls = mutableListOf<com.example.api.showcase.partialpaths.ItemCancelOperation.Request>()

    var itemCancelHandler: suspend (com.example.api.showcase.partialpaths.ItemCancelOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for itemCancel")
    }

    override suspend fun itemCancel(
        id: String,
    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.partialpaths.ItemCancelOperation.Request(id = id)
        this.itemCancelCalls += request
        return this.itemCancelHandler(request)
    }

    val fileCalls = mutableListOf<com.example.api.showcase.partialpaths.FileOperation.Request>()

    var fileHandler: suspend (com.example.api.showcase.partialpaths.FileOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for `file`")
    }

    override suspend fun `file`(
        name: String,
    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.partialpaths.FileOperation.Request(name = name)
        this.fileCalls += request
        return this.fileHandler(request)
    }

    val priceCalls = mutableListOf<com.example.api.showcase.partialpaths.PriceOperation.Request>()

    var priceHandler: suspend (com.example.api.showcase.partialpaths.PriceOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for price")
    }

    override suspend fun price(
        amount: String,
    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.partialpaths.PriceOperation.Request(amount = amount)
        this.priceCalls += request
        return this.priceHandler(request)
    }

    val rangeCalls = mutableListOf<com.example.api.showcase.partialpaths.RangeOperation.Request>()

    var rangeHandler: suspend (com.example.api.showcase.partialpaths.RangeOperation.Request) -> ApiOperationResult<RouteEcho> = {
        error("No mock handler for range")
    }

    override suspend fun range(
        low: String,
        high: String,
    ): ApiOperationResult<RouteEcho> {
            val request = com.example.api.showcase.partialpaths.RangeOperation.Request(low = low, high = high)
        this.rangeCalls += request
        return this.rangeHandler(request)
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

    override suspend fun echoNotes(
        body: NotePair,
    ): ApiOperationResult<NotePair> {
            val request = com.example.api.showcase.notes.EchoNotesOperation.Request(body = body)
        this.echoNotesCalls += request
        return this.echoNotesHandler(request)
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

    override suspend fun createAgreement(
        body: Agreement,
    ): ApiOperationResult<Agreement> {
            val request = com.example.api.showcase.agreements.CreateAgreementOperation.Request(body = body)
        this.createAgreementCalls += request
        return this.createAgreementHandler(request)
    }

    val replaceAgreementsCalls = mutableListOf<com.example.api.showcase.agreements.ReplaceAgreementsOperation.Request>()

    var replaceAgreementsHandler: suspend (com.example.api.showcase.agreements.ReplaceAgreementsOperation.Request) -> ApiOperationResult<List<Agreement>> = {
        error("No mock handler for replaceAgreements")
    }

    override suspend fun replaceAgreements(
        body: List<Agreement>,
    ): ApiOperationResult<List<Agreement>> {
            val request = com.example.api.showcase.agreements.ReplaceAgreementsOperation.Request(body = body)
        this.replaceAgreementsCalls += request
        return this.replaceAgreementsHandler(request)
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

    override suspend fun `get`(

    ): ApiOperationResult<ApiMeta> {
            val request = com.example.api.meta.info.GetOperation.Request()
        this.getCalls += request
        return this.getHandler(request)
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

    override suspend fun listCategories(

    ): ApiOperationResult<List<ProductCategory>> {
            val request = com.example.api.catalog.products.ListCategoriesOperation.Request()
        this.listCategoriesCalls += request
        return this.listCategoriesHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.catalog.products.GetOperation.Request>()

    var getHandler: suspend (com.example.api.catalog.products.GetOperation.Request) -> ApiOperationResult<Product> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(
        productId: String,
    ): ApiOperationResult<Product> {
            val request = com.example.api.catalog.products.GetOperation.Request(productId = productId)
        this.getCalls += request
        return this.getHandler(request)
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

    override suspend fun create(
        tenantId: String,
        body: Project,
    ): ApiOperationResult<IdProject> {
            val request = com.example.api.tenant.project.CreateOperation.Request(tenantId = tenantId, body = body)
        this.createCalls += request
        return this.createHandler(request)
    }

    val updateCalls = mutableListOf<com.example.api.tenant.project.UpdateOperation.Request>()

    var updateHandler: suspend (com.example.api.tenant.project.UpdateOperation.Request) -> ApiOperationResult<IdProject> = {
        error("No mock handler for update")
    }

    override suspend fun update(
        tenantId: String,
        projectId: String,
        body: Project,
    ): ApiOperationResult<IdProject> {
            val request = com.example.api.tenant.project.UpdateOperation.Request(tenantId = tenantId, projectId = projectId, body = body)
        this.updateCalls += request
        return this.updateHandler(request)
    }

    val deleteCalls = mutableListOf<com.example.api.tenant.project.DeleteOperation.Request>()

    var deleteHandler: suspend (com.example.api.tenant.project.DeleteOperation.Request) -> ApiResponse = {
        error("No mock handler for delete")
    }

    override suspend fun delete(
        tenantId: String,
        projectId: String,
    ): ApiResponse {
            val request = com.example.api.tenant.project.DeleteOperation.Request(tenantId = tenantId, projectId = projectId)
        this.deleteCalls += request
        return this.deleteHandler(request)
    }

    val listCalls = mutableListOf<com.example.api.tenant.project.ListOperation.Request>()

    var listHandler: suspend (com.example.api.tenant.project.ListOperation.Request) -> ApiOperationResult<List<IdentifiedProject>> = {
        error("No mock handler for list")
    }

    override suspend fun list(
        tenantId: String,
        status: List<TenantStatus>?,
        includeArchived: Boolean?,
    ): ApiOperationResult<List<IdentifiedProject>> {
            val request = com.example.api.tenant.project.ListOperation.Request(tenantId = tenantId, status = status, includeArchived = includeArchived)
        this.listCalls += request
        return this.listHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.tenant.project.GetOperation.Request>()

    var getHandler: suspend (com.example.api.tenant.project.GetOperation.Request) -> ApiOperationResult<IdentifiedProject> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(
        tenantId: String,
        projectId: String,
    ): ApiOperationResult<IdentifiedProject> {
            val request = com.example.api.tenant.project.GetOperation.Request(tenantId = tenantId, projectId = projectId)
        this.getCalls += request
        return this.getHandler(request)
    }

    val archiveCalls = mutableListOf<com.example.api.tenant.project.ArchiveOperation.Request>()

    var archiveHandler: suspend (com.example.api.tenant.project.ArchiveOperation.Request) -> ApiOperationResult<IdObject> = {
        error("No mock handler for archive")
    }

    override suspend fun archive(
        tenantId: String,
        projectId: String,
        cascade: Boolean?,
        idempotencyKey: String,
        apiKey: String?,
    ): ApiOperationResult<IdObject> {
            val request = com.example.api.tenant.project.ArchiveOperation.Request(tenantId = tenantId, projectId = projectId, cascade = cascade, idempotencyKey = idempotencyKey, apiKey = apiKey)
        this.archiveCalls += request
        return this.archiveHandler(request)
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

    override suspend fun create(
        tenantId: String,
        projectId: String,
        body: Task,
    ): ApiOperationResult<IdTask> {
            val request = com.example.api.tenant.projecttask.CreateOperation.Request(tenantId = tenantId, projectId = projectId, body = body)
        this.createCalls += request
        return this.createHandler(request)
    }

    val patchCalls = mutableListOf<com.example.api.tenant.projecttask.PatchOperation.Request>()

    var patchHandler: suspend (com.example.api.tenant.projecttask.PatchOperation.Request) -> ApiOperationResult<IdTask> = {
        error("No mock handler for patch")
    }

    override suspend fun patch(
        tenantId: String,
        projectId: String,
        taskId: String,
        body: PatchedTask,
    ): ApiOperationResult<IdTask> {
            val request = com.example.api.tenant.projecttask.PatchOperation.Request(tenantId = tenantId, projectId = projectId, taskId = taskId, body = body)
        this.patchCalls += request
        return this.patchHandler(request)
    }

    val listCalls = mutableListOf<com.example.api.tenant.projecttask.ListOperation.Request>()

    var listHandler: suspend (com.example.api.tenant.projecttask.ListOperation.Request) -> ApiOperationResult<PagedResults<IdentifiedTask>> = {
        error("No mock handler for list")
    }

    override suspend fun list(
        tenantId: String,
        projectId: String,
        done: Boolean?,
    ): ApiOperationResult<PagedResults<IdentifiedTask>> {
            val request = com.example.api.tenant.projecttask.ListOperation.Request(tenantId = tenantId, projectId = projectId, done = done)
        this.listCalls += request
        return this.listHandler(request)
    }

    val getCalls = mutableListOf<com.example.api.tenant.projecttask.GetOperation.Request>()

    var getHandler: suspend (com.example.api.tenant.projecttask.GetOperation.Request) -> ApiOperationResult<IdentifiedTask> = {
        error("No mock handler for `get`")
    }

    override suspend fun `get`(
        tenantId: String,
        projectId: String,
        taskId: String,
    ): ApiOperationResult<IdentifiedTask> {
            val request = com.example.api.tenant.projecttask.GetOperation.Request(tenantId = tenantId, projectId = projectId, taskId = taskId)
        this.getCalls += request
        return this.getHandler(request)
    }

    val completeCalls = mutableListOf<com.example.api.tenant.projecttask.CompleteOperation.Request>()

    var completeHandler: suspend (com.example.api.tenant.projecttask.CompleteOperation.Request) -> ApiOperationResult<IdObject> = {
        error("No mock handler for complete")
    }

    override suspend fun complete(
        tenantId: String,
        projectId: String,
        taskId: String,
        notify: Boolean?,
        apiKey: String?,
        body: CompleteTaskRequest,
    ): ApiOperationResult<IdObject> {
            val request = com.example.api.tenant.projecttask.CompleteOperation.Request(tenantId = tenantId, projectId = projectId, taskId = taskId, notify = notify, apiKey = apiKey, body = body)
        this.completeCalls += request
        return this.completeHandler(request)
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

    override suspend fun getNextPageForListOperation(
        currentPage: PagedResults<IdentifiedTask>,
        tenantId: String,
        projectId: String,
        done: Boolean?,
    ): ApiOperationResult<PagedResults<IdentifiedTask>> {
        val request = com.example.api.tenant.projecttask.ListOperation.Request(tenantId = tenantId, projectId = projectId, done = done)
        this.getNextPageForListOperationCalls += GetNextPageForListOperationCall(currentPage, request)
        return this.getNextPageForListOperationHandler(currentPage, request)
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
    private val sentMessages = mutableListOf<C>()

    @Volatile private var ending: MessageChannelClosedException? = null

    /** The client messages sent so far, in order. */
    val sent: List<C>
        get() = synchronized(sentMessages) { sentMessages.toList() }

    override val incoming: Flow<S> =
        flow {
            for (message in messages) emit(message)
            ending?.takeIf { it.code != 1000 }?.let { throw ApiError.Transport(it) }
        }

    override suspend fun send(message: C) {
        ending?.let { throw ApiError.Transport(it) }
        synchronized(sentMessages) { sentMessages += message }
    }

    override fun close() = close(1000)

    /** Delivers a server message to [incoming]. */
    fun emit(message: S) {
        check(messages.trySend(message).isSuccess) { "The message channel is closed" }
    }

    /** Closes the channel as the server would: `1000` completes [incoming] and any other code fails it. */
    @Synchronized
    fun close(
        code: Int,
        reason: String = "",
    ) {
        if (ending != null) return
        ending = MessageChannelClosedException(code, reason)
        messages.close()
    }
}
