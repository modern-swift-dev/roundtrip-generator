import App
import AsyncHTTPClient
import NIOCore
import Testing
import Vapor

/// The multipart upload over HTTP: `file` and `metadata` are single parts, `attachments` is repeated, twice at most.
struct MultipartUploadHTTPTests {
    @Test func `text parts, files and repeated parts reach the service`() async throws {
        let service = RecordingTransportService()
        let response = try await upload(to: service, parts: [
            #"name="metadata""#: ["a note"],
            #"name="file"; filename="a.bin""#: ["bytes"],
            #"name="attachments"; filename="b.txt""#: ["one", "two"]
        ])

        #expect(response.status == .ok)
        let body = try #require(await service.body)
        #expect(body.metadata?.data == Data("a note".utf8))
        #expect(body.metadata?.filename == nil)
        #expect(body.file?.data == Data("bytes".utf8))
        #expect(body.file?.filename == "a.bin")
        #expect(body.attachments.map(\.data) == [Data("one".utf8), Data("two".utf8)])
        #expect(body.attachments.first?.contentType == "text/plain; charset=utf-8")
    }

    @Test func `absent parts are empty`() async throws {
        let service = RecordingTransportService()
        let response = try await upload(to: service, parts: [#"name="other""#: ["ignored"]])

        #expect(response.status == .ok)
        let body = try #require(await service.body)
        #expect(body.file == nil && body.metadata == nil && body.attachments.isEmpty)
    }

    @Test func `more repeated parts than the limit are refused`() async throws {
        let service = RecordingTransportService()
        let response = try await upload(to: service, parts: [#"name="attachments"; filename="b.txt""#: ["1", "2", "3"]])

        #expect(response.status == .badRequest)
        #expect(await service.body == nil)
    }

    @Test(arguments: ["Multipart/Form-Data; boundary=limit", "multipart/form-data; Boundary=limit", "MULTIPART/FORM-DATA; charset=utf-8; BOUNDARY=\"limit\""])
    func `the case of the media type and its parameter names does not matter`(contentType: String) async throws {
        let service = RecordingTransportService()
        let response = try await upload(to: service, contentType: contentType, parts: [#"name="metadata""#: ["a note"]])

        #expect(response.status == .ok)
        #expect(await service.body?.metadata?.data == Data("a note".utf8))
    }

    @Test func `other content types are refused`() async throws {
        let response = try await upload(to: RecordingTransportService(), contentType: "application/json", parts: [:])

        #expect(response.status == .unsupportedMediaType)
    }

    private func upload(
        to service: RecordingTransportService,
        contentType: String = "multipart/form-data; boundary=limit",
        parts: KeyValuePairs<String, [String]>,
    ) async throws -> HTTPClientResponse {
        let app = try await Application.make(.testing)
        do {
            try ShowcaseTransportController(service: service, security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
            try await app.server.start(address: .hostname("127.0.0.1", port: 0))
            let port = try #require(app.http.server.shared.localAddress?.port)
            var request = HTTPClientRequest(url: "http://127.0.0.1:\(port)/showcase/uploads/multipart")
            request.method = .POST
            request.headers.add(name: "Authorization", value: "Bearer sample")
            request.headers.add(name: "Content-Type", value: contentType)
            let sections = parts.flatMap { disposition, values in
                values.map { "--limit\r\nContent-Disposition: form-data; \(disposition)\r\n\r\n\($0)\r\n" }
            }
            request.body = .bytes(ByteBuffer(string: sections.joined() + "--limit--\r\n"))
            let response = try await HTTPClient.shared.execute(request, timeout: .seconds(10))
            await app.server.shutdown()
            try await app.asyncShutdown()
            return response
        } catch {
            await app.server.shutdown()
            try? await app.asyncShutdown()
            throw error
        }
    }
}

actor RecordingTransportService: ShowcaseTransportService {
    private(set) var body: ShowcaseTransportUploadMultipartOperationMultipartBody?
    private(set) var data: [Data] = []

    func uploadMultipart(_ request: ShowcaseTransportUploadMultipartOperationRequest) async throws -> GeneratedResponse<ShowcaseTransportUploadReceipt> {
        body = request.body
        return GeneratedResponse(value: ShowcaseTransportUploadReceipt(uploadId: UUID(), bytes: 0))
    }

    func uploadFile(_ request: ShowcaseTransportUploadFileOperationRequest) async throws -> GeneratedResponse<ShowcaseTransportUploadReceipt> {
        data.append(request.body)
        return GeneratedResponse(value: ShowcaseTransportUploadReceipt(uploadId: UUID(), bytes: 0))
    }

    func uploadBinary(_ request: ShowcaseTransportUploadBinaryOperationRequest) async throws -> GeneratedResponse<Data> {
        data.append(request.body)
        return GeneratedResponse(value: Data())
    }

    func uploadImage(_ request: ShowcaseTransportUploadImageOperationRequest) async throws -> GeneratedResponse<ShowcaseTransportUploadReceipt> {
        data.append(request.body)
        return GeneratedResponse(value: ShowcaseTransportUploadReceipt(uploadId: UUID(), bytes: 0))
    }

    func deleteWithBody(_: ShowcaseTransportDeleteWithBodyOperationRequest) async throws -> GeneratedResponse<ShowcaseTransportUploadReceipt> {
        throw Abort(.notImplemented)
    }
}
