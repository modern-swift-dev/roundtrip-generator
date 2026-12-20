import Foundation
import GeneratorModels
import Testing

struct ApiDynamicObjectGarbageTests {
    @Test func `dynamic objects tolerate unknown variants unless they opt out`() {
        #expect(envelope().supportsGarbage)
        #expect(!envelope(supportGarbage: false).supportsGarbage)
    }

    private func envelope(supportGarbage: Bool? = nil) -> ApiTypeSchema {
        let payload = ApiTypeSchema.object(typeName: "Payload", properties: [.string("value")])
        let objectTypes = [(objectTypeName: "Message", objectTypeRawName: "message", objectType: payload.asRef)]
        guard let supportGarbage else {
            return .dynamicObject(typeName: "Envelope", objectTypes: objectTypes)
        }
        return .dynamicObject(typeName: "Envelope", objectTypes: objectTypes, supportGarbage: supportGarbage)
    }
}

private extension ApiTypeSchema {
    var supportsGarbage: Bool {
        if case let .dynamicObject(_, _, _, _, _, supportGarbage, _, _, _) = self {
            return supportGarbage
        }
        return false
    }
}
