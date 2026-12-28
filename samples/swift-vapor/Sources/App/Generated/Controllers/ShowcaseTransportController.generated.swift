// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseTransportController: Sendable {
    private let service: any ShowcaseTransportService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any ShowcaseTransportService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.POST, .constant("showcase"), .constant("uploads"), .constant("multipart"), body: .stream, use: uploadMultipart)
            routes.on(.POST, .constant("showcase"), .constant("uploads"), .constant("file"), body: .stream, use: uploadFile)
            routes.on(.POST, .constant("showcase"), .constant("uploads"), .constant("binary"), body: .stream, use: uploadBinary)
            routes.on(.POST, .constant("showcase"), .constant("uploads"), .constant("image"), body: .stream, use: uploadImage)
            routes.on(.DELETE, .constant("showcase"), .constant("uploads"), body: .stream, use: deleteWithBody)

    }
    private func uploadMultipart(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.upload)
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let securityRequest = GeneratedSecurityRequest(request: req, headers: requestHeaders, operationID: "Showcase.Transport.UploadMultipart")
            try await self.security.requireAuthorization(securityRequest)
            let requestQuery = try GeneratedRequestQuery(request: req)
            let compress = (try GeneratedRequestValueParser.optional(requestQuery.value("compress"), name: "compress", as: Bool.self)) ?? false
            let apiKey = try GeneratedRequestValueParser.requiredString(requestHeaders["Authorization"], name: "Authorization")
            let multipartForm = try GeneratedMultipartForm(request: req)
            let body = ShowcaseTransportUploadMultipartOperationMultipartBody(
                file: multipartForm.part("file"),
                metadata: multipartForm.part("metadata"),
                attachments: try multipartForm.parts("attachments", maximum: 2)
            )
            let serviceRequest = ShowcaseTransportUploadMultipartOperationRequest(
                compress: compress,
                apiKey: apiKey,
                body: body
            )
            let serviceResponse = try await self.service.uploadMultipart(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200, 201])
    }
    private func uploadFile(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.upload)
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let securityRequest = GeneratedSecurityRequest(request: req, headers: requestHeaders, operationID: "Showcase.Transport.UploadFile")
            try await self.security.requireAuthorization(securityRequest)
            let apiKey = try GeneratedRequestValueParser.requiredString(requestHeaders["Authorization"], name: "Authorization")
            let body = try GeneratedBodyReader.data(from: req)
            let serviceRequest = ShowcaseTransportUploadFileOperationRequest(
                apiKey: apiKey,
                body: body
            )
            let serviceResponse = try await self.service.uploadFile(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200, 201])
    }
    private func uploadBinary(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.upload)
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let securityRequest = GeneratedSecurityRequest(request: req, headers: requestHeaders, operationID: "Showcase.Transport.UploadBinary")
            try await self.security.requireAuthorization(securityRequest)
            let contentMd5 = GeneratedRequestValueParser.optionalString(requestHeaders["Content-MD5"])
            let apiKey = try GeneratedRequestValueParser.requiredString(requestHeaders["Authorization"], name: "Authorization")
            let body = try GeneratedBodyReader.data(from: req, expectedContentType: "application/octet-stream")
            let serviceRequest = ShowcaseTransportUploadBinaryOperationRequest(
                contentMd5: contentMd5,
                apiKey: apiKey,
                body: body
            )
            let serviceResponse = try await self.service.uploadBinary(serviceRequest)
            return try GeneratedResponseEncoder.binary(serviceResponse, contentType: "application/zip", validStatusCodes: [200, 202])
    }
    private func uploadImage(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.upload)
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let securityRequest = GeneratedSecurityRequest(request: req, headers: requestHeaders, operationID: "Showcase.Transport.UploadImage")
            try await self.security.requireAuthorization(securityRequest)
            let apiKey = try GeneratedRequestValueParser.requiredString(requestHeaders["Authorization"], name: "Authorization")
            let body = try GeneratedBodyReader.data(from: req, expectedContentType: "image/*")
            let serviceRequest = ShowcaseTransportUploadImageOperationRequest(
                apiKey: apiKey,
                body: body
            )
            let serviceResponse = try await self.service.uploadImage(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200, 201])
    }
    private func deleteWithBody(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let securityRequest = GeneratedSecurityRequest(request: req, headers: requestHeaders, operationID: "Showcase.Transport.DeleteWithBody")
            try await self.security.requireAuthorization(securityRequest)
            let apiKey = try GeneratedRequestValueParser.requiredString(requestHeaders["Authorization"], name: "Authorization")
            let body = try GeneratedBodyReader.json(ShowcaseTransportDeleteReceiptRequest.self, from: req)
            let serviceRequest = ShowcaseTransportDeleteWithBodyOperationRequest(
                apiKey: apiKey,
                body: body
            )
            let serviceResponse = try await self.service.deleteWithBody(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200, 202])
    }
}
