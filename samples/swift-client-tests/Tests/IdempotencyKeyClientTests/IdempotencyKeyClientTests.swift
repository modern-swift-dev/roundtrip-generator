import Api
import Foundation
import RoundTrip
import RoundTripREST
import Testing
import Vapor
#if canImport(Combine)
    import Combine
#endif

/// Archiving a project requires an `Idempotency-Key`; creating a notification accepts an optional one.
@Suite(.timeLimit(.minutes(1))) struct IdempotencyKeyClientTests {
    @Test func `key is sent and a retry sends the same key`() async throws {
        let receivedKeys = try await withRecordingServer { client in
            let api = TenantProjectApi(client: client)
            let request = TenantProjectApi.ArchiveOperation.Request(tenantId: "t1", projectId: "p1", idempotencyKey: "intent-1")

            _ = try await api.archive(request: request)
            _ = try await api.archive(request: request)
        }

        #expect(receivedKeys == ["intent-1", "intent-1"])
    }

    @Test func `optional key is omitted when not given`() async throws {
        let receivedKeys = try await withRecordingServer { client in
            let notification = ShowcaseApi.EmailNotification(id: UUID(), subject: "Hi", body: "Body", recipients: [])
            let request = ShowcaseSampleModelsApi.CreateNotificationOperation.Request(body: .email(.public, nil, notification))

            _ = try await ShowcaseSampleModelsApi(client: client).createNotification(request: request)
        }

        #expect(receivedKeys == [nil])
    }
}

private actor ReceivedKeys {
    private(set) var values: [String?] = []

    func record(_ value: String?) {
        values.append(value)
    }
}

/// Runs `body` against a local server that records each request's `Idempotency-Key` header.
private func withRecordingServer(_ body: (RestClient) async throws -> Void) async throws -> [String?] {
    let app = try await Application.make(.testing)
    let receivedKeys = ReceivedKeys()
    do {
        app.post("project", ":project_id", "archive") { request async -> Response in
            await receivedKeys.record(request.headers.first(name: "Idempotency-Key"))
            return jsonResponse(#"{"id":1}"#)
        }
        app.post("showcase", "notifications") { request async -> Response in
            await receivedKeys.record(request.headers.first(name: "Idempotency-Key"))
            return jsonResponse(#"{"channel":"email","visibility":"public","payload":{"id":"\#(UUID())","subject":"Hi","body":"Body","recipients":[]}}"#)
        }
        try await app.server.start(address: .hostname("127.0.0.1", port: 0))
        let port = try #require(app.http.server.shared.localAddress?.port)
        let baseURL = try #require(URL(string: "http://127.0.0.1:\(port)"))
        try await body(makeClient(baseURL: baseURL, apiKey: "sample"))
    } catch {
        await app.server.shutdown()
        try? await app.asyncShutdown()
        throw error
    }
    await app.server.shutdown()
    try await app.asyncShutdown()
    return await receivedKeys.values
}

private func jsonResponse(_ body: String) -> Response {
    Response(status: .ok, headers: ["Content-Type": "application/json"], body: .init(string: body))
}

private struct FixedBaseURL: BaseURLProvider {
    let baseURL: URL?
}

private struct FixedApiKey: ApiKeyProvider {
    let apiKey: String?
}

private func makeClient(baseURL: URL, apiKey: String?) -> RestClient {
    #if canImport(Combine)
        RestClient(
            baseURLProvider: FixedBaseURL(baseURL: baseURL),
            apiKeyProvider: FixedApiKey(apiKey: apiKey),
            service: NetworkService(configuration: .ephemeral),
            headerProvider: nil,
            errorSubject: PassthroughSubject(),
        )
    #else
        RestClient(
            baseURLProvider: FixedBaseURL(baseURL: baseURL),
            apiKeyProvider: FixedApiKey(apiKey: apiKey),
            service: NetworkService(configuration: .ephemeral),
            headerProvider: nil,
        )
    #endif
}
