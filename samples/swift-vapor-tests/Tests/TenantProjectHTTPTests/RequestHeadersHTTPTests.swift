import App
import Foundation
import Testing
import Vapor

/// Security and the service see the same header and cookie values, whatever the client repeats.
@Suite(.timeLimit(.minutes(1))) struct RequestHeadersHTTPTests {
    @Test(arguments: [["Bearer FORGED", "Bearer good"], ["Bearer good", "Bearer FORGED"], ["Bearer good", "Bearer good"]])
    func `a repeated Authorization header is refused before security runs`(values: [String]) async throws {
        let recorder = Recorder()
        try await recorder.serve { server in
            let headers: HTTPHeaders = ["Authorization": values[0], "authorization": values[1]]
            let notification = try await server.status(.POST, "/showcase/notifications", headers: headers)
            #expect(notification == .badRequest)
            let matrix = try await server.status(.GET, "/showcase/matrix/m1", headers: headers)
            #expect(matrix == .badRequest)
        }
        #expect(await recorder.authorized.isEmpty)
        #expect(await recorder.received.isEmpty)
    }

    @Test(arguments: ["Authorization", "authorization", "AUTHORIZATION"])
    func `security finds a header however the client spells it`(name: String) async throws {
        let seen = try await seen(sending: [name: "Bearer good"])

        #expect(seen.security.authorization == "Bearer good")
        #expect(seen.security == seen.service)
    }

    @Test func `another repeated header is one joined value for security and the service`() async throws {
        let seen = try await seen(sending: ["X-Trace-Id": "victim", "x-trace-id": "mine"])

        #expect(seen.security.traceId == "victim, mine")
        #expect(seen.security == seen.service)
    }

    @Test(arguments: [
        (["sample_session=one; other=1"], "one"),
        (["other=1", "sample_session=one"], "one"),
        (["sample_session=one", "sample_session=two"], "one"),
        (["sample_session=one; sample_session=two"], "one"),
        ([#"sample_session="a b"; other=1"#], "a b"),
        (["sample_session=a,b; other=1"], "a,b"),
        (["sample_session=YWI=;other=1"], "YWI="),
        (["sample_session="], ""),
        // Values as the generated clients send them, decoded exactly once.
        (["sample_session=a%20b%2Fc"], "a b/c"),
        (["sample_session=%22quoted%22%3B%20caf%C3%A9"], "\"quoted\"; café"),
        (["sample_session=100%2525"], "100%25"),
        // Not percent-encoding.
        (["sample_session=100%"], "100%"),
        (["sample_session=%ff"], "%ff"),
        (["sample_session=a+b"], "a+b")
    ])
    func `security and the service read the same cookie`(cookieHeaders: [String], expected: String) async throws {
        let seen = try await seen(sending: HTTPHeaders(cookieHeaders.map { ("Cookie", $0) }))

        #expect(seen.security.session == expected)
        #expect(seen.security == seen.service)
    }

    /// The sample contract has only string cookies, so this route reads the others as a generated controller does.
    @Test func `cookie dates and arrays arrive as the generated clients send them`() async throws {
        let register = { (app: Application) in
            _ = app.get("cookies") { request in
                let cookies = try GeneratedRequestHeaders(request: request).cookies
                let date = try GeneratedRequestValueParser.requiredDate(cookies["since"], name: "since")
                let flags = try GeneratedRequestValueParser.requiredArray(cookies["flags"], name: "flags", as: Bool.self)
                let tags = try GeneratedRequestValueParser.requiredStringArray(cookies["tags"], name: "tags")
                let matches = date == Date(timeIntervalSince1970: 1_780_000_000) && flags == [true, false] && tags == ["a b", "c/d"]
                return matches ? HTTPStatus.ok : .conflict
            }
        }
        try await TestServer.run(register) { server in
            for date in ["2026-05-28T20%3A26%3A40Z", "2026-05-28T20:26:40Z"] {
                let status = try await server.status(.GET, "/cookies", headers: ["Cookie": "flags=true%2Cfalse; since=\(date); tags=a%20b%2Cc%2Fd"])
                #expect(status == .ok)
            }
        }
    }

    /// What security and the service saw of one request to an operation with optional security.
    private func seen(sending headers: HTTPHeaders) async throws -> (security: SeenValues, service: SeenValues) {
        let recorder = Recorder()
        try await recorder.serve { server in
            let status = try await server.status(.GET, "/showcase/matrix/m1", headers: headers)
            #expect(status == .notImplemented)
        }
        return try await (#require(recorder.authorized.first), #require(recorder.received.first))
    }
}

private struct SeenValues: Equatable {
    var authorization: String?
    var traceId: String?
    var session: String?
}

/// The security middleware and the service of one server.
private actor Recorder: GeneratedSecurityMiddleware, ShowcaseSampleModelsService {
    private(set) var authorized: [SeenValues] = []
    private(set) var received: [SeenValues] = []

    nonisolated func serve(_ body: (TestServer) async throws -> Void) async throws {
        func register(on app: Application) throws {
            try ShowcaseSampleModelsController(service: self, security: self).register(routes: app)
        }
        try await TestServer.run(register, body: body)
    }

    func requireAuthorization(_ request: GeneratedSecurityRequest) async throws {
        try await authorizeOptional(request)
    }

    func authorizeOptional(_ request: GeneratedSecurityRequest) async throws {
        authorized.append(SeenValues(
            authorization: request.headers["Authorization"],
            traceId: request.headers["X-Trace-Id"],
            session: request.cookies["sample_session"],
        ))
    }

    func getMatrix(_ request: ShowcaseSampleModelsGetMatrixOperationRequest) async throws -> GeneratedResponse<ShowcaseSampleModelsPrimitiveMatrix> {
        received.append(SeenValues(authorization: request.apiKey, traceId: request.traceId, session: request.sampleSession))
        throw Abort(.notImplemented)
    }

    func createNotification(_: ShowcaseSampleModelsCreateNotificationOperationRequest) async throws -> GeneratedResponse<ShowcaseNotificationEnvelope> {
        throw Abort(.notImplemented)
    }
}
