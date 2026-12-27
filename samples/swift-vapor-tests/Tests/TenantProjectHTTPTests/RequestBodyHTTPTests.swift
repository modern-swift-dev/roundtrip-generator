import App
import Testing
import Vapor

/// Malformed and mislabelled request bodies, on a multipart operation and on unsecured JSON operations.
@Suite(.timeLimit(.minutes(1))) struct RequestBodyHTTPTests {
    private static let unusableBoundaries = ["multipart/form-data; boundary=", #"multipart/form-data; boundary="""#, "multipart/form-data"]

    @Test(arguments: unusableBoundaries)
    func `a multipart operation refuses an empty or missing boundary and keeps serving`(contentType: String) async throws {
        try await TestServer.run(registerMultipart) { server in
            let headers = { (contentType: String) -> KeyValuePairs<String, String> in ["Authorization": "Bearer sample", "Content-Type": contentType] }
            let refused = try await server.status(.POST, "/showcase/uploads/multipart", headers: headers(contentType), body: "x")
            #expect(refused == .badRequest)

            let valid = try await server.status(
                .POST,
                "/showcase/uploads/multipart",
                headers: headers("multipart/form-data; boundary=B"),
                body: "--B\r\nContent-Disposition: form-data; name=\"metadata\"\r\n\r\nnote\r\n--B--\r\n",
            )
            #expect(valid == .ok)
        }
    }

    @Test(arguments: unusableBoundaries + [
        "multipart/form-data; boundary=B", "application/x-www-form-urlencoded", "text/plain", "text/json", "application/jsonp", "*/*", "json"
    ])
    func `a JSON operation refuses other media types and keeps serving`(contentType: String) async throws {
        let service = RecordingGroupService()
        try await withGroupServer(service) { server in
            for body in ["name=forged", #"{"name":"forged"}"#] {
                let refused = try await server.status(.POST, "/group", headers: ["Content-Type": contentType], body: body)
                #expect(refused == .unsupportedMediaType)
            }

            let valid = try await server.status(.POST, "/group", headers: ["Content-Type": "application/json"], body: #"{"name":"valid"}"#)
            #expect(valid == .created)
        }
        #expect(await service.names == ["valid"])
    }

    @Test func `a JSON operation refuses a body without a media type`() async throws {
        try await withGroupServer(RecordingGroupService()) { server in
            let status = try await server.status(.POST, "/group", body: #"{"name":"a"}"#)
            #expect(status == .unsupportedMediaType)
        }
    }

    @Test(arguments: ["application/json", "Application/JSON; charset=utf-8", "application/merge-patch+json", "application/vnd.api+json", "application/vnd.sample+JSON"])
    func `a JSON operation decodes every JSON media type`(contentType: String) async throws {
        let service = RecordingGroupService()
        try await withGroupServer(service) { server in
            let created = try await server.status(.POST, "/group", headers: ["Content-Type": contentType], body: #"{"name":"created"}"#)
            #expect(created == .created)
            let patched = try await server.status(.PATCH, "/group/1", headers: ["Content-Type": contentType], body: #"{"name":"patched"}"#)
            #expect(patched == .ok)
        }
        #expect(await service.names == ["created", "patched"])
    }

    @Test func `malformed JSON is a client error`() async throws {
        try await withGroupServer(RecordingGroupService()) { server in
            let status = try await server.status(.POST, "/group", headers: ["Content-Type": "application/json"], body: "{")
            #expect(status == .badRequest)
        }
    }

    private func registerMultipart(on app: Application) throws {
        try ShowcaseTransportController(service: RecordingTransportService(), security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
    }

    private func withGroupServer(_ service: RecordingGroupService, body: (TestServer) async throws -> Void) async throws {
        func register(on app: Application) throws {
            try AdminGroupController(service: service, security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
        }
        try await TestServer.run(register, body: body)
    }
}

private actor RecordingGroupService: AdminGroupService {
    private(set) var names: [String] = []

    func create(_ request: AdminGroupCreateOperationRequest) async throws -> GeneratedResponse<AdminGroupIdGroup> {
        names.append(request.body.name)
        return GeneratedResponse(status: .created, value: AdminGroupIdGroup(id: 1))
    }

    func patch(_ request: AdminGroupPatchOperationRequest) async throws -> GeneratedResponse<AdminGroupIdGroup> {
        if case let .value(name) = request.body.name {
            names.append(name)
        }
        return GeneratedResponse(value: AdminGroupIdGroup(id: 1))
    }

    func update(_: AdminGroupUpdateOperationRequest) async throws -> GeneratedResponse<AdminGroupIdGroup> {
        throw Abort(.notImplemented)
    }

    func delete(_: AdminGroupDeleteOperationRequest) async throws -> GeneratedResponse<Void> {
        throw Abort(.notImplemented)
    }

    func list(_: AdminGroupListOperationRequest) async throws -> GeneratedResponse<PagedResults<AdminGroupIdentifiedGroup>> {
        throw Abort(.notImplemented)
    }

    func get(_: AdminGroupGetOperationRequest) async throws -> GeneratedResponse<AdminGroupIdentifiedGroup> {
        throw Abort(.notImplemented)
    }
}
