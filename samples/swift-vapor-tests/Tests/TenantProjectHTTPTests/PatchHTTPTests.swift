import App
import Foundation
import Testing
import Vapor

/// The patches that a generated server refuses, and the values that its service receives from the others.
@Suite(.timeLimit(.minutes(1))) struct PatchHTTPTests {
    @Test func `a patch only takes the values that the contract allows`() async throws {
        let service = ConsentService()
        func register(on app: Application) throws {
            try AdminConsentController(service: service, security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
        }
        try await TestServer.run(register) { server in
            for (body, expected) in [
                (#"{"accepted":true,"nickname":"Ada","comment":null}"#, HTTPResponseStatus.ok),
                (#"{"email":null}"#, .ok),
                ("{}", .ok),
                (#"{"accepted":false}"#, .badRequest),
                (#"{"accepted":null}"#, .badRequest),
                (#"{"nickname":null}"#, .badRequest)
            ] {
                let status = try await server.status(.PATCH, "/consent/key", headers: ["Content-Type": "application/json"], body: body)
                #expect(status == expected, "\(body)")
            }
        }

        let patches = await service.patches
        #expect(patches == [
            AdminConsentPatchedConsent(accepted: .value(true), nickname: .value("Ada"), comment: .null),
            AdminConsentPatchedConsent(email: .null),
            AdminConsentPatchedConsent()
        ])
        #expect(Set(patches + patches).count == 3)
    }

    @Test func `a model is identified by the identifier of its resource`() {
        #expect(AdminConsentIdentifiedConsent(consentKey: "key", email: "ada@example.com").id == "key")
    }
}

private actor ConsentService: AdminConsentService {
    private(set) var patches: [AdminConsentPatchedConsent] = []

    func create(_: AdminConsentCreateOperationRequest) async throws -> GeneratedResponse<AdminConsentIdConsent> {
        throw Abort(.notImplemented)
    }

    func patch(_ request: AdminConsentPatchOperationRequest) async throws -> GeneratedResponse<AdminConsentIdConsent> {
        patches.append(request.body)
        return GeneratedResponse(value: AdminConsentIdConsent(consentKey: request.consentId))
    }

    func get(_: AdminConsentGetOperationRequest) async throws -> GeneratedResponse<AdminConsentIdentifiedConsent> {
        throw Abort(.notImplemented)
    }
}
