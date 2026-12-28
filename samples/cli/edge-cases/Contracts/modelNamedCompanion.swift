import Foundation
import GeneratorModels

private let companion = ApiTypeSchema.object("Companion") {
    ApiModelProperty.string("name")
    ApiModelProperty.binary("photo").optional
}

private let traveler = ApiTypeSchema.object("Traveler") { ApiModelProperty.ref("companion", of: companion) }

extension EdgeCase {
    /// A model named like the companion object that every generated Kotlin class can have.
    static let modelNamedCompanion = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Trips") {
            ApiService(name: "Travelers", references: [companion, traveler]) {
                ApiOperation.get(name: "get", path: .relative("/traveler"), response: traveler.asRef)
            }
        }
    }, refusals: [
        .kotlin: "has a model named Companion",
        .android: "has a model named Companion",
        .spring: "has a model named Companion"
    ])
}
