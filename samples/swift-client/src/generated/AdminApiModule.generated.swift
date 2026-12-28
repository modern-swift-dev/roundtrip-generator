// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public struct AdminApiModule: Sendable {
    /// AdminUserApiAsyncAwaitProtocol
    public let userAsyncApi: any AdminUserApiAsyncAwaitProtocol
    /// AdminRoleApiAsyncAwaitProtocol
    public let roleAsyncApi: any AdminRoleApiAsyncAwaitProtocol
    /// AdminGroupApiAsyncAwaitProtocol
    public let groupAsyncApi: any AdminGroupApiAsyncAwaitProtocol
    /// AdminConsentApiAsyncAwaitProtocol
    public let consentAsyncApi: any AdminConsentApiAsyncAwaitProtocol
    /// Initializer
    public init(client: any RestClientProtocol) {
        let userImpl = AdminUserApi(client: client)
        userAsyncApi = userImpl
        let roleImpl = AdminRoleApi(client: client)
        roleAsyncApi = roleImpl
        let groupImpl = AdminGroupApi(client: client)
        groupAsyncApi = groupImpl
        let consentImpl = AdminConsentApi(client: client)
        consentAsyncApi = consentImpl
    }
    /// Initializer
    public init(
        userAsyncApi: any AdminUserApiAsyncAwaitProtocol,
        roleAsyncApi: any AdminRoleApiAsyncAwaitProtocol,
        groupAsyncApi: any AdminGroupApiAsyncAwaitProtocol,
        consentAsyncApi: any AdminConsentApiAsyncAwaitProtocol
    ) {
        self.userAsyncApi = userAsyncApi
        self.roleAsyncApi = roleAsyncApi
        self.groupAsyncApi = groupAsyncApi
        self.consentAsyncApi = consentAsyncApi
    }
}