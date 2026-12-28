import Foundation
import GeneratorModels

private let conditionID = UUID()
private let negation = ApiTypeSchema.object("Negation") {
    ApiModelProperty.object("operand", of: .reference(typeName: "Condition", uuid: conditionID))
}

private let comparison = ApiTypeSchema.object("Comparison") {
    ApiModelProperty.string("field")
    ApiModelProperty.string("value")
}

private let condition = ApiTypeSchema.dynamicObject(
    typeName: "Condition",
    objectTypePropertyName: "type",
    objectDataPropertyName: "data",
    objectTypes: [
        (objectTypeName: "comparison", objectTypeRawName: "comparison", objectType: comparison.asRef),
        (objectTypeName: "negation", objectTypeRawName: "negation", objectType: negation.asRef)
    ],
    uuid: conditionID,
)

extension EdgeCase {
    /// Two models that hold a value of each other, which Swift value types cannot do.
    static let indirectRecursion = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Search") {
            ApiService(name: "Filters", references: [comparison, negation, condition]) {
                ApiOperation.post(name: "run", path: .relative("/search"), request: condition.asRef, response: negation.asRef)
            }
        }
    }, refusals: [
        .swift: "Negation contains itself (Negation.operand is a Condition, Condition.negation is a Negation)",
        .vapor: "Negation contains itself (Negation.operand is a Condition, Condition.negation is a Negation)"
    ])
}
