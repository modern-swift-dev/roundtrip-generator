import App
import Foundation
import Testing
import Vapor

/// A property with a fixed boolean value takes only that value, wherever its model is in the body.
@Suite(.timeLimit(.minutes(1))) struct FixedBooleanHTTPTests {
    @Test func `every server accepts the same fixed values`() async throws {
        func register(on app: Application) throws {
            try ShowcaseAgreementsController(service: EchoingService(), security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
        }
        let cases = try AgreementCase.all()
        #expect(!cases.isEmpty)
        try await TestServer.run(register) { server in
            for agreementCase in cases {
                let body = try #require(String(bytes: JSONEncoder().encode(agreementCase.body), encoding: .utf8))
                for (method, json) in [(HTTPMethod.POST, body), (.PUT, "[\(body)]")] {
                    let status = try await server.status(method, "/showcase/agreements", headers: ["Content-Type": "application/json"], body: json)
                    #expect(status.code == agreementCase.status, "\(method) \(json)")
                }
            }
        }
    }
}

/// A row of `samples/agreement-cases.json`, which the tests of every generated server read.
private struct AgreementCase: Decodable {
    let body: GeneratedJSONValue
    let status: UInt

    static func all() throws -> [Self] {
        let samples = (0 ..< 4).reduce(URL(fileURLWithPath: #filePath)) { url, _ in url.deletingLastPathComponent() }
        return try JSONDecoder().decode([Self].self, from: Data(contentsOf: samples.appendingPathComponent("agreement-cases.json")))
    }
}

private struct EchoingService: ShowcaseAgreementsService {
    func createAgreement(
        _ request: ShowcaseAgreementsCreateAgreementOperationRequest,
    ) async throws -> GeneratedResponse<ShowcaseAgreementsAgreement> {
        GeneratedResponse(value: request.body)
    }

    func replaceAgreements(
        _ request: ShowcaseAgreementsReplaceAgreementsOperationRequest,
    ) async throws -> GeneratedResponse<[ShowcaseAgreementsAgreement]> {
        GeneratedResponse(value: request.body)
    }
}
