// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseRoutesController: Sendable {
    private let service: any ShowcaseRoutesService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any ShowcaseRoutesService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.GET, .constant("showcase"), .constant("routes"), .constant("users"), .parameter("id"), use: getUser)
            routes.on(.DELETE, .constant("showcase"), .constant("routes"), .constant("users"), .parameter("user_id"), use: deleteUser)
            routes.on(.GET, .constant("showcase"), .constant("routes"), .constant("users"), .parameter("id"), .constant("posts"), use: listPosts)
            // Vapor's router stops at a fixed segment and does not try the parameter in its place.
            routes.on(.GET, .constant("showcase"), .constant("routes"), .constant("users"), .constant("me"), .constant("posts")) { req in
                req.parameters.set("id", to: "me")
                return try await self.listPosts(req: req)
            }
            routes.on(.GET, .constant("showcase"), .constant("routes"), .constant("users"), .parameter("id"), .constant("posts"), .parameter("id_2"), use: getPost)
            // Vapor's router stops at a fixed segment and does not try the parameter in its place.
            routes.on(.GET, .constant("showcase"), .constant("routes"), .constant("users"), .constant("me"), .constant("posts"), .parameter("id_2")) { req in
                req.parameters.set("id", to: "me")
                return try await self.getPost(req: req)
            }
            routes.on(.GET, .constant("showcase"), .constant("routes"), .constant("users"), .constant("me"), use: getMe)
            routes.on(.GET, .constant("showcase"), .constant("routes"), .constant("teams"), .constant("my%20team"), .parameter("section"), use: getMyTeamSection)
            routes.on(.GET, .constant("showcase"), .constant("routes"), .constant("teams"), .parameter("team"), .parameter("section"), .parameter("entry"), use: getTeamEntry)
            // Vapor's router stops at a fixed segment and does not try the parameter in its place.
            routes.on(.GET, .constant("showcase"), .constant("routes"), .constant("teams"), .constant("my%20team"), .parameter("section"), .parameter("entry")) { req in
                req.parameters.set("team", to: "my%20team")
                return try await self.getTeamEntry(req: req)
            }

    }
    private func getUser(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let id = try GeneratedRequestValueParser.requiredString(req.parameters.get("id"), name: "id")
            let serviceRequest = ShowcaseRoutesGetUserOperationRequest(
                id: id
            )
            let serviceResponse = try await self.service.getUser(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func deleteUser(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let userId = try GeneratedRequestValueParser.requiredString(req.parameters.get("user_id"), name: "user_id")
            let serviceRequest = ShowcaseRoutesDeleteUserOperationRequest(
                userId: userId
            )
            let serviceResponse = try await self.service.deleteUser(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func listPosts(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let userId = try GeneratedRequestValueParser.requiredString(req.parameters.get("id"), name: "user_id")
            let serviceRequest = ShowcaseRoutesListPostsOperationRequest(
                userId: userId
            )
            let serviceResponse = try await self.service.listPosts(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func getPost(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let owner = try GeneratedRequestValueParser.requiredString(req.parameters.get("id"), name: "owner")
            let id = try GeneratedRequestValueParser.requiredString(req.parameters.get("id_2"), name: "id")
            let serviceRequest = ShowcaseRoutesGetPostOperationRequest(
                owner: owner,
                id: id
            )
            let serviceResponse = try await self.service.getPost(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func getMe(req: Request) async throws -> Response {
            let serviceRequest = ShowcaseRoutesGetMeOperationRequest()
            let serviceResponse = try await self.service.getMe(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func getMyTeamSection(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let section = try GeneratedRequestValueParser.requiredString(req.parameters.get("section"), name: "section")
            let serviceRequest = ShowcaseRoutesGetMyTeamSectionOperationRequest(
                section: section
            )
            let serviceResponse = try await self.service.getMyTeamSection(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func getTeamEntry(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let team = try GeneratedRequestValueParser.requiredString(req.parameters.get("team"), name: "team")
            let kind = try GeneratedRequestValueParser.requiredString(req.parameters.get("section"), name: "kind")
            let entry = try GeneratedRequestValueParser.requiredString(req.parameters.get("entry"), name: "entry")
            let serviceRequest = ShowcaseRoutesGetTeamEntryOperationRequest(
                team: team,
                kind: kind,
                entry: entry
            )
            let serviceResponse = try await self.service.getTeamEntry(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
}
