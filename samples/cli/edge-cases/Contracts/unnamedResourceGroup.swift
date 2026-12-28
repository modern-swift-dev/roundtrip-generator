import Foundation
import GeneratorModels

private let color = ApiTypeSchema.stringEnum(typeName: "Color", values: [(name: "red", rawName: "red"), (name: "blue", rawName: "blue")])
private let label = ApiTypeSchema.object("Label") {
    ApiModelProperty.string("text")
    ApiModelProperty.ref("color", of: color).optional
}

extension EdgeCase {
    /// A resource group without a name, which is the default.
    static let unnamedResourceGroup = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiRestResourceGroup(references: [color], resources: [ApiRestResource(dataType: label)]).module()
        },
        kotlinFeatures: [.koinModule, .mocks],
    )
}
