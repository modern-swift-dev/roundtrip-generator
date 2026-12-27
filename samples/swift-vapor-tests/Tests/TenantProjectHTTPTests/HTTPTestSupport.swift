import AsyncHTTPClient
import NIOCore
import Testing
import Vapor

/// A running application that tests send requests to exactly as written.
struct TestServer {
    private let baseURL: String

    /// Runs `body` against an application that serves the routes added by `register`.
    static func run(_ register: (Application) throws -> Void, body: (TestServer) async throws -> Void) async throws {
        let app = try await Application.make(.testing)
        do {
            try register(app)
            try await app.server.start(address: .hostname("127.0.0.1", port: 0))
            let port = try #require(app.http.server.shared.localAddress?.port)
            try await body(TestServer(baseURL: "http://127.0.0.1:\(port)"))
        } catch {
            await app.server.shutdown()
            try? await app.asyncShutdown()
            throw error
        }
        await app.server.shutdown()
        try await app.asyncShutdown()
    }

    /// Repeated headers are sent as separate lines, in order.
    func status(_ method: HTTPMethod, _ path: String, headers: KeyValuePairs<String, String> = [:], body: String = "") async throws -> HTTPResponseStatus {
        var request = HTTPClientRequest(url: baseURL + path)
        request.method = method
        for (name, value) in headers {
            request.headers.add(name: name, value: value)
        }
        if !body.isEmpty {
            request.body = .bytes(ByteBuffer(string: body))
        }
        let response = try await HTTPClient.shared.execute(request, timeout: .seconds(10))
        _ = try await response.body.collect(upTo: 1 << 20)
        return response.status
    }
}
