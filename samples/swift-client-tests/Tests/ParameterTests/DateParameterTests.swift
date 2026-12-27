import Api
import Foundation
import RoundTrip
import Testing

/// Date parameters of the generated Swift client in every location, as text and as a generated Vapor server reads them.
@Suite(.timeLimit(.minutes(1))) struct DateParameterTests {
    /// 23:59:59.123 in UTC, which is another day in most time zones.
    private static let instant = Date(timeIntervalSince1970: 1_709_251_199.123)
    private static let day = Date(timeIntervalSince1970: 1_709_164_800)

    @Test func `days and instants are sent in UTC in every location`() throws {
        let request = try Self.request(optional: Self.instant).buildRequest(baseUrl: URL(string: "https://example.com"), encoder: JSONEncoder())

        let url = try #require(request.url.flatMap { URLComponents(url: $0, resolvingAgainstBaseURL: false) })
        #expect(url.path == "/showcase/parameters/dates/2024-02-29/2024-02-29T23:59:59.123Z")
        let query = try #require(url.queryItems)
        #expect(Set(query) == [
            URLQueryItem(name: "query_day", value: "2024-02-29"),
            URLQueryItem(name: "query_instant", value: "2024-02-29T23:59:59.123Z")
        ])
        #expect(request.value(forHTTPHeaderField: "X-Day") == "2024-02-29")
        #expect(request.value(forHTTPHeaderField: "X-Instant") == "2024-02-29T23:59:59.123Z")
        let cookies = request.value(forHTTPHeaderField: "Cookie")?.removingPercentEncoding
        #expect(cookies == "cookie_day=2024-02-29; cookie_instant=2024-02-29T23:59:59.123Z")
    }

    @Test func `optional dates are left out when not given`() throws {
        let request = try Self.request(optional: nil).buildRequest(baseUrl: URL(string: "https://example.com"), encoder: JSONEncoder())

        #expect(request.url?.query == "query_day=2024-02-29")
        #expect(request.value(forHTTPHeaderField: "X-Day") == nil)
        #expect(request.value(forHTTPHeaderField: "Cookie") == "cookie_day=2024-02-29")
    }

    @Test func `a generated server reads the dates the client sent`() async throws {
        try await withEchoServer { client in
            let response = try await ShowcaseParametersApi(client: client).echoDates(request: Self.request(optional: Self.instant))

            let expected = [Self.day, Self.instant, Self.day, Self.instant, Self.day, Self.instant, Self.day, Self.instant]
            #expect(response.value.dates.map(milliseconds) == expected.map(milliseconds))
        }
    }

    @Test func `a generated server reads the days and times the client sent`() async throws {
        func hour(_ hours: UInt) -> Time {
            Time(hours: hours, minutes: 0, seconds: 0)
        }
        let body = ShowcaseParametersApi.TimeEcho(days: [TimelessDate(year: 2024, month: 2, day: 29)], times: [hour(8)])

        try await withEchoServer { client in
            let response = try await ShowcaseParametersApi(client: client).echoTimes(
                request: .init(pathTime: hour(9), queryTime: hour(10), headerTime: hour(11), cookieTime: hour(12), body: body),
            )

            #expect(response.value.days == body.days)
            #expect(response.value.times == [hour(8), hour(9), hour(10), hour(11), hour(12)])
        }
    }

    private static func request(optional: Date?) -> ShowcaseParametersApi.EchoDatesOperation.Request {
        .init(
            pathDay: instant,
            pathInstant: instant,
            queryDay: instant,
            queryInstant: optional,
            headerDay: optional,
            headerInstant: instant,
            cookieDay: instant,
            cookieInstant: optional,
        )
    }

    private func milliseconds(_ date: Date) -> Int64 {
        Int64((date.timeIntervalSince1970 * 1000).rounded())
    }
}
