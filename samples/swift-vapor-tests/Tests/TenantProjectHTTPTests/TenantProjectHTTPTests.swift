import App
import AsyncHTTPClient
import Foundation
import NIOCore
import Testing
import Vapor

/// Exercises the Vapor sample's tenant project routes over real HTTP.
@Suite(.timeLimit(.minutes(1))) struct TenantProjectHTTPTests {
    @Test func `idempotency key reaches the service and a retry carries the same key`() async throws {
        try await withProjectServer { server, service in
            let first = try await server.archive(idempotencyKey: "intent-1")
            let retry = try await server.archive(idempotencyKey: "intent-1")

            #expect(first.status == .ok)
            #expect(retry.status == .ok)

            let keys = await service.archiveKeys
            #expect(keys == ["intent-1", "intent-1"])
        }
    }

    @Test func `missing required idempotency key is refused before the service is called`() async throws {
        try await withProjectServer { server, service in
            let response = try await server.archive(idempotencyKey: nil)

            #expect(response.status == .badRequest)

            let keys = await service.archiveKeys
            #expect(keys.isEmpty)
        }
    }

    @Test func `unknown enum value and unknown field in a body reach the service as garbage`() async throws {
        try await withProjectServer { server, service in
            let body = #"{"name":"Apollo","status":"paused","owners":[],"labels":{},"unknown_field":true}"#

            let response = try await server.send(.POST, "/project", body: body)

            #expect(response.status == .created)

            let statuses = await service.createdStatuses
            #expect(statuses == [.garbage])
        }
    }

    @Test func `unknown enum value in a query reaches the service as garbage`() async throws {
        try await withProjectServer { server, service in
            let response = try await server.send(.GET, "/project?status=active,paused")

            #expect(response.status == .ok)

            let statuses = await service.listedStatuses
            #expect(statuses == [[.active, .garbage]])
        }
    }
}

private actor RecordingProjectService: TenantProjectService {
    private(set) var archiveKeys: [String] = []
    private(set) var createdStatuses: [TenantStatus] = []
    private(set) var listedStatuses: [[TenantStatus]] = []

    func archive(_ request: TenantProjectArchiveOperationRequest) async throws -> GeneratedResponse<IdObject> {
        archiveKeys.append(request.idempotencyKey)
        return GeneratedResponse(value: IdObject(id: 1))
    }

    func create(_ request: TenantProjectCreateOperationRequest) async throws -> GeneratedResponse<TenantProjectIdProject> {
        createdStatuses.append(request.body.status)
        return GeneratedResponse(status: .created, value: TenantProjectIdProject(id: UUID()))
    }

    func list(_ request: TenantProjectListOperationRequest) async throws -> GeneratedResponse<[TenantProjectIdentifiedProject]> {
        listedStatuses.append(request.status)
        return GeneratedResponse(value: [])
    }

    func update(_: TenantProjectUpdateOperationRequest) async throws -> GeneratedResponse<TenantProjectIdProject> {
        throw Abort(.notImplemented)
    }

    func delete(_: TenantProjectDeleteOperationRequest) async throws -> GeneratedResponse<Void> {
        throw Abort(.notImplemented)
    }

    func get(_: TenantProjectGetOperationRequest) async throws -> GeneratedResponse<TenantProjectIdentifiedProject> {
        throw Abort(.notImplemented)
    }
}

private struct AllowAllSecurity: GeneratedSecurityMiddleware {
    func requireAuthorization(_: GeneratedSecurityRequest) async throws {}

    func authorizeOptional(_: GeneratedSecurityRequest) async throws {}
}

private struct ProjectServer {
    let baseURL: String
    let client: HTTPClient

    func archive(idempotencyKey: String?) async throws -> HTTPClientResponse {
        var headers: [(String, String)] = []
        if let idempotencyKey {
            headers.append(("Idempotency-Key", idempotencyKey))
        }
        return try await send(.POST, "/project/p1/archive", headers: headers)
    }

    func send(_ method: HTTPMethod, _ path: String, body: String? = nil, headers: [(String, String)] = []) async throws -> HTTPClientResponse {
        var request = HTTPClientRequest(url: baseURL + path)
        request.method = method
        request.headers.add(name: "X-Tenant-Id", value: "t1")
        request.headers.add(name: "Authorization", value: "Bearer sample")
        request.headers.add(contentsOf: headers)
        if let body {
            request.headers.add(name: "Content-Type", value: "application/json")
            request.body = .bytes(ByteBuffer(string: body))
        }
        return try await client.execute(request, timeout: .seconds(10))
    }
}

private func withProjectServer(_ body: (ProjectServer, RecordingProjectService) async throws -> Void) async throws {
    let app = try await Application.make(.testing)
    let client = HTTPClient(eventLoopGroupProvider: .singleton)
    let service = RecordingProjectService()
    do {
        try TenantProjectController(service: service, security: AllowAllSecurity()).register(routes: app)
        try await app.server.start(address: .hostname("127.0.0.1", port: 0))
        let port = try #require(app.http.server.shared.localAddress?.port)
        try await body(ProjectServer(baseURL: "http://127.0.0.1:\(port)", client: client), service)
    } catch {
        try? await client.shutdown()
        await app.server.shutdown()
        try? await app.asyncShutdown()
        throw error
    }
    try await client.shutdown()
    await app.server.shutdown()
    try await app.asyncShutdown()
}
