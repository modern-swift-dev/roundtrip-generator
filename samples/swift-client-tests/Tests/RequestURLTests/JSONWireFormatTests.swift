import Api
import Foundation
import Testing
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

/// Request bodies keep the milliseconds of dates and write UUIDs in lower case, whatever encoder the client has.
struct JSONWireFormatTests {
    private static let id = "3f2a9c1e-5b7d-4e8f-a6c0-9d1b2e3f4a5b"
    private let date = Date(timeIntervalSince1970: 1_798_107_640.123)
    private let baseURL = URL(string: "https://example.com")

    @Test func `the default date strategy of the clients keeps milliseconds`() throws {
        let body = try completionBody(encoder: encoder(.iso8601))

        #expect(body == #"{"completed_at":"2026-12-24T10:20:40.123Z"}"#)
    }

    @Test func `another date strategy is kept`() throws {
        #expect(try completionBody(encoder: encoder(.millisecondsSince1970)) == #"{"completed_at":1798107640123}"#)
        #expect(try completionBody(encoder: encoder(.custom { _, encoder in try "mine".encode(to: encoder) })) == #"{"completed_at":"mine"}"#)
    }

    @Test func `the encoder of the client is not changed`() throws {
        let encoder = encoder(.iso8601)
        _ = try completionBody(encoder: encoder)

        #expect(try String(bytes: encoder.encode([date]), encoding: .utf8) == #"["2026-12-24T10:20:40Z"]"#)
    }

    @Test func `UUIDs are lower case`() throws {
        let id = try #require(UUID(uuidString: Self.id))
        let request = ShowcaseTransportApi.DeleteWithBodyOperation.Request(body: .init(uploadIds: [id]))

        let body = try text(request.buildRequest(baseUrl: baseURL, encoder: encoder(.iso8601)))
        #expect(body == #"{"upload_ids":["\#(Self.id)"]}"#)
    }

    @Test func `key conversion leaves the keys of dictionaries alone`() throws {
        let encoder = encoder(.iso8601)
        encoder.keyEncodingStrategy = .convertToSnakeCase
        let notification = ShowcaseApi.PushNotification(id: UUID(), title: "t", body: "b", customData: ["buildId": "7", "noValue": nil])
        let request = ShowcaseSampleModelsApi.CreateNotificationOperation.Request(body: .push(.public, nil, notification))

        let body = try text(request.buildRequest(baseUrl: baseURL, encoder: encoder))
        #expect(body.contains(#"{"buildId":"7","noValue":null}"#))
    }

    private func completionBody(encoder: JSONEncoder) throws -> String {
        let request = TenantProjectTaskApi.CompleteOperation.Request(tenantId: "t", projectId: "p", taskId: "k", body: .init(completedAt: date))
        return try text(request.buildRequest(baseUrl: baseURL, encoder: encoder))
    }

    private func text(_ request: URLRequest) throws -> String {
        let body = try #require(request.httpBody)
        return try #require(String(bytes: body, encoding: .utf8))
    }

    private func encoder(_ dates: JSONEncoder.DateEncodingStrategy) -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = dates
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        return encoder
    }
}
