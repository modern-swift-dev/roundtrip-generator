import Api
import Foundation
import RoundTrip
import RoundTripREST
import Synchronization
import Testing
import Vapor
#if canImport(Combine)
    import Combine
#endif

/// A page's `next` value is resolved against the base URL, and only that server gets the operation's headers.
@Suite(.timeLimit(.minutes(1))) struct NextPageClientTests {
    private static let privateHeaders = ["Authorization", "X-Trace-Id", "Cookie", "X-Default"]

    @Test(arguments: ["", "/", "/api/v1", "/api/v1/"])
    func `relative next is resolved against the base URL`(basePath: String) async throws {
        try await withServer { api in
            let client = Client(baseURL: api.url + basePath)

            for next in ["/other/items?page=2", "items?page=2", "?page=2", "../items?page=2"] {
                _ = try await client.nextPage(next)
            }

            let directory = basePath.hasPrefix("/api") ? "/api/v1/" : "/"
            let parent = basePath.hasPrefix("/api") ? "/api/" : "/"
            let requests = await api.requests
            #expect(requests.map(\.uri) == ["/other/items?page=2", "\(directory)items?page=2", "\(directory)?page=2", "\(parent)items?page=2"])
            for request in requests {
                #expect(Self.privateHeaders.map { request.headers.first(name: $0) } == ["Bearer key", "trace", "sample_session=session", "default"])
            }
        }
    }

    @Test func `next on the base URL's origin keeps the headers`() async throws {
        try await withServer { api in
            _ = try await Client(baseURL: api.url + "/api").nextPage(api.url.uppercased() + "/next?page=2")

            let request = try #require(await api.requests.first)
            #expect(request.uri == "/next?page=2")
            #expect(Self.privateHeaders.map { request.headers.first(name: $0) } == ["Bearer key", "trace", "sample_session=session", "default"])
        }
    }

    @Test(arguments: ["http:", ""])
    func `next on another origin is called without the headers`(scheme: String) async throws {
        try await withServer { api in
            try await withServer { foreign in
                let client = Client(baseURL: api.url)

                let page = try await client.nextPage(scheme + foreign.url.dropFirst("http:".count) + "/next?page=2")

                #expect(page.response?.statusCode == 200)
                #expect(page.value.results.isEmpty)
                let request = try #require(await foreign.requests.first)
                #expect(request.uri == "/next?page=2")
                #expect(request.headers.first(name: "Accept") == "application/json")
                #expect(Self.privateHeaders.filter { request.headers.contains(name: $0) } == [])
                #expect(await api.requests.isEmpty)
            }
        }
    }

    @Test(arguments: [(HTTPStatus.unauthorized, "{}"), (.ok, "not a page")])
    func `a failure on another origin is thrown and published`(status: HTTPStatus, body: String) async throws {
        try await withServer(status: status, body: body) { foreign in
            let client = Client(baseURL: "http://127.0.0.1:1")

            let error = await #expect(throws: ApiError.self) {
                _ = try await client.nextPage(foreign.url + "/next")
            }

            switch error {
                case .invalidStatusCode(401, _): #expect(status == .unauthorized)
                case .responseDecodingFailed: #expect(status == .ok)
                default: Issue.record("Unexpected error \(String(describing: error))")
            }
            #if canImport(Combine)
                let thrown = try #require(error)
                #expect(client.published.errors.withLock { $0 }.map(String.init(describing:)) == [String(describing: thrown)])
            #endif
            // The token refresher is not asked for a token to retry with.
            #expect(await foreign.requests.count == 1)
        }
    }
}

/// The generated client of the sample's paged operation, with a default header.
private struct Client {
    private let api: ShowcaseSampleModelsApi
    let published = Published()
    #if canImport(Combine)
        private let subscription: AnyCancellable
    #endif

    init(baseURL: String) {
        let service = NetworkService(configuration: .ephemeral, accessTokenRefresher: Refresher())
        #if canImport(Combine)
            let errors = PassthroughSubject<ApiError, Never>()
            let published = published
            subscription = errors.sink { error in published.errors.withLock { $0.append(error) } }
            api = ShowcaseSampleModelsApi(client: RestClient(
                baseURLProvider: FixedBaseURL(baseURL: URL(string: baseURL)),
                apiKeyProvider: FixedApiKey(apiKey: "Bearer key"),
                service: service,
                headerProvider: DefaultHeader(),
                errorSubject: errors
            ))
        #else
            api = ShowcaseSampleModelsApi(client: RestClient(
                baseURLProvider: FixedBaseURL(baseURL: URL(string: baseURL)),
                apiKeyProvider: FixedApiKey(apiKey: "Bearer key"),
                service: service,
                headerProvider: DefaultHeader()
            ))
        #endif
    }

    func nextPage(_ next: String) async throws -> ApiOperationResult<ShowcaseSampleModelsApi.FollowRuntimeUrlOperation.Response> {
        let next = try #require(URL(string: next))
        return try await api.getNextPage(
            .init(next: next, results: []),
            request: .init(requestPath: next, traceId: "trace", sampleSession: "session")
        )
    }
}

private final class Published: Sendable {
    let errors = Mutex<[ApiError]>([])
}

private struct FixedBaseURL: BaseURLProvider {
    let baseURL: URL?
}

private struct FixedApiKey: ApiKeyProvider {
    let apiKey: String?
}

private struct DefaultHeader: DefaultHttpHeaderProvider {
    func provideDefaultHeaders() -> [String: String] {
        ["X-Default": "default"]
    }
}

private final class Refresher: AccessTokenRefresher {
    func refreshAccessToken(after _: String, execute _: @escaping NetworkRequestExecutor) async throws -> String? {
        "refreshed"
    }
}

/// A server that records what it receives and always answers the same.
private struct Server {
    struct Received {
        let uri: String
        let headers: HTTPHeaders
    }

    actor Log {
        private(set) var requests: [Received] = []

        func add(_ request: Received) {
            requests.append(request)
        }
    }

    let url: String
    let log: Log

    var requests: [Received] {
        get async { await log.requests }
    }
}

private func withServer(status: HTTPStatus = .ok, body: String = #"{"results":[]}"#, _ use: (Server) async throws -> Void) async throws {
    let app = try await Application.make(.testing)
    let log = Server.Log()
    do {
        let respond: @Sendable (Request) async -> Response = { request in
            await log.add(.init(uri: request.url.string, headers: request.headers))
            return Response(status: status, headers: ["Content-Type": "application/json"], body: .init(string: body))
        }
        app.get(use: respond)
        app.get("**", use: respond)
        try await app.server.start(address: .hostname("127.0.0.1", port: 0))
        let port = try #require(app.http.server.shared.localAddress?.port)
        try await use(Server(url: "http://127.0.0.1:\(port)", log: log))
    } catch {
        await app.server.shutdown()
        try? await app.asyncShutdown()
        throw error
    }
    await app.server.shutdown()
    try await app.asyncShutdown()
}
