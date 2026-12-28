import App
import Foundation
import Testing
import Vapor

/// The generated server matches the text of a path exactly, by the rule every generated server follows.
@Suite(.timeLimit(.minutes(1))) struct PathHTTPTests {
    @Test func `every server matches the same paths`() async throws {
        func register(on app: Application) throws {
            try ShowcasePathsController(service: EchoingService(), security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
        }
        // Vapor refuses the others: they have a placeholder in a part of a segment.
        let cases = try PathCase.all().filter { !["item", "itemCancel", "file", "price", "range"].contains($0.operation) }
        #expect(cases.count == 13)
        try await TestServer.run(register) { server in
            for pathCase in cases {
                let response = try await server.response(.GET, pathCase.target)
                #expect(response.status == .ok, "\(pathCase.operation)")
                let echo = try? JSONDecoder().decode(PathCase.Echo.self, from: Data(response.body.utf8))
                #expect(echo == PathCase.Echo(operation: pathCase.operation, values: pathCase.values))
            }
            #expect(try await server.status(.GET, "/showcase/paths/Case") == .notFound)
        }
    }
}

/// A row of `samples/path-cases.json`, which the tests of every generated server and client read.
private struct PathCase: Decodable {
    struct Echo: Decodable, Equatable {
        let operation: String
        let values: [String]
    }

    let operation: String
    let target: String
    let values: [String]

    static func all() throws -> [Self] {
        let samples = (0 ..< 4).reduce(URL(fileURLWithPath: #filePath)) { url, _ in url.deletingLastPathComponent() }
        return try JSONDecoder().decode([Self].self, from: Data(contentsOf: samples.appendingPathComponent("path-cases.json")))
    }
}

private struct EchoingService: ShowcasePathsService {
    private func echo(_ operation: String, _ values: String...) -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        GeneratedResponse(value: ShowcaseRoutesRouteEcho(operation: operation, values: values))
    }

    func plain(_: ShowcasePathsPlainOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        echo("plain")
    }

    func encoded(_: ShowcasePathsEncodedOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        echo("encoded")
    }

    func punctuation(_: ShowcasePathsPunctuationOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        echo("punctuation")
    }

    func punctuationEncoded(_: ShowcasePathsPunctuationEncodedOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        echo("punctuationEncoded")
    }

    func reserved(_: ShowcasePathsReservedOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        echo("reserved")
    }

    func quoted(_: ShowcasePathsQuotedOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        echo("quoted")
    }

    func percent(_: ShowcasePathsPercentOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        echo("percent")
    }

    func wildcards(_: ShowcasePathsWildcardsOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        echo("wildcards")
    }

    func batch(_: ShowcasePathsBatchOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        echo("batch")
    }

    func upper(_: ShowcasePathsUpperOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        echo("upper")
    }

    func lower(_: ShowcasePathsLowerOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        echo("lower")
    }

    func hyphen(_ request: ShowcasePathsHyphenOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        echo("hyphen", request.userId)
    }

    func symbols(_ request: ShowcasePathsSymbolsOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        echo("symbols", request.groupId)
    }
}
