import App
import Foundation
import Testing
import Vapor

/// The generated server reads query, header, cookie and path parameters by the rule every generated server follows.
@Suite(.timeLimit(.minutes(1))) struct ParameterHTTPTests {
    @Test(arguments: try ParameterCase.all())
    func `every server reads the same values`(parameterCase: ParameterCase) async throws {
        try await withServer { server in
            let response = try await server.response(.GET, parameterCase.target, headers: parameterCase.requestHeaders)

            #expect(Int(response.status.code) == parameterCase.status)
            guard let expected = parameterCase.expected else {
                return
            }
            let body = try JSONDecoder().decode([String: JSONValue].self, from: Data(response.body.utf8))
            for (name, value) in expected {
                #expect(body[name] ?? .null == value, "\(name)")
            }
        }
    }

    @Test func `text that is not valid percent-encoded UTF-8 is a client error`() async throws {
        try await withServer { server in
            for value in ["%ff", "%C3%28"] {
                let read = try await server.response(.GET, "/showcase/parameters/values/1?count=1&text=\(value)")
                #expect(read.status == .badRequest)

                let ignored = try await server.response(.GET, "/showcase/parameters/values/1?count=1&other=\(value)")
                #expect(ignored.status == .ok)
            }
        }
    }

    /// Foundation accepts characters that must be percent-encoded, such as brackets. On Apple platforms it then encodes the
    /// percent signs of the whole query or path a second time, so its escapes cannot be read any more.
    @Test func `characters that must be percent-encoded never change a value`() async throws {
        try await withServer { server in
            // The text and the filter that the service received, or `nil` for a `400`.
            func read(_ query: String) async throws -> [String?]? {
                let answer = try await server.rawResponse("/showcase/parameters/values/1?count=1&\(query)")
                guard !answer.hasPrefix("HTTP/1.1 400 ") else {
                    return nil
                }
                let body = try #require(answer.firstRange(of: "{").map { answer[$0.lowerBound...] })
                let echo = try JSONDecoder().decode(ShowcaseParametersValueEcho.self, from: Data(body.utf8))
                return [echo.text, echo.filterName]
            }

            #expect(try await read("text=a+b&filter[name]=c") == ["a b", "c"])
            #expect(try await read("text=a%2520b&filter%5Bname%5D=x%20y") == ["a%20b", "x y"])
            #expect(try await read("text=100%25&filter%5Bname%5D=c") == ["100%", "c"])
            #expect(try await read("text=%25zz") == ["%zz", nil])
            #expect(try await read("text=100%&filter[name]=%zz") == ["100%", "%zz"])

            let query = try await read("text=a%20b&filter[name]=x%20y")
            let encodedName = try await read("text=a&filter%5Bname%5D=x[y]")
            func names(_ path: String) async throws -> String {
                try await server.rawResponse(
                    "/showcase/parameters/names/\(path)?values=d&security=e",
                    headers: ["X-Event-Streams": "f", "Cookie": "cookies=g", "Authorization": "key"],
                )
            }
            #expect(try await names("a%20b%5Bc%5D").contains(#"data: ["a b[c]","d","e","f","g","key"]"#))
            let path = try await names("a%20b[c]")
            #if canImport(Darwin)
                #expect(query == nil)
                #expect(encodedName == nil)
                #expect(path.contains("Percent-encode every reserved character"))
            #else
                #expect(query == ["a b", "x y"])
                #expect(encodedName == ["a", "x[y]"])
                #expect(path.contains(#"data: ["a b[c]","d","e","f","g","key"]"#))
            #endif
        }
    }

    @Test func `parameters and parts may be named like the members of the generated controller`() async throws {
        try await withServer { server in
            let stream = try await server.response(
                .GET,
                "/showcase/parameters/names/service?values=a,b&security=security&request=request",
                headers: [
                    "X-Event-Streams": "eventStreams", "X-Client": "client", "Cookie": "cookies=cookies; headers=headers",
                    "Authorization": "key"
                ],
            )
            #expect(stream.body.contains(#"data: ["service","a","b","security","request","eventStreams","client","cookies","headers","key"]"#))

            let sections = ["service", "security", "eventStreams"].map { "--b\r\nContent-Disposition: form-data; name=\"\($0)\"\r\n\r\n\($0)\r\n" }
            let upload = try await server.response(
                .POST,
                "/showcase/parameters/names",
                headers: ["Content-Type": "multipart/form-data; boundary=b", "Authorization": "key"],
                body: sections.joined() + "--b--\r\n",
            )
            #expect(upload.body == #"["service","security","eventStreams"]"#)
        }
    }

    private func withServer(_ body: (TestServer) async throws -> Void) async throws {
        func register(on app: Application) throws {
            try ShowcaseParametersController(service: EchoingService(), security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
        }
        try await TestServer.run(register, body: body)
    }
}

/// A row of `samples/parameter-cases.json`, which the tests of every generated server read.
struct ParameterCase: Decodable, CustomTestStringConvertible {
    let name: String
    let target: String
    let headers: [[String]]?
    let status: Int
    let expected: [String: JSONValue]?

    var testDescription: String {
        name
    }

    var requestHeaders: HTTPHeaders {
        HTTPHeaders((headers ?? []).map { ($0[0], $0[1]) })
    }

    static func all() throws -> [Self] {
        let samples = (0 ..< 4).reduce(URL(fileURLWithPath: #filePath)) { url, _ in url.deletingLastPathComponent() }
        return try JSONDecoder().decode([Self].self, from: Data(contentsOf: samples.appendingPathComponent("parameter-cases.json")))
    }
}

enum JSONValue: Decodable, Equatable {
    case null
    case bool(Bool)
    case number(Decimal)
    case text(String)
    case list([JSONValue])

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode(Decimal.self) {
            self = .number(value)
        } else if let value = try? container.decode(String.self) {
            self = .text(value)
        } else {
            self = try .list(container.decode([JSONValue].self))
        }
    }
}

private struct EchoingService: ShowcaseParametersService {
    func echoDates(_: ShowcaseParametersEchoDatesOperationRequest) async throws -> GeneratedResponse<ShowcaseParametersDateEcho> {
        throw Abort(.notImplemented)
    }

    func echoTimes(_: ShowcaseParametersEchoTimesOperationRequest) async throws -> GeneratedResponse<ShowcaseParametersTimeEcho> {
        throw Abort(.notImplemented)
    }

    func echoNames(_ request: ShowcaseParametersEchoNamesOperationRequest) async throws -> GeneratedResponse<AsyncThrowingStream<ShowcaseParametersEchoNamesOperationEvent, any Error>> {
        let others = [request.security, request.request, request.eventStreams, request.client, request.cookies, request.headers, request.apiKey]
        let names = [request.service] + request.values + others.compactMap(\.self)
        return GeneratedResponse(value: AsyncThrowingStream { continuation in
            continuation.yield(.names(names))
            continuation.finish()
        })
    }

    func echoParts(_ request: ShowcaseParametersEchoPartsOperationRequest) async throws -> GeneratedResponse<[String]> {
        let parts = [request.body.service, request.body.security, request.body.eventStreams]
        return GeneratedResponse(value: parts.compactMap { $0.map { String(decoding: $0.data, as: UTF8.self) } })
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
