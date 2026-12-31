import App
import Foundation
import Testing
import Vapor

/// The generated server starts and routes when operations have different names or a fixed segment where another has a placeholder.
@Suite(.timeLimit(.minutes(1))) struct RouteHTTPTests {
    @Test func `every request reaches the operation that matches its path`() async throws {
        func register(on app: Application) throws {
            try ShowcaseRoutesController(service: EchoingService(), security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
        }
        try await TestServer.run(register) { server in
            for (method, path, expected) in [
                (HTTPMethod.GET, "/showcase/routes/users/a", Echo(operation: "getUser", values: ["a"])),
                (.DELETE, "/showcase/routes/users/a", Echo(operation: "deleteUser", values: ["a"])),
                (.GET, "/showcase/routes/users/a/posts", Echo(operation: "listPosts", values: ["a"])),
                (.GET, "/showcase/routes/users/a/posts/b", Echo(operation: "getPost", values: ["a", "b"])),
                // Vapor's router does not try a parameter once a fixed segment matched.
                (.GET, "/showcase/routes/users/me", Echo(operation: "getMe", values: [])),
                (.GET, "/showcase/routes/users/me/posts", Echo(operation: "listPosts", values: ["me"])),
                (.GET, "/showcase/routes/users/me/posts/b", Echo(operation: "getPost", values: ["me", "b"])),
                (.GET, "/showcase/routes/teams/my%20team/photos", Echo(operation: "getMyTeamSection", values: ["photos"])),
                (.GET, "/showcase/routes/teams/my%20team/photos/1", Echo(operation: "getTeamEntry", values: ["my team", "photos", "1"])),
                (.GET, "/showcase/routes/teams/a/photos/1", Echo(operation: "getTeamEntry", values: ["a", "photos", "1"]))
            ] {
                let response = try await server.response(method, path)
                #expect(response.status == .ok, "\(path)")
                #expect((try? JSONDecoder().decode(Echo.self, from: Data(response.body.utf8))) == expected, "\(path)")
            }
        }
    }
}

private struct Echo: Decodable, Equatable {
    let operation: String
    let values: [String]
}

private struct EchoingService: ShowcaseRoutesService {
    func getUser(_ request: ShowcaseRoutesGetUserOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        GeneratedResponse(value: ShowcaseRoutesRouteEcho(operation: "getUser", values: [request.id]))
    }

    func deleteUser(_ request: ShowcaseRoutesDeleteUserOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        GeneratedResponse(value: ShowcaseRoutesRouteEcho(operation: "deleteUser", values: [request.userId]))
    }

    func listPosts(_ request: ShowcaseRoutesListPostsOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        GeneratedResponse(value: ShowcaseRoutesRouteEcho(operation: "listPosts", values: [request.userId]))
    }

    func getPost(_ request: ShowcaseRoutesGetPostOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        GeneratedResponse(value: ShowcaseRoutesRouteEcho(operation: "getPost", values: [request.owner, request.id]))
    }

    func getMe(_: ShowcaseRoutesGetMeOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        GeneratedResponse(value: ShowcaseRoutesRouteEcho(operation: "getMe", values: []))
    }

    func getMyTeamSection(_ request: ShowcaseRoutesGetMyTeamSectionOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        GeneratedResponse(value: ShowcaseRoutesRouteEcho(operation: "getMyTeamSection", values: [request.section]))
    }

    func getTeamEntry(_ request: ShowcaseRoutesGetTeamEntryOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        GeneratedResponse(value: ShowcaseRoutesRouteEcho(operation: "getTeamEntry", values: [request.team, request.kind, request.entry]))
    }
}
