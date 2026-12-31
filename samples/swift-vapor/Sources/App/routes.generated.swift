// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Vapor

public struct GeneratedApiServices: Sendable {
    public let adminUserService: any AdminUserService
    public let adminRoleService: any AdminRoleService
    public let adminGroupService: any AdminGroupService
    public let adminConsentService: any AdminConsentService
    public let locationStructureService: any LocationStructureService
    public let showcaseSampleModelsService: any ShowcaseSampleModelsService
    public let showcaseTransportService: any ShowcaseTransportService
    public let showcaseEventStreamsService: any ShowcaseEventStreamsService
    public let showcaseWebSocketsService: any ShowcaseWebSocketsService
    public let showcaseParametersService: any ShowcaseParametersService
    public let showcaseRoutesService: any ShowcaseRoutesService
    public let showcasePathsService: any ShowcasePathsService
    public let showcaseNotesService: any ShowcaseNotesService
    public let showcaseAgreementsService: any ShowcaseAgreementsService
    public let metaInfoService: any MetaInfoService
    public let tenantProjectService: any TenantProjectService
    public let tenantProjectTaskService: any TenantProjectTaskService
    public let v1CatalogProductsService: any V1CatalogProductsService
    public let v2CatalogProductsService: any V2CatalogProductsService
    public init(adminUserService: any AdminUserService, adminRoleService: any AdminRoleService, adminGroupService: any AdminGroupService, adminConsentService: any AdminConsentService, locationStructureService: any LocationStructureService, showcaseSampleModelsService: any ShowcaseSampleModelsService, showcaseTransportService: any ShowcaseTransportService, showcaseEventStreamsService: any ShowcaseEventStreamsService, showcaseWebSocketsService: any ShowcaseWebSocketsService, showcaseParametersService: any ShowcaseParametersService, showcaseRoutesService: any ShowcaseRoutesService, showcasePathsService: any ShowcasePathsService, showcaseNotesService: any ShowcaseNotesService, showcaseAgreementsService: any ShowcaseAgreementsService, metaInfoService: any MetaInfoService, tenantProjectService: any TenantProjectService, tenantProjectTaskService: any TenantProjectTaskService, v1CatalogProductsService: any V1CatalogProductsService, v2CatalogProductsService: any V2CatalogProductsService) {
        self.adminUserService = adminUserService
        self.adminRoleService = adminRoleService
        self.adminGroupService = adminGroupService
        self.adminConsentService = adminConsentService
        self.locationStructureService = locationStructureService
        self.showcaseSampleModelsService = showcaseSampleModelsService
        self.showcaseTransportService = showcaseTransportService
        self.showcaseEventStreamsService = showcaseEventStreamsService
        self.showcaseWebSocketsService = showcaseWebSocketsService
        self.showcaseParametersService = showcaseParametersService
        self.showcaseRoutesService = showcaseRoutesService
        self.showcasePathsService = showcasePathsService
        self.showcaseNotesService = showcaseNotesService
        self.showcaseAgreementsService = showcaseAgreementsService
        self.metaInfoService = metaInfoService
        self.tenantProjectService = tenantProjectService
        self.tenantProjectTaskService = tenantProjectTaskService
        self.v1CatalogProductsService = v1CatalogProductsService
        self.v2CatalogProductsService = v2CatalogProductsService
    }
    public static var notImplemented: GeneratedApiServices {
        GeneratedApiServices(
            adminUserService: NotImplementedAdminUserService(),
            adminRoleService: NotImplementedAdminRoleService(),
            adminGroupService: NotImplementedAdminGroupService(),
            adminConsentService: NotImplementedAdminConsentService(),
            locationStructureService: NotImplementedLocationStructureService(),
            showcaseSampleModelsService: NotImplementedShowcaseSampleModelsService(),
            showcaseTransportService: NotImplementedShowcaseTransportService(),
            showcaseEventStreamsService: NotImplementedShowcaseEventStreamsService(),
            showcaseWebSocketsService: NotImplementedShowcaseWebSocketsService(),
            showcaseParametersService: NotImplementedShowcaseParametersService(),
            showcaseRoutesService: NotImplementedShowcaseRoutesService(),
            showcasePathsService: NotImplementedShowcasePathsService(),
            showcaseNotesService: NotImplementedShowcaseNotesService(),
            showcaseAgreementsService: NotImplementedShowcaseAgreementsService(),
            metaInfoService: NotImplementedMetaInfoService(),
            tenantProjectService: NotImplementedTenantProjectService(),
            tenantProjectTaskService: NotImplementedTenantProjectTaskService(),
            v1CatalogProductsService: NotImplementedV1CatalogProductsService(),
            v2CatalogProductsService: NotImplementedV2CatalogProductsService()
        )
    }
}

public func routes(
    _ app: Application,
    services: GeneratedApiServices = .notImplemented,
    security: any GeneratedSecurityMiddleware
) throws {
    try routes(app.routes, services: services, security: security)
}

public func routes(
    _ routes: RoutesBuilder,
    services: GeneratedApiServices = .notImplemented,
    security: any GeneratedSecurityMiddleware
) throws {
    try AdminUserController(
        service: services.adminUserService,
        security: security
    ).register(routes: routes)
    try AdminRoleController(
        service: services.adminRoleService,
        security: security
    ).register(routes: routes)
    try AdminGroupController(
        service: services.adminGroupService,
        security: security
    ).register(routes: routes)
    try AdminConsentController(
        service: services.adminConsentService,
        security: security
    ).register(routes: routes)
    try LocationStructureController(
        service: services.locationStructureService,
        security: security
    ).register(routes: routes)
    try ShowcaseSampleModelsController(
        service: services.showcaseSampleModelsService,
        security: security
    ).register(routes: routes)
    try ShowcaseTransportController(
        service: services.showcaseTransportService,
        security: security
    ).register(routes: routes)
    try ShowcaseEventStreamsController(
        service: services.showcaseEventStreamsService,
        security: security
    ).register(routes: routes)
    try ShowcaseWebSocketsController(
        service: services.showcaseWebSocketsService,
        security: security
    ).register(routes: routes)
    try ShowcaseParametersController(
        service: services.showcaseParametersService,
        security: security
    ).register(routes: routes)
    try ShowcaseRoutesController(
        service: services.showcaseRoutesService,
        security: security
    ).register(routes: routes)
    try ShowcasePathsController(
        service: services.showcasePathsService,
        security: security
    ).register(routes: routes)
    try ShowcaseNotesController(
        service: services.showcaseNotesService,
        security: security
    ).register(routes: routes)
    try ShowcaseAgreementsController(
        service: services.showcaseAgreementsService,
        security: security
    ).register(routes: routes)
    try MetaInfoController(
        service: services.metaInfoService,
        security: security
    ).register(routes: routes)
    try TenantProjectController(
        service: services.tenantProjectService,
        security: security
    ).register(routes: routes)
    try TenantProjectTaskController(
        service: services.tenantProjectTaskService,
        security: security
    ).register(routes: routes)
    try V1CatalogProductsController(
        service: services.v1CatalogProductsService,
        security: security
    ).register(routes: routes)
    try V2CatalogProductsController(
        service: services.v2CatalogProductsService,
        security: security
    ).register(routes: routes)
}
