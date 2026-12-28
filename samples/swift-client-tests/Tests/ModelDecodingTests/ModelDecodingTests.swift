import Api
import Foundation
import Testing

/// A newer server may send enum values and object fields this client does not know yet.
struct ModelDecodingTests {
    @Test func `unknown enum value decodes to garbage`() throws {
        let status = try JSONDecoder().decode(TenantApi.TenantStatus.self, from: Data(#""archived""#.utf8))

        #expect(status == .garbage)
    }

    @Test func `object with an unknown field and an unknown enum value decodes`() throws {
        let json = #"{"name":"Plant 1","status":"archived","owners":[],"labels":{},"archived_by":"someone"}"#

        let project = try JSONDecoder().decode(TenantProjectApi.Project.self, from: Data(json.utf8))

        #expect(project.name == "Plant 1")
        #expect(project.status == .garbage)
    }

    @Test func `known enum value still decodes`() throws {
        let status = try JSONDecoder().decode(TenantApi.TenantStatus.self, from: Data(#""active""#.utf8))

        #expect(status == .active)
    }

    @Test func `an unknown variant keeps its full JSON and encodes back unchanged`() throws {
        let json = #"{"CamelKey":"a","channel":"fax","payload":{"big":9007199254740993,"list":[null,true,1.5,-0.1,1e+200],"snake_key":{}}}"#

        let envelope = try JSONDecoder().decode(ShowcaseApi.NotificationEnvelope.self, from: Data(json.utf8))

        #expect(envelope.objectType == .garbage)
        guard case let .garbage(.object(object)) = envelope else {
            Issue.record("not garbage: \(envelope)")
            return
        }
        #expect(object["channel"] == .string("fax"))
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        #expect(try String(bytes: encoder.encode(envelope), encoding: .utf8) == json)
    }

    @Test func `a dynamic object can have one name for its data`() throws {
        let json = #"{"extra":{"extra":{"text":"a"},"kind":"text"},"same":{"author":"c","data":{"text":"b"},"kind":"text"}}"#

        let notes = try JSONDecoder().decode(ShowcaseNotesApi.NotePair.self, from: Data(json.utf8))

        guard case let .text(extra) = notes.extra, case let .text(author, same) = notes.same else {
            Issue.record("not texts: \(notes)")
            return
        }
        #expect([extra.text, author, same.text] == ["a", "c", "b"])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        #expect(try String(bytes: encoder.encode(notes), encoding: .utf8) == json)
    }

    @Test(arguments: [
        #"{"channel":"email","visibility":"public","payload":{"id":"x"}}"#,
        #"{"channel":"email","visibility":"public"}"#,
        #"{"channel":"email","payload":{"id":"3f2a9c1e-5b7d-4e8f-a6c0-9d1b2e3f4a5b","subject":"s","body":"b","recipients":[]}}"#,
        #"{"payload":{}}"#,
        #"{"channel":5}"#,
        "[1]",
        "5",
        #""email""#,
        "null"
    ])
    func `a malformed variant is a decoding error`(json: String) {
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(ShowcaseApi.NotificationEnvelope.self, from: Data(json.utf8))
        }
    }
}
