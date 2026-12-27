import App
import Foundation
import Testing
import Vapor

/// The largest bodies that generated routes accept, by default and with the application's own limits.
@Suite(.timeLimit(.minutes(1))) struct BodyLimitHTTPTests {
    private static let uploads: HTTPHeaders = ["Authorization": "Bearer sample", "Content-Type": "application/octet-stream"]

    @Test(arguments: ["/showcase/uploads/file", "/showcase/uploads/binary"])
    func `a photo is accepted by default`(path: String) async throws {
        try await withServer { server in
            try await expect(.ok, server.status(.POST, path, headers: Self.uploads, body: String(repeating: "x", count: 20 << 20)))
            try await expect(.payloadTooLarge, server.status(.POST, path, headers: Self.uploads, body: String(repeating: "x", count: 20 << 20 + 1)))
            try await expect(.ok, server.status(.POST, path, headers: Self.uploads, body: "x"))
        }
    }

    @Test func `a multipart upload has the limit of uploads`() async throws {
        let form = { (size: Int) in
            "--B\r\nContent-Disposition: form-data; name=\"file\"\r\n\r\n\(String(repeating: "x", count: size))\r\n--B--\r\n"
        }
        let headers: HTTPHeaders = ["Authorization": "Bearer sample", "Content-Type": "multipart/form-data; boundary=B"]
        try await withServer { server in
            try await expect(.ok, server.status(.POST, "/showcase/uploads/multipart", headers: headers, body: form(5 << 20)))
            try await expect(.payloadTooLarge, server.status(.POST, "/showcase/uploads/multipart", headers: headers, body: form(20 << 20)))
        }
    }

    @Test func `JSON has a limit of its own`() async throws {
        try await withServer { server in
            try await expect(.created, server.status(.POST, "/group", headers: ["Content-Type": "application/json"], body: json(size: 1 << 20)))
            try await expect(.payloadTooLarge, server.status(.POST, "/group", headers: ["Content-Type": "application/json"], body: json(size: 1 << 20 + 1)))
        }
    }

    /// A body this small arrives together with the headers, and Vapor does not check the size of such a body.
    @Test func `the application sets the limits`() async throws {
        try await withServer(limits: GeneratedBodyLimits(json: 20, upload: 10)) { server in
            for (size, expected) in [(10, HTTPResponseStatus.ok), (11, .payloadTooLarge)] {
                try await expect(expected, server.status(.POST, "/showcase/uploads/file", headers: Self.uploads, body: String(repeating: "x", count: size)))
            }
            for (size, expected) in [(20, HTTPResponseStatus.created), (21, .payloadTooLarge)] {
                try await expect(expected, server.status(.POST, "/group", headers: ["Content-Type": "application/json"], body: json(size: size)))
            }
        }
    }

    @Test func `a higher upload limit leaves other routes alone`() async throws {
        try await withServer(limits: GeneratedBodyLimits(upload: "40mb")) { server in
            let body = String(repeating: "x", count: 30 << 20)
            try await expect(.ok, server.status(.POST, "/showcase/uploads/file", headers: Self.uploads, body: body))
            try await expect(.payloadTooLarge, server.status(.POST, "/group", headers: ["Content-Type": "application/json"], body: json(size: 2 << 20)))
            try await expect(.payloadTooLarge, server.status(.POST, "/own", body: String(repeating: "x", count: 1 << 20)))
        }
    }

    private func expect(_ expected: HTTPResponseStatus, _ actual: HTTPResponseStatus, sourceLocation: SourceLocation = #_sourceLocation) {
        #expect(actual == expected, sourceLocation: sourceLocation)
    }

    private func json(size: Int) -> String {
        #"{"name":""# + String(repeating: "x", count: size - 11) + #""}"#
    }

    private func withServer(limits: GeneratedBodyLimits? = nil, body: (TestServer) async throws -> Void) async throws {
        func register(on app: Application) throws {
            if let limits {
                app.generatedBodyLimits = limits
            }
            try ShowcaseTransportController(service: RecordingTransportService(), security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
            try AdminGroupController(service: RecordingGroupService(), security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
            app.post("own") { _ in HTTPStatus.ok }
        }
        try await TestServer.run(register, body: body)
    }
}
