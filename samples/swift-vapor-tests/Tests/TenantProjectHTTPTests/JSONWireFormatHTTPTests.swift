import App
import Foundation
import Testing
import Vapor

/// Dates keep milliseconds and UUIDs are lower case in every JSON text the server writes.
@Suite(.timeLimit(.minutes(1))) struct JSONWireFormatHTTPTests {
    private static let id = "3f2a9c1e-5b7d-4e8f-a6c0-9d1b2e3f4a5b"
    private static let headers: HTTPHeaders = ["Content-Type": "application/json", "X-Tenant-Id": "t1", "Authorization": "sample"]

    @Test(arguments: [
        ("2026-12-24T10:20:40.123Z", "2026-12-24T10:20:40.123Z"),
        ("2026-12-24T10:20:40Z", "2026-12-24T10:20:40.000Z"),
        ("2026-12-24T10:20:40.999Z", "2026-12-24T10:20:40.999Z"),
        ("2026-12-24T10:20:40.5+02:00", "2026-12-24T08:20:40.500Z"),
        ("1969-12-31T23:59:59.999Z", "1969-12-31T23:59:59.999Z")
    ])
    func `a date comes back with its milliseconds`(sent: String, returned: String) async throws {
        try await withTaskServer { server in
            let body = #"{"title":"a","done":false,"due_at":"\#(sent)"}"#
            let created = try await server.response(.POST, "/project/1/task", headers: Self.headers, body: body)
            #expect(created.status == .created)

            let task = try await server.response(.GET, "/project/1/task/\(Self.id)", headers: Self.headers)
            #expect(task.body.contains(#""due_at":"\#(returned)""#))
        }
    }

    @Test func `a malformed date is a client error`() async throws {
        try await withTaskServer { server in
            for date in ["2026-12-24T10:20:40.Z", "2026-12-24", "soon"] {
                let body = #"{"title":"a","done":false,"due_at":"\#(date)"}"#
                let refused = try await server.response(.POST, "/project/1/task", headers: Self.headers, body: body)
                #expect(refused.status == .badRequest)
            }
        }
    }

    @Test func `a UUID is written in lower case, also in a page of results`() async throws {
        try await withTaskServer { server in
            for path in ["/project/1/task", "/project/1/task/\(Self.id)"] {
                let response = try await server.response(.GET, path, headers: Self.headers)
                #expect(response.body.contains(#""id":"\#(Self.id)""#))
            }
        }
    }

    @Test(arguments: [id, id.uppercased()])
    func `a UUID is read in any case`(id: String) async throws {
        let service = RecordingTransportService()
        func register(on app: Application) throws {
            try ShowcaseTransportController(service: service, security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
        }
        try await TestServer.run(register) { server in
            let body = #"{"upload_ids":["\#(id)"]}"#
            let status = try await server.status(.DELETE, "/showcase/uploads", headers: Self.headers, body: body)
            #expect(status == .notImplemented)
        }
    }

    @Test func `an event keeps milliseconds and lower case`() throws {
        let summary = ShowcaseEventStreamsReportSummary(rowCount: 1, completedAt: Date(timeIntervalSince1970: 1.123))
        #expect(try GeneratedServerSentEvent(name: "completed", data: summary).data.contains(#""1970-01-01T00:00:01.123Z""#))

        let id = try #require(UUID(uuidString: Self.id))
        #expect(try GeneratedServerSentEvent(name: "ids", data: ["key": [id]]).data == #"{"key":["\#(Self.id)"]}"#)
    }

    @Test func `a channel message keeps milliseconds both ways`() throws {
        let sent = ShowcaseWebSocketsChatMessage(messageId: "m", author: "a", text: "t", sentAt: Date(timeIntervalSince1970: 1.123))
        let frame = try ShowcaseWebSocketsChatOperationServerMessage.message(sent).generatedChannelFrame()
        #expect(frame.contains(#""sent_at":"1970-01-01T00:00:01.123Z""#))

        let read = try GeneratedChannelFrame.data(of: frame, as: ShowcaseWebSocketsChatMessage.self)
        #expect(abs(read.sentAt.timeIntervalSince(sent.sentAt)) < 0.0005)
    }

    private func withTaskServer(_ body: (TestServer) async throws -> Void) async throws {
        let service = try StoringTaskService(id: #require(UUID(uuidString: Self.id)))
        func register(on app: Application) throws {
            try TenantProjectTaskController(service: service, security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
        }
        try await TestServer.run(register, body: body)
    }
}

/// Keeps the due date of the last created task.
private actor StoringTaskService: TenantProjectTaskService {
    private let id: UUID
    private var dueAt: Date?

    init(id: UUID) {
        self.id = id
    }

    func create(_ request: TenantProjectTaskCreateOperationRequest) async throws -> GeneratedResponse<TenantProjectTaskIdTask> {
        dueAt = request.body.dueAt
        return GeneratedResponse(status: .created, value: TenantProjectTaskIdTask(id: id))
    }

    func get(_: TenantProjectTaskGetOperationRequest) async throws -> GeneratedResponse<TenantProjectTaskIdentifiedTask> {
        GeneratedResponse(value: task)
    }

    func list(_: TenantProjectTaskListOperationRequest) async throws -> GeneratedResponse<PagedResults<TenantProjectTaskIdentifiedTask>> {
        GeneratedResponse(value: PagedResults(results: [task]))
    }

    func patch(_: TenantProjectTaskPatchOperationRequest) async throws -> GeneratedResponse<TenantProjectTaskIdTask> {
        throw Abort(.notImplemented)
    }

    func complete(_: TenantProjectTaskCompleteOperationRequest) async throws -> GeneratedResponse<IdObject> {
        throw Abort(.notImplemented)
    }

    private var task: TenantProjectTaskIdentifiedTask {
        TenantProjectTaskIdentifiedTask(id: id, title: "a", dueAt: dueAt, creationDate: Date(), lastUpdateDate: Date())
    }
}
