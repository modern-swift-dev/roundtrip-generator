import AsyncHTTPClient
import NIOCore
import NIOPosix
import Testing
import Vapor

/// A running application that tests send requests to exactly as written.
struct TestServer {
    private let port: Int
    private var baseURL: String {
        "http://127.0.0.1:\(port)"
    }

    /// Runs `body` against an application that serves the routes added by `register`.
    static func run(_ register: (Application) throws -> Void, body: (TestServer) async throws -> Void) async throws {
        let app = try await Application.make(.testing)
        do {
            try register(app)
            try await app.server.start(address: .hostname("127.0.0.1", port: 0))
            let port = try #require(app.http.server.shared.localAddress?.port)
            try await body(TestServer(port: port))
        } catch {
            await app.server.shutdown()
            try? await app.asyncShutdown()
            throw error
        }
        await app.server.shutdown()
        try await app.asyncShutdown()
    }

    /// Repeated headers are sent as separate lines, in order.
    func status(_ method: HTTPMethod, _ path: String, headers: HTTPHeaders = [:], body: String = "") async throws -> HTTPResponseStatus {
        try await response(method, path, headers: headers, body: body).status
    }

    /// Repeated headers are sent as separate lines, in order.
    func response(
        _ method: HTTPMethod,
        _ path: String,
        headers: HTTPHeaders = [:],
        body: String = "",
    ) async throws -> (status: HTTPResponseStatus, body: String) {
        var request = HTTPClientRequest(url: baseURL + path)
        request.method = method
        request.headers = headers
        if !body.isEmpty {
            request.body = .bytes(ByteBuffer(string: body))
        }
        let response = try await HTTPClient.shared.execute(request, timeout: .seconds(10))
        return try await (response.status, String(buffer: response.body.collect(upTo: 1 << 20)))
    }

    /// The whole answer to a `GET` whose target the HTTP client would not send as written.
    func rawResponse(_ target: String, headers: KeyValuePairs<String, String> = [:]) async throws -> String {
        let connection = try await ClientBootstrap(group: MultiThreadedEventLoopGroup.singleton)
            .connect(host: "127.0.0.1", port: port) { channel in
                channel.eventLoop.makeCompletedFuture {
                    try NIOAsyncChannel<ByteBuffer, ByteBuffer>(wrappingChannelSynchronously: channel)
                }
            }
        return try await connection.executeThenClose { inbound, outbound in
            let lines = ["GET \(target) HTTP/1.1", "Host: localhost", "Connection: close"] + headers.map { "\($0): \($1)" }
            try await outbound.write(ByteBuffer(string: lines.joined(separator: "\r\n") + "\r\n\r\n"))
            var answer = ByteBuffer()
            for try await var part in inbound {
                answer.writeBuffer(&part)
            }
            return String(buffer: answer)
        }
    }
}
