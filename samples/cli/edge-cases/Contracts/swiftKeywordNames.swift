import Foundation
import GeneratorModels

private let keywords = [
    "actor", "any", "as", "async", "await", "break", "case", "catch", "class", "continue", "default", "defer", "do", "else", "enum", "extension",
    "false", "for", "func", "guard", "if", "import", "in", "init", "internal", "is", "let", "nil", "operator", "optional", "private", "protocol",
    "public", "repeat", "return", "static", "struct", "super", "switch", "throw", "throws", "true", "try", "var", "where", "while"
]

private let object = ApiTypeSchema.object("Keywords") {
    for keyword in keywords {
        ApiModelProperty.string(keyword)
        ApiModelProperty.string("maybe_\(keyword)").optional
    }
}

private let envelope = ApiTypeSchema.dynamicObject(
    typeName: "Envelope",
    objectTypePropertyName: "kind",
    objectTypes: [(objectTypeName: "keywords", objectTypeRawName: "keywords", objectType: object.asRef)],
    extraProperties: keywords.map { .string($0) },
)

extension EdgeCase {
    /// Properties, extra properties, parameters, events and messages named like keywords of Swift.
    static let swiftKeywordNames = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Words") {
            ApiService(name: "Lists", references: [object, envelope]) {
                ApiOperation.post(
                    name: "send",
                    path: .relative("/keywords/{class}/{in}"),
                    parameters: [.path("class", .string()), .path("in", .int64())]
                        + keywords.filter { !["class", "in"].contains($0) }.map { .query($0, .string()) },
                    request: object.asRef,
                    response: envelope.asRef,
                    acceptableStatuses: [200],
                )
            }
        }
    })
}
