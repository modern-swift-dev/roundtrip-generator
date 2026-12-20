import Api
import Foundation
import Testing

/// A newer server may send enum values and object fields this client does not know yet.
struct ModelDecodingTests {
    @Test func `unknown enum value decodes to garbage`() throws {
        let status = try JSONDecoder().decode(TenantApi.TenantStatus.self, from: Data(#""archived""#.utf8))

        #expect(status == .garbage)
    }

    @Test func `object with an unknown field and an unknown enum value decodes`() throws {
        let json = #"{"name":"Plant 1","status":"archived","owners":[],"labels":{},"archived_by":"someone"}"#

        let project = try JSONDecoder().decode(TenantProjectApi.Project.self, from: Data(json.utf8))

        #expect(project.name == "Plant 1")
        #expect(project.status == .garbage)
    }

    @Test func `known enum value still decodes`() throws {
        let status = try JSONDecoder().decode(TenantApi.TenantStatus.self, from: Data(#""active""#.utf8))

        #expect(status == .active)
    }
}
