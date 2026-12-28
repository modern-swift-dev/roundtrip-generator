import Foundation
import GeneratorModels
import Testing

struct ApiStringEnumGarbageTests {
    @Test func `string enums tolerate unknown values unless they opt out`() {
        #expect(ApiTypeSchema.stringEnum(typeName: "State", values: [(name: "open", rawName: "open")]).supportsGarbage)
        #expect(ApiModelProperty.stringEnum("state", values: ["open"]).dataType.supportsGarbage)
        #expect(ApiModelProperty.stringEnum("state", values: [(name: "open", rawName: "open")]).dataType.supportsGarbage)

        #expect(!ApiTypeSchema.stringEnum(typeName: "State", values: [(name: "open", rawName: "open")], supportGarbage: false).supportsGarbage)
        #expect(!ApiModelProperty.stringEnum("state", values: ["open"], supportGarbage: false).dataType.supportsGarbage)
        #expect(!ApiModelProperty.stringEnum("state", values: [(name: "open", rawName: "open")], supportGarbage: false).dataType.supportsGarbage)
    }

    @Test(arguments: ["garbage", "Garbage", "_garbage", "`garbage`"])
    func `an enum that tolerates unknown values cannot declare the garbage case`(name: String) throws {
        func package(supportGarbage: Bool) -> ApiPackage {
            let state = ApiTypeSchema.stringEnum(typeName: "State", values: [(name: name, rawName: "waste")], supportGarbage: supportGarbage)
            return ApiPackage(name: "Test", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [], references: [state])
        }
        #expect(throws: ApiValidationError.failed("Enum State declares the reserved garbage case; pass supportGarbage: false to declare it")) {
            try package(supportGarbage: true).validateContract()
        }
        try package(supportGarbage: false).validateContract()
    }
}

private extension ApiTypeSchema {
    var supportsGarbage: Bool {
        if case let .stringEnum(_, _, _, _, supportGarbage) = self {
            return supportGarbage
        }
        return false
    }
}
