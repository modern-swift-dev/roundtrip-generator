import Foundation
import GeneratorModels
import Testing

struct ApiDynamicObjectGarbageTests {
    @Test func `dynamic objects tolerate unknown variants unless they opt out`() {
        #expect(envelope().supportsGarbage)
        #expect(!envelope(supportGarbage: false).supportsGarbage)
    }

    @Test(arguments: ["garbage", "Garbage"])
    func `a dynamic object that tolerates unknown variants cannot declare the garbage variant`(name: String) throws {
        func package(supportGarbage: Bool) -> ApiPackage {
            let bin = ApiTypeSchema.dynamicObject(typeName: "Bin", objectTypes: [(name, "waste", .string())], supportGarbage: supportGarbage)
            return ApiPackage(name: "Test", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [], references: [bin])
        }
        #expect(throws: ApiValidationError.failed("Dynamic object Bin declares the reserved garbage variant; pass supportGarbage: false to declare it")) {
            try package(supportGarbage: true).validateContract()
        }
        try package(supportGarbage: false).validateContract()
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
