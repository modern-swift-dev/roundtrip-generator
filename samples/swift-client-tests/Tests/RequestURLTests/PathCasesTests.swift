import Api
import Foundation
import RoundTrip
import RoundTripREST
import Testing
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

/// The client sends the text of a path by the rule every generated client follows.
struct PathCasesTests {
    @Test(arguments: try PathCase.all())
    private func `every client sends the same path`(pathCase: PathCase) throws {
        let makeRequest = try #require(Self.requests[pathCase.operation])

        let url = try makeRequest(pathCase.values).buildRequest(baseUrl: URL(string: "https://example.com/base"), encoder: JSONEncoder()).url

        #expect(url?.absoluteString == "https://example.com/base\(pathCase.target)")
    }

    private static let requests: [String: @Sendable ([String]) -> any URLRequestConvertible] = [
        "plain": { _ in ShowcasePathsApi.PlainOperation.Request() },
        "encoded": { _ in ShowcasePathsApi.EncodedOperation.Request() },
        "punctuation": { _ in ShowcasePathsApi.PunctuationOperation.Request() },
        "punctuationEncoded": { _ in ShowcasePathsApi.PunctuationEncodedOperation.Request() },
        "reserved": { _ in ShowcasePathsApi.ReservedOperation.Request() },
        "quoted": { _ in ShowcasePathsApi.QuotedOperation.Request() },
        "percent": { _ in ShowcasePathsApi.PercentOperation.Request() },
        "wildcards": { _ in ShowcasePathsApi.WildcardsOperation.Request() },
        "batch": { _ in ShowcasePathsApi.BatchOperation.Request() },
        "upper": { _ in ShowcasePathsApi.UpperOperation.Request() },
        "lower": { _ in ShowcasePathsApi.LowerOperation.Request() },
        "hyphen": { ShowcasePathsApi.HyphenOperation.Request(userId: $0[0]) },
        "symbols": { ShowcasePathsApi.SymbolsOperation.Request(groupId: $0[0]) },
        "item": { ShowcasePartialPathsApi.ItemOperation.Request(id: $0[0]) },
        "itemCancel": { ShowcasePartialPathsApi.ItemCancelOperation.Request(id: $0[0]) },
        "file": { ShowcasePartialPathsApi.FileOperation.Request(name: $0[0]) },
        "price": { ShowcasePartialPathsApi.PriceOperation.Request(amount: $0[0]) },
        "range": { ShowcasePartialPathsApi.RangeOperation.Request(low: $0[0], high: $0[1]) }
    ]
}

/// A row of `samples/path-cases.json`, which the tests of every generated server and client read.
private struct PathCase: Decodable {
    let operation: String
    let target: String
    let values: [String]

    static func all() throws -> [Self] {
        let samples = (0 ..< 4).reduce(URL(fileURLWithPath: #filePath)) { url, _ in url.deletingLastPathComponent() }
        return try JSONDecoder().decode([Self].self, from: Data(contentsOf: samples.appendingPathComponent("path-cases.json")))
    }
}
