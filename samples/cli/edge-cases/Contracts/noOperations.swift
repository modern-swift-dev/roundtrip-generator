import Foundation
import GeneratorModels

private let item = ApiTypeSchema.object("Item") { ApiModelProperty.string("title") }

extension EdgeCase {
    /// A service without operations and a module without services, whose generated files use almost nothing of what they could import.
    static let noOperations = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Shop") {
                ApiService(name: "Orders", references: [item]) {}
            }
            ApiModule(name: "Empty") {}
        },
    )
}
