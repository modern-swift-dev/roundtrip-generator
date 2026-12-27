import Api
import Foundation
import Testing

/// Array, text and header parameters of the generated Swift client, as a generated Vapor server reads them.
@Suite(.timeLimit(.minutes(1))) struct ValueParameterTests {
    @Test func `an empty array arrives empty and a missing one missing`() async throws {
        try await withEchoServer { client in
            let api = ShowcaseParametersApi(client: client)
            let empty = try await api.echoValues(request: .init(
                pathNumbers: [1],
                count: 1,
                numbers: [],
                unsignedNumbers: [],
                texts: [],
                defaulted: [],
                headerNumbers: [],
                headerTexts: [],
                cookieNumbers: [],
            )).value
            #expect([empty.numbers, empty.headerNumbers, empty.cookieNumbers] == [[], [], []])
            #expect([empty.texts, empty.defaulted, empty.headerTexts] == [[], [], []])
            #expect(empty.unsignedNumbers == [])

            let missing = try await api.echoValues(request: .init(pathNumbers: [1], count: 1)).value
            #expect([missing.numbers, missing.headerNumbers, missing.cookieNumbers] == [nil, nil, nil])
            #expect([missing.texts, missing.defaulted, missing.headerTexts] == [nil, ["a", "b"], nil])
            #expect(missing.unsignedNumbers == nil)
        }
    }

    @Test func `values arrive unchanged`() async throws {
        try await withEchoServer { client in
            let echo = try await ShowcaseParametersApi(client: client).echoValues(request: .init(
                pathNumbers: [1, -2],
                count: 3,
                text: "a+b, c&d=%25é",
                filterName: "bob",
                texts: ["a b", "é"],
                headerText: "a, \"b\"",
                headerNumbers: [4, 5],
                headerTexts: ["c d", "e"],
                cookieNumbers: [6, 7],
            )).value

            #expect(echo.pathNumbers == [1, -2])
            #expect([echo.text, echo.filterName, echo.headerText] == ["a+b, c&d=%25é", "bob", "a, \"b\""])
            #expect([echo.texts, echo.headerTexts] == [["a b", "é"], ["c d", "e"]])
            #expect([echo.headerNumbers, echo.cookieNumbers] == [[4, 5], [6, 7]])
        }
    }

    @Test(arguments: ["é", "日本", "a\r\nX-Other: b", "\u{7F}"])
    func `a header value that is not printable ASCII is refused`(value: String) {
        let request = ShowcaseParametersApi.EchoValuesOperation.Request(pathNumbers: [1], count: 1, headerText: value)

        let error = #expect(throws: InvalidHeaderValueError.self) {
            try request.buildRequest(baseUrl: URL(string: "https://example.com"), encoder: JSONEncoder())
        }
        #expect(error?.name == "X-Text")
        #expect(error?.localizedDescription == "The value of the header X-Text is not printable ASCII.")
    }
}
