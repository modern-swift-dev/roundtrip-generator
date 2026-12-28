import Api
import Foundation
import Testing

/// The models that a REST resource generates.
struct ResourceModelTests {
    @Test func `equal patches are equal`() throws {
        let patch = AdminConsentApi.PatchedConsent(accepted: .modified(true), comment: .deleted)

        #expect(patch == AdminConsentApi.PatchedConsent(accepted: .modified(true), comment: .deleted))
        #expect(patch != AdminConsentApi.PatchedConsent(accepted: .modified(true)))
        #expect(Set([patch, patch, AdminConsentApi.PatchedConsent()]).count == 2)
        #expect(try JSONDecoder().decode(AdminConsentApi.PatchedConsent.self, from: Data(#"{"accepted":true,"comment":null}"#.utf8)) == patch)
    }

    @Test func `a model is identified by the identifier of its resource`() {
        #expect(AdminConsentApi.IdentifiedConsent(consentKey: "key", email: "ada@example.com").id == "key")
    }
}
