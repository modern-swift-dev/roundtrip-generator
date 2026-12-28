// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST

// sourcery: AutoMockable
public protocol UploadsBodiesApiAsyncAwaitProtocol: Sendable {
    func fileForNothing(
        request: UploadsBodiesApi.FileForNothingOperation.Request, progress: Progress?
    ) async throws -> ApiResponse
    func fileForArchive(
        request: UploadsBodiesApi.FileForArchiveOperation.Request, progress: Progress?
    ) async throws -> ApiResponse
    func fileForReceipt(
        request: UploadsBodiesApi.FileForReceiptOperation.Request, progress: Progress?
    ) async throws -> ApiOperationResult<UploadsBodiesApi.FileForReceiptOperation.Response>
    func partsForNothing(
        request: UploadsBodiesApi.PartsForNothingOperation.Request, progress: Progress?
    ) async throws -> ApiResponse
    func partsForArchive(
        request: UploadsBodiesApi.PartsForArchiveOperation.Request, progress: Progress?
    ) async throws -> ApiResponse
    func partsForReceipt(
        request: UploadsBodiesApi.PartsForReceiptOperation.Request, progress: Progress?
    ) async throws -> ApiOperationResult<UploadsBodiesApi.PartsForReceiptOperation.Response>
    func bytesForNothing(
        request: UploadsBodiesApi.BytesForNothingOperation.Request
    ) async throws -> ApiResponse
    func bytesForArchive(
        request: UploadsBodiesApi.BytesForArchiveOperation.Request
    ) async throws -> ApiResponse
    func bytesForReceipt(
        request: UploadsBodiesApi.BytesForReceiptOperation.Request
    ) async throws -> ApiOperationResult<UploadsBodiesApi.BytesForReceiptOperation.Response>
}

public final class UploadsBodiesApi: UploadsBodiesApiAsyncAwaitProtocol, Sendable {
    private let client: any RestClientProtocol
    public init(client: any RestClientProtocol) {
        self.client = client
    }
    public func fileForNothing(request: FileForNothingOperation.Request, progress: Progress?) async throws -> ApiResponse {
        return try await client.upload(
            request: request,
            fileUrl: request.body,
            progress: progress,
            validStatusCode: [200]
        )
    }
    public func fileForArchive(request: FileForArchiveOperation.Request, progress: Progress?) async throws -> ApiResponse {
        return try await client.upload(
            request: request,
            fileUrl: request.body,
            progress: progress,
            validStatusCode: [200]
        )
    }
    public func fileForReceipt(request: FileForReceiptOperation.Request, progress: Progress?) async throws -> ApiOperationResult<FileForReceiptOperation.Response> {
        return try await client.upload(
            request: request,
            fileUrl: request.body,
            progress: progress,
            validStatusCode: [200]
        )
    }
    public func partsForNothing(request: PartsForNothingOperation.Request, progress: Progress?) async throws -> ApiResponse {
        return try await client.postMultipart(
            request: request,
            progress: progress,
            validStatusCode: [200]
        )
    }
    public func partsForArchive(request: PartsForArchiveOperation.Request, progress: Progress?) async throws -> ApiResponse {
        return try await client.postMultipart(
            request: request,
            progress: progress,
            validStatusCode: [200]
        )
    }
    public func partsForReceipt(request: PartsForReceiptOperation.Request, progress: Progress?) async throws -> ApiOperationResult<PartsForReceiptOperation.Response> {
        return try await client.postMultipart(
            request: request,
            progress: progress,
            validStatusCode: [200]
        )
    }
    public func bytesForNothing(request: BytesForNothingOperation.Request) async throws -> ApiResponse {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func bytesForArchive(request: BytesForArchiveOperation.Request) async throws -> ApiResponse {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func bytesForReceipt(request: BytesForReceiptOperation.Request) async throws -> ApiOperationResult<BytesForReceiptOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
}