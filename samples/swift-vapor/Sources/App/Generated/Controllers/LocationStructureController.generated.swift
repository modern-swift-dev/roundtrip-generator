// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct LocationStructureController: Sendable {
    private let service: any LocationStructureService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any LocationStructureService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.POST, .constant("structure"), body: .stream, use: create)
            routes.on(.PUT, .constant("structure"), .parameter("structure_id"), body: .stream, use: update)
            routes.on(.PATCH, .constant("structure"), .parameter("structure_id"), body: .stream, use: patch)
            routes.on(.DELETE, .constant("structure"), .parameter("structure_id"), use: delete)
            routes.on(.GET, .constant("structure"), use: list)
            routes.on(.GET, .constant("structure"), .parameter("structure_id"), use: get)

    }
    private func create(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let body = try GeneratedBodyReader.json(LocationStructureStructure.self, from: req)
            let serviceRequest = LocationStructureCreateOperationRequest(
                body: body
            )
            let serviceResponse = try await self.service.create(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200, 201])
    }
    private func update(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            try GeneratedRequestEncoding.validate(req.url.path)
            let structureId = try GeneratedRequestValueParser.required(req.parameters.get("structure_id"), name: "structure_id", as: Int64.self)
            let body = try GeneratedBodyReader.json(LocationStructureStructure.self, from: req)
            let serviceRequest = LocationStructureUpdateOperationRequest(
                structureId: structureId,
                body: body
            )
            let serviceResponse = try await self.service.update(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func patch(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            try GeneratedRequestEncoding.validate(req.url.path)
            let structureId = try GeneratedRequestValueParser.required(req.parameters.get("structure_id"), name: "structure_id", as: Int64.self)
            let body = try GeneratedBodyReader.json(LocationStructurePatchedStructure.self, from: req)
            let serviceRequest = LocationStructurePatchOperationRequest(
                structureId: structureId,
                body: body
            )
            let serviceResponse = try await self.service.patch(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func delete(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let structureId = try GeneratedRequestValueParser.required(req.parameters.get("structure_id"), name: "structure_id", as: Int64.self)
            let serviceRequest = LocationStructureDeleteOperationRequest(
                structureId: structureId
            )
            let serviceResponse = try await self.service.delete(serviceRequest)
            return try GeneratedResponseEncoder.empty(serviceResponse, validStatusCodes: [200, 204, 205])
    }
    private func list(req: Request) async throws -> Response {
            let requestQuery = try GeneratedRequestQuery(request: req)
            let text = try GeneratedRequestValueParser.optionalString(requestQuery.value("text"))
            let type = try GeneratedRequestValueParser.requiredStringRawEnumArray(requestQuery.value("type"), name: "type", as: StructureType.self)
            let serviceRequest = LocationStructureListOperationRequest(
                text: text,
                type: type
            )
            let serviceResponse = try await self.service.list(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func get(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let structureId = try GeneratedRequestValueParser.required(req.parameters.get("structure_id"), name: "structure_id", as: Int64.self)
            let serviceRequest = LocationStructureGetOperationRequest(
                structureId: structureId
            )
            let serviceResponse = try await self.service.get(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
}
