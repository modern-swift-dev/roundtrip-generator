import Foundation
import GeneratorModels

private let item = ApiTypeSchema.object("Item") { ApiModelProperty.string("title") }

extension EdgeCase {
    /// A service without operations, whose generated files use almost nothing of what they could import.
    static let noOperations = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Shop") {
                ApiService(name: "Orders", references: [item]) {}
            }
        },
    )
}
