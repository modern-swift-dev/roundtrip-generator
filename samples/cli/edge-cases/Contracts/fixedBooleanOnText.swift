import Foundation
import GeneratorModels

private let terms = ApiTypeSchema.object("Terms") {
    ApiModelProperty(rawName: "accepted", propertyName: "accepted", dataType: .string(), constraint: .booleanLiteral(true))
}

extension EdgeCase {
    /// A fixed boolean value on a property that is a text.
    static let fixedBooleanOnText = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items", references: [terms]) {
                ApiOperation.get(name: "terms", path: .relative("/terms"), response: terms.asRef)
            }
        }
    }, refusals: .everyTarget("Model Terms fixes property accepted to a boolean, but it is not one"))
}
