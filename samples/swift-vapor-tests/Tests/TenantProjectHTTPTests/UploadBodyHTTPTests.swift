import App
import Foundation
import Testing
import Vapor

/// Unusual uploads: empty files, bodies cut off in transit and wildcard media types.
@Suite(.timeLimit(.minutes(1))) struct UploadBodyHTTPTests {
    @Test(arguments: ["/showcase/uploads/file", "/showcase/uploads/binary"])
    func `an empty file reaches the service as empty data`(path: String) async throws {
        let service = RecordingTransportService()
        try await withTransportServer(service) { server in
            let status = try await server.status(
                .POST,
                path,
                headers: ["Authorization": "Bearer sample", "Content-Type": "application/octet-stream"],
            )
            #expect(status == .ok)
        }
        #expect(await service.data == [Data()])
    }

    @Test func `a multipart body cut off anywhere is refused`() async throws {
        let part = "--B\r\nContent-Disposition: form-data; name=\"metadata\"\r\n\r\nnote\r\n"
        let complete = part + part + "--B--"
        let service = RecordingTransportService()
        try await withTransportServer(service) { server in
            for length in 0 ..< complete.utf8.count {
                let status = try await server.uploadMultipart(String(Substring(complete.utf8.prefix(length))))
                #expect(status == .badRequest, "cut off after \(length) bytes")
            }
            #expect(await service.body == nil)

            for valid in [complete, complete + "\r\n", complete + "\r\nepilogue"] {
                let status = try await server.uploadMultipart(valid)
                #expect(status == .ok)
            }
        }
    }

    @Test(arguments: ["--B--", "--B--\r\n", "\r\n--B--\r\n", "preamble\r\n--B--\r\nepilogue"])
    func `a form without parts leaves every part absent`(body: String) async throws {
        let service = RecordingTransportService()
        try await withTransportServer(service) { server in
            let status = try await server.uploadMultipart(body)
            #expect(status == .ok)
        }
        let received = try #require(await service.body)
        #expect(received.file == nil && received.metadata == nil && received.attachments.isEmpty)
    }

    @Test(arguments: ["--B", "--B-", "x--B--", "--Bx--"])
    func `a form without parts needs its closing boundary`(body: String) async throws {
        try await withTransportServer(RecordingTransportService()) { server in
            let status = try await server.uploadMultipart(body)
            #expect(status == .badRequest)
        }
    }

    @Test(arguments: [
        "garbage",
        // The closing boundary is there, but the part before it never ended.
        "--B\r\nContent-Disposition: form-data; name=\"metadata\"\r\n--B--"
    ])
    func `a body that is not multipart is refused`(body: String) async throws {
        try await withTransportServer(RecordingTransportService()) { server in
            let status = try await server.uploadMultipart(body)
            #expect(status == .badRequest)
        }
    }

    @Test(arguments: [
        ("image/*", "image/png", HTTPResponseStatus.ok),
        ("image/*", "IMAGE/SVG+xml; charset=utf-8", .ok),
        // The generated clients send the declared type.
        ("image/*", "image/*", .ok),
        ("image/*", "text/plain", .unsupportedMediaType),
        ("image/*", "imagery/png", .unsupportedMediaType),
        ("image/*", "*/*", .unsupportedMediaType),
        ("image/*", "", .unsupportedMediaType),
        ("*/*", "text/plain", .ok),
        ("*/*", "", .ok),
        ("image/png", "image/png", .ok),
        ("image/png", "image/jpeg", .unsupportedMediaType)
    ])
    func `a wildcard request type accepts every type it covers`(declared: String, sent: String, expected: HTTPResponseStatus) async throws {
        // The sample contract has no wildcard type, so this route reads its body as a generated controller does.
        let register = { (app: Application) in
            _ = app.post("image") { request in
                try GeneratedBodyReader.data(from: request, expectedContentType: declared) == Data("x".utf8) ? HTTPStatus.ok : .conflict
            }
        }
        try await TestServer.run(register) { server in
            let status = try await server.status(.POST, "/image", headers: sent.isEmpty ? [:] : ["Content-Type": sent], body: "x")
            #expect(status == expected)
        }
    }

    @Test func `a wildcard response type sends the type the service returns`() throws {
        func contentType(declared: String, returned: String?) throws -> String? {
            let headers = HTTPHeaders(returned.map { [("Content-Type", $0)] } ?? [])
            return try GeneratedResponseEncoder.binary(
                GeneratedResponse(headers: headers, value: Data()),
                contentType: declared,
                validStatusCodes: [200],
            ).headers.first(name: .contentType)
        }

        #expect(try contentType(declared: "image/*", returned: "image/png") == "image/png")
        #expect(try contentType(declared: "image/png", returned: nil) == "image/png")
        for returned in [nil, "text/plain", "image/*"] {
            #expect(throws: Abort.self) { try contentType(declared: "image/*", returned: returned) }
        }
    }

    private func withTransportServer(_ service: RecordingTransportService, body: (TestServer) async throws -> Void) async throws {
        func register(on app: Application) throws {
            try ShowcaseTransportController(service: service, security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
        }
        try await TestServer.run(register, body: body)
    }
}

private extension TestServer {
    func uploadMultipart(_ body: String) async throws -> HTTPResponseStatus {
        try await status(
            .POST,
            "/showcase/uploads/multipart",
            headers: ["Authorization": "Bearer sample", "Content-Type": "multipart/form-data; boundary=B"],
            body: body,
        )
    }
}
