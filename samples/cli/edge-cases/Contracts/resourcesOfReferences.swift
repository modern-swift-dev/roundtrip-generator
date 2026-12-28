import Foundation
import GeneratorModels

private let project = ApiTypeSchema.object("Project") { ApiModelProperty.string("name") }
private let team = ApiTypeSchema.object("Team") {
    ApiModelProperty.string("name")
    ApiModelProperty.object("status", of: .stringEnum(typeName: "Status", values: [(name: "active", rawName: "active")]))
}

extension EdgeCase {
    /// REST resources over references to models that the package, the module or the resource registers.
    static let resourcesOfReferences = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused, references: [project]) {
            ApiRestResourceGroup(name: "Work", references: [team], resources: [
                ApiRestResource(dataType: project.asRef),
                ApiRestResource(dataType: team.asRef, identifier: .uuid(), metadataProperties: [.date("created_at", propertyName: "createdAt")]),
                {
                    let member = ApiTypeSchema.object("Member") { ApiModelProperty.string("name") }
                    return ApiRestResource(dataType: member.asRef, references: [member])
                }()
            ]).module()
        },
    )
}
