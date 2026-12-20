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
}

private extension ApiTypeSchema {
    var supportsGarbage: Bool {
        if case let .stringEnum(_, _, _, _, supportGarbage) = self {
            return supportGarbage
        }
        return false
    }
}
