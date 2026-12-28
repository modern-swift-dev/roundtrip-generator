import Foundation
import GeneratorModels

private let project = ApiTypeSchema.object("Project") {
    ApiModelProperty.object("status", of: .stringEnum(typeName: "Status", values: [(name: "open", rawName: "open")]))
}

extension EdgeCase {
    /// A REST resource with an inline enum and no PATCH operation, so without a patch model.
    static let restInlineTypesWithoutPatch = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiRestResourceGroup(name: "Admin", resources: [ApiRestResource(dataType: project, operationTypes: [.create, .list(pagination: .array)])]).module()
    })
}
