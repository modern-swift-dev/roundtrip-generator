import App
import Foundation
import Testing
import Vapor

/// The server reads days only as `yyyy-MM-dd` and times only as `HH:mm:ss`, in parameters and in JSON.
@Suite(.timeLimit(.minutes(1))) struct DaysAndTimesHTTPTests {
    private static let invalidTimes = ["99:99", "09:00", "9:0:0", "+1:+2:+3", "24:00:00", "09:60:00", "09:00:60", "09:00:00.5", "09:00:00Z", "soon"]
    private static let invalidDays = ["not a day", "2024-2-3", "+024-02-03", "2025-02-29", "2024-13-01", "2024-02-03T00:00:00Z"]

    @Test func `whole minutes are read and written with seconds in every location`() async throws {
        try await withParametersServer { server in
            let response = try await server.times(body: #"{"days":["2024-02-29"],"times":["09:00:00","23:59:59"]}"#)
            #expect(response.status == .ok)

            let echo = try JSONDecoder().decode([String: [String]].self, from: Data(response.body.utf8))
            #expect(echo == ["days": ["2024-02-29"], "times": ["09:00:00", "23:59:59", "09:00:00", "10:00:00", "11:00:00", "12:00:00"]])
        }
    }

    @Test func `invalid times are client errors in every location`() async throws {
        try await withParametersServer { server in
            for time in Self.invalidTimes {
                let responses = try await [
                    server.times(path: time),
                    server.times(query: time),
                    server.times(header: time),
                    server.times(cookie: time),
                    server.times(body: #"{"days":[],"times":["\#(time)"]}"#)
                ]
                #expect(responses.map(\.status) == Array(repeating: .badRequest, count: 5), "\(time)")
            }
        }
    }

    @Test func `invalid days are client errors in parameters and bodies`() async throws {
        try await withParametersServer { server in
            let valid = try await server.day("2024-02-29")
            #expect(valid.status == .ok)
            for day in Self.invalidDays {
                let responses = try await [
                    server.day(day),
                    server.times(body: #"{"days":["\#(day)"],"times":[]}"#)
                ]
                #expect(responses.map(\.status) == [.badRequest, .badRequest], "\(day)")
            }
        }
    }

    private func withParametersServer(_ body: (TestServer) async throws -> Void) async throws {
        func register(on app: Application) throws {
            try ShowcaseParametersController(service: EchoingParametersService(), security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
        }
        try await TestServer.run(register, body: body)
    }
}

private extension TestServer {
    func times(
        path: String = "09:00:00",
        query: String = "10:00:00",
        header: String = "11:00:00",
        cookie: String = "12:00:00",
        body: String = #"{"days":[],"times":[]}"#,
    ) async throws -> (status: HTTPStatus, body: String) {
        let response = try await response(
            .POST,
            "/showcase/parameters/times/\(encoded(path))?query_time=\(encoded(query))",
            headers: ["Content-Type": "application/json", "X-Time": header, "Cookie": "cookie_time=\(encoded(cookie))"],
            body: body,
        )
        return (response.status, response.body)
    }

    func day(_ day: String) async throws -> (status: HTTPStatus, body: String) {
        let instant = "2024-02-29T00:00:00Z"
        let response = try await response(
            .GET,
            "/showcase/parameters/dates/2024-02-29/\(instant)?query_day=\(encoded(day))",
            headers: ["X-Instant": instant, "Cookie": "cookie_day=2024-02-29"],
            body: "",
        )
        return (response.status, response.body)
    }

    private func encoded(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? value
    }
}

private struct EchoingParametersService: ShowcaseParametersService {
    func echoDates(_ request: ShowcaseParametersEchoDatesOperationRequest) async throws -> GeneratedResponse<ShowcaseParametersDateEcho> {
        GeneratedResponse(value: ShowcaseParametersDateEcho(dates: [request.queryDay]))
    }

    func echoValues(_: ShowcaseParametersEchoValuesOperationRequest) async throws -> GeneratedResponse<ShowcaseParametersValueEcho> {
        throw Abort(.notImplemented)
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
}
