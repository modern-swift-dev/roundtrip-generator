import ApiUploads
import Foundation
import RoundTrip
import RoundTripREST
import Testing
import Vapor
#if canImport(Combine)
    import Combine
#endif

/// Checks the method and the headers that a server receives for every kind of upload.
@Suite(.timeLimit(.minutes(1))) struct UploadRequestTests {
    @Test func `a file is sent with its method and response type`() async throws {
        try await withUploadServer { api, received in
            try await withTemporaryFile { file in
                let nothing = try await api.fileForNothing(request: .init(body: file), progress: nil)
                #expect(nothing.statusCode == 200)
                #expect(await received.last?.line == "POST /file/nothing accepts */*")

                let archive = try await api.fileForArchive(request: .init(body: file), progress: nil)
                #expect(archive.data == Data("archive".utf8))
                #expect(await received.last?.line == "PUT /file/archive accepts application/zip")

                let receipt = try await api.fileForReceipt(request: .init(body: file), progress: nil)
                #expect(receipt.value.id == "r1")
                #expect(await received.last?.line == "PATCH /file/receipt accepts application/json")
                #expect(await received.last?.body == "content")
            }
        }
    }

    @Test func `multipart parts are sent with their method and response type`() async throws {
        try await withUploadServer { api, received in
            var archiveRequest = UploadsBodiesApi.PartsForArchiveOperation.Request()
            archiveRequest.setBodyPartFile(part: part)
            let archive = try await api.partsForArchive(request: archiveRequest, progress: nil)
            #expect(archive.data == Data("archive".utf8))
            #expect(await received.last?.line == "PUT /parts/archive accepts application/zip")
            #expect(await received.last?.contentType?.hasPrefix("multipart/form-data") == true)

            var receiptRequest = UploadsBodiesApi.PartsForReceiptOperation.Request()
            receiptRequest.setBodyPartFile(part: part)
            let receipt = try await api.partsForReceipt(request: receiptRequest, progress: nil)
            #expect(receipt.value.id == "r1")
            #expect(await received.last?.line == "PATCH /parts/receipt accepts application/json")

            var nothingRequest = UploadsBodiesApi.PartsForNothingOperation.Request()
            nothingRequest.setBodyPartFile(part: part)
            _ = try await api.partsForNothing(request: nothingRequest, progress: nil)
            #expect(await received.last?.line.hasPrefix("POST /parts/nothing") == true)
        }
    }

    @Test func `explicit headers are sent as given`() async throws {
        try await withUploadServer { api, received in
            _ = try await api.bytesForNothing(request: .init(accept: "text/plain", contentType: "image/png", body: Data("content".utf8)))
            #expect(await received.last?.line == "POST /bytes/nothing accepts text/plain")
            #expect(await received.last?.contentType == "image/png")

            _ = try await api.bytesForArchive(request: .init(body: Data("content".utf8)))
            #expect(await received.last?.line == "PUT /bytes/archive accepts application/zip")
            #expect(await received.last?.contentType == "application/octet-stream")

            try await withTemporaryFile { file in
                _ = try await api.fileForArchive(request: .init(accept: "application/x-tar", contentType: "image/png", body: file), progress: nil)
                #expect(await received.last?.line == "PUT /file/archive accepts application/x-tar")
                #expect(await received.last?.contentType == "image/png")
            }

            var request = UploadsBodiesApi.PartsForArchiveOperation.Request(accept: "application/x-tar")
            request.setBodyPartFile(part: part)
            _ = try await api.partsForArchive(request: request, progress: nil)
            #expect(await received.last?.line == "PUT /parts/archive accepts application/x-tar")
        }
    }

    private var part: MultipartBody.Part {
        .init(name: "file", fileName: "a.txt", mimeType: "text/plain", data: Data("content".utf8))
    }
}

/// A request as the server received it.
private struct ReceivedRequest {
    let line: String
    let contentType: String?
    let body: String
}

private actor ReceivedRequests {
    private(set) var last: ReceivedRequest?

    func add(_ request: ReceivedRequest) {
        last = request
    }
}

private func withTemporaryFile(_ body: (URL) async throws -> Void) async throws {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try Data("content".utf8).write(to: file)
    defer { try? FileManager.default.removeItem(at: file) }
    try await body(file)
}

/// Runs a server that records every request and answers with what its path names, and a client of it.
private func withUploadServer(_ body: (UploadsBodiesApi, ReceivedRequests) async throws -> Void) async throws {
    let received = ReceivedRequests()
    let app = try await Application.make(.testing)
    do {
        for method in [HTTPMethod.POST, .PUT, .PATCH] {
            app.on(method, ":body", ":response", body: .collect) { request in
                await received.add(ReceivedRequest(
                    line: "\(request.method.rawValue) \(request.url.path) accepts \(request.headers.first(name: .accept) ?? "nothing")",
                    contentType: request.headers.first(name: .contentType),
                    body: request.body.string ?? "",
                ))
                return switch request.parameters.get("response") {
                    case "archive": Response(headers: ["Content-Type": "application/zip"], body: .init(string: "archive"))
                    case "receipt": Response(headers: ["Content-Type": "application/json"], body: .init(string: #"{"id":"r1"}"#))
                    default: Response()
                }
            }
        }
        try await app.server.start(address: .hostname("127.0.0.1", port: 0))
        let port = try #require(app.http.server.shared.localAddress?.port)
        let baseURL = try #require(URL(string: "http://127.0.0.1:\(port)"))
        try await body(UploadsBodiesApi(client: makeClient(baseURL: baseURL)), received)
    } catch {
        await app.server.shutdown()
        try? await app.asyncShutdown()
        throw error
    }
    await app.server.shutdown()
    try await app.asyncShutdown()
}

private struct FixedBaseURL: BaseURLProvider {
    let baseURL: URL?
}

private struct NoApiKey: ApiKeyProvider {
    let apiKey: String? = nil
}

private func makeClient(baseURL: URL) -> RestClient {
    #if canImport(Combine)
        RestClient(
            baseURLProvider: FixedBaseURL(baseURL: baseURL),
            apiKeyProvider: NoApiKey(),
            service: NetworkService(configuration: .ephemeral),
            headerProvider: nil,
            errorSubject: PassthroughSubject(),
        )
    #else
        RestClient(
            baseURLProvider: FixedBaseURL(baseURL: baseURL),
            apiKeyProvider: NoApiKey(),
            service: NetworkService(configuration: .ephemeral),
            headerProvider: nil,
        )
    #endif
}
