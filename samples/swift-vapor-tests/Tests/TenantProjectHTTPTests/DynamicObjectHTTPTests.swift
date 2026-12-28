import App
import Foundation
import Testing
import Vapor

/// A dynamic object whose type a newer client added keeps its JSON, and one that does not fit its type is a client error.
@Suite(.timeLimit(.minutes(1))) struct DynamicObjectHTTPTests {
    private static let id = "3f2a9c1e-5b7d-4e8f-a6c0-9d1b2e3f4a5b"
    private static let payload = #""payload":{"id":"\#(id)","subject":"s","body":"b","recipients":[]}"#

    @Test func `an unknown variant is echoed unchanged`() async throws {
        let json = #"{"CamelKey":"a","channel":"fax","payload":{"big":9007199254740993,"list":[null,true,1.5,-0.1,1e200],"snake_key":{}}}"#
        let (status, body) = try await post(json)

        #expect(status == .ok)
        let sent = try JSONDecoder().decode(GeneratedJSONValue.self, from: Data(json.utf8))
        let returned = try JSONDecoder().decode(GeneratedJSONValue.self, from: Data(body.utf8))
        #expect(returned == sent)
        #expect(body.contains(#""big":9007199254740993"#))
    }

    @Test func `a known variant is decoded`() async throws {
        let (status, body) = try await post(#"{"channel":"email","visibility":"public",\#(Self.payload)}"#)

        #expect(status == .ok)
        #expect(body.contains(#""channel":"email""#))
    }

    @Test func `a dynamic object can have one name for its data`() async throws {
        let json = #"{"extra":{"kind":"text","extra":{"text":"a"}},"same":{"kind":"text","data":{"text":"b"},"author":"c"}}"#
        func register(on app: Application) throws {
            try ShowcaseNotesController(service: EchoingNotesService(), security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
        }
        try await TestServer.run(register) { server in
            let response = try await server.response(.POST, "/showcase/notes", headers: ["Content-Type": "application/json"], body: json)
            #expect(response.status == .ok)
            let sent = try JSONDecoder().decode(GeneratedJSONValue.self, from: Data(json.utf8))
            let returned = try JSONDecoder().decode(GeneratedJSONValue.self, from: Data(response.body.utf8))
            #expect(returned == sent)
        }
    }

    @Test(arguments: [
        #"{"channel":"email","visibility":"public","payload":{"id":"x"}}"#,
        #"{"channel":"email","visibility":"public"}"#,
        #"{"channel":"email",\#(payload)}"#,
        #"{"channel":"email","visibility":5,\#(payload)}"#,
        #"{\#(payload)}"#,
        #"{"channel":5}"#,
        "[1]",
        "5",
        #""email""#,
        "null"
    ])
    func `a malformed variant is a client error`(json: String) async throws {
        #expect(try await post(json).status == .badRequest)
    }

    @Test(arguments: ["5", "true", "null", "{}", "[]"])
    func `only an unknown text is a garbage enum value`(json: String) throws {
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode([ShowcaseSampleVisibility].self, from: Data("[\(json)]".utf8))
        }
        #expect(try JSONDecoder().decode([ShowcaseSampleVisibility].self, from: Data(#"["future"]"#.utf8)) == [.garbage])
    }

    @Test func `garbage values are equal when their JSON is`() throws {
        func envelope(_ channel: String) throws -> ShowcaseNotificationEnvelope {
            try JSONDecoder().decode(ShowcaseNotificationEnvelope.self, from: Data(#"{"channel":"\#(channel)"}"#.utf8))
        }
        #expect(try envelope("fax") == envelope("fax"))
        #expect(try Set([envelope("fax"), envelope("fax"), envelope("pager")]).count == 2)
    }

    private func post(_ json: String) async throws -> (status: HTTPResponseStatus, body: String) {
        var answer: (status: HTTPResponseStatus, body: String)?
        func register(on app: Application) throws {
            try ShowcaseSampleModelsController(service: EchoingService(), security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
        }
        try await TestServer.run(register) { server in
            let headers: HTTPHeaders = ["Content-Type": "application/json", "Authorization": "sample"]
            answer = try await server.response(.POST, "/showcase/notifications", headers: headers, body: json)
        }
        return try #require(answer)
    }
}

/// Answers with the notification it received.
private struct EchoingService: ShowcaseSampleModelsService {
    func getMatrix(_: ShowcaseSampleModelsGetMatrixOperationRequest) async throws -> GeneratedResponse<ShowcaseSampleModelsPrimitiveMatrix> {
        throw Abort(.notImplemented)
    }

    func createNotification(_ request: ShowcaseSampleModelsCreateNotificationOperationRequest) async throws -> GeneratedResponse<ShowcaseNotificationEnvelope> {
        GeneratedResponse(value: request.body)
    }
}

private struct EchoingNotesService: ShowcaseNotesService {
    func echoNotes(_ request: ShowcaseNotesEchoNotesOperationRequest) async throws -> GeneratedResponse<ShowcaseNotesNotePair> {
        GeneratedResponse(value: request.body)
    }
}
