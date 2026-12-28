import Foundation
import GeneratorModels

private let color = ApiTypeSchema.stringEnum(typeName: "Color", values: [(name: "red", rawName: "red"), (name: "blue", rawName: "blue")])
private let note = ApiTypeSchema.object("Note") { ApiModelProperty.string("text") }

extension EdgeCase {
    /// A module without a name that declares a service, a shared model and a model of its service, next to a named one.
    static let unnamedModules = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "", references: [color]) {
                ApiService(name: "Notes", references: [note]) {
                    ApiOperation.get(name: "get", path: .relative("/notes"), response: note.asRef)
                    ApiOperation.get(name: "color", path: .relative("/color"), response: color.asRef)
                }
            }
            ApiModule(name: "Named") {
                ApiService(name: "Memos", references: [note]) {
                    ApiOperation.get(name: "get", path: .relative("/memos"), response: .array(note.asRef))
                }
            }
        },
        kotlinFeatures: [.koinModule, .mocks],
    )
}
