import App
import Foundation
import RoundTrip
import RoundTripREST
import Testing
import Vapor
#if canImport(Combine)
    import Combine
#endif

/// Runs a generated Vapor server that answers with the parameters it received, and a client of it.
func withEchoServer(_ body: (RestClient) async throws -> Void) async throws {
    let app = try await Application.make(.testing)
    do {
        try ShowcaseParametersController(service: EchoingService(), security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
        try await app.server.start(address: .hostname("127.0.0.1", port: 0))
        let port = try #require(app.http.server.shared.localAddress?.port)
        let baseURL = try #require(URL(string: "http://127.0.0.1:\(port)"))
        try await body(makeClient(baseURL: baseURL))
    } catch {
        await app.server.shutdown()
        try? await app.asyncShutdown()
        throw error
    }
    await app.server.shutdown()
    try await app.asyncShutdown()
}

private struct EchoingService: ShowcaseParametersService {
    func echoDates(_ request: ShowcaseParametersEchoDatesOperationRequest) async throws -> GeneratedResponse<ShowcaseParametersDateEcho> {
        let dates = [
            request.pathDay, request.pathInstant,
            request.queryDay, request.queryInstant,
            request.headerDay, request.headerInstant,
            request.cookieDay, request.cookieInstant
        ]
        return GeneratedResponse(value: ShowcaseParametersDateEcho(dates: dates.compactMap(\.self)))
    }

    func echoTimes(_ request: ShowcaseParametersEchoTimesOperationRequest) async throws -> GeneratedResponse<ShowcaseParametersTimeEcho> {
        let parameters = [request.pathTime, request.queryTime, request.headerTime, request.cookieTime].compactMap(\.self)
        return GeneratedResponse(value: ShowcaseParametersTimeEcho(days: request.body.days, times: request.body.times + parameters))
    }

    func echoNames(_: ShowcaseParametersEchoNamesOperationRequest) async throws -> GeneratedResponse<AsyncThrowingStream<ShowcaseParametersEchoNamesOperationEvent, any Error>> {
        throw Abort(.notImplemented)
    }

    func echoParts(_: ShowcaseParametersEchoPartsOperationRequest) async throws -> GeneratedResponse<[String]> {
        throw Abort(.notImplemented)
    }

    func echoValues(_ request: ShowcaseParametersEchoValuesOperationRequest) async throws -> GeneratedResponse<ShowcaseParametersValueEcho> {
        GeneratedResponse(value: ShowcaseParametersValueEcho(
            pathNumbers: request.pathNumbers,
            count: request.count,
            signed: request.signed,
            unsigned: request.unsigned,
            wide: request.wide,
            whole: request.whole,
            flag: request.flag,
            visibility: request.visibility,
            text: request.text,
            filterName: request.filterName,
            numbers: request.numbers,
            unsignedNumbers: request.unsignedNumbers,
            texts: request.texts,
            defaulted: request.defaulted,
            headerNumber: request.headerNumber,
            headerText: request.headerText,
            headerNumbers: request.headerNumbers,
            headerTexts: request.headerTexts,
            cookieNumber: request.cookieNumber,
            cookieNumbers: request.cookieNumbers,
        ))
    }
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
