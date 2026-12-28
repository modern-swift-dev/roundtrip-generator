import Foundation
import GeneratorModels

private let circle = ApiTypeSchema.object("Circle") { ApiModelProperty.double("radius") }
private let square = ApiTypeSchema.object("Square") { ApiModelProperty.double("side") }
private let list = ApiTypeSchema.object("List") { ApiModelProperty.arrayOfString("titles") }

private func variants(_ typeName: String, payload: String = "payload", supportGarbage: Bool, _ types: [(name: String, type: ApiTypeSchema)]) -> ApiTypeSchema {
    .dynamicObject(
        typeName: typeName,
        objectTypePropertyName: "kind",
        objectDataPropertyName: payload,
        objectTypes: types.map { ($0.name, $0.name, $0.type) },
        supportGarbage: supportGarbage,
        extraProperties: [.string("note").optional],
    )
}

private let shapes = [true, false].flatMap { supportGarbage in
    let prefix = supportGarbage ? "Open" : "Closed"
    return [
        // Named like their own payload, or like that of each other.
        variants("\(prefix)Shape", supportGarbage: supportGarbage, [("Circle", circle.asRef), ("Square", square.asRef)]),
        variants("\(prefix)Swapped", supportGarbage: supportGarbage, [("Circle", square.asRef), ("Square", circle.asRef)]),
        variants("\(prefix)Embedded", payload: "__self__", supportGarbage: supportGarbage, [("Circle", circle.asRef), ("Square", square.asRef)]),
        // Named like types the generated code uses.
        variants("\(prefix)Value", supportGarbage: supportGarbage, [
            ("string", .string()), ("list", .array(list.asRef)), ("map", .keyedByString(.string())), ("int", .int()), ("jsonObject", list.asRef),
            ("jsonElement", circle.asRef), ("serialName", circle.asRef), ("decoder", circle.asRef), ("kSerializer", circle.asRef)
        ])
    ]
}

extension EdgeCase {
    /// Dynamic objects with variants named like their payload, like that of another variant, and like built-in types.
    static let variantNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Drawing") {
                ApiService(name: "Shapes", references: [circle, square, list] + shapes) {
                    for shape in shapes {
                        ApiOperation.post(
                            name: "echo\(shape.typeName ?? "")",
                            path: .relative("/shapes/\(shape.typeName ?? "")"),
                            request: shape.asRef,
                            response: shape.asRef,
                        )
                    }
                }
            }
        },
        // The TypeScript client does not compile dynamic objects without a garbage value yet.
        targets: .all(except: .typescript),
    )
}
