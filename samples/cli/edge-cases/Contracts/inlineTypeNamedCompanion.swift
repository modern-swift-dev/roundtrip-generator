import Foundation
import GeneratorModels

private let traveler = ApiTypeSchema.object("Traveler") {
    ApiModelProperty(rawName: "companion", propertyName: "companion", dataType: .object(typeName: "Companion", properties: [.string("name")]))
}

extension EdgeCase {
    /// An inline object named like the companion object of the Kotlin class around it.
    static let inlineTypeNamedCompanion = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Trips") {
            ApiService(name: "Travelers", references: [traveler]) {
                ApiOperation.get(name: "get", path: .relative("/traveler"), response: traveler.asRef)
            }
        }
    }, refusals: [
        .kotlin: "has a model named Companion",
        .android: "has a model named Companion",
        .spring: "has a model named Companion"
    ])
}
