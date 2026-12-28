import Foundation
import GeneratorModels

/// Text that string literals must escape: controls before digits, quotes, line separators and other characters.
private let text = "\u{0}1\u{1}2\u{7F}3\"'`\\${x}\u{2028}\u{2029}\r\n\té😀"
private let object = ApiTypeSchema.object("Escaped") {
    ApiModelProperty(rawName: text, propertyName: "text", dataType: .string(text))
    ApiModelProperty(rawName: "maybe\(text)", propertyName: "maybeText", dataType: .string()).optional
    ApiModelProperty(rawName: "kind", propertyName: "kind", dataType: .stringEnum(typeName: "Kind", values: [(name: "odd", rawName: text)]))
}

extension EdgeCase {
    /// Wire names and values with characters that string literals must escape.
    static let escapedNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Texts") {
                ApiService(name: "Items", references: [object]) {
                    ApiOperation.post(name: "send", path: .relative("/texts"), request: object.asRef, response: object.asRef, acceptableStatuses: [200])
                }
            }
        },
        // The Kotlin generators do not escape a carriage return.
        targets: .all(except: .kotlin, .android, .spring),
    )
}
