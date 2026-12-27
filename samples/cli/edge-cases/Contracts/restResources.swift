import Foundation
import GeneratorModels

private let status = ApiTypeSchema.stringEnum(typeName: "ProjectStatus", values: [
    (name: "active", rawName: "active"),
    (name: "onHold", rawName: "on-hold")
])
private let priority = ApiTypeSchema.intEnum(typeName: "ProjectPriority", values: [(name: "low", rawValue: 1), (name: "high", rawValue: 10)])
private let project = ApiTypeSchema.object("Project") {
    ApiModelProperty.string("name")
    ApiModelProperty.ref("status", of: status)
    ApiModelProperty.ref("priority", of: priority).optional
    ApiModelProperty.arrayOfRef("past_statuses", propertyName: "pastStatuses", of: status)
}

extension EdgeCase {
    /// REST resources whose model refers to string and integer enums, with every kind of identifier.
    static let restResources = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiRestResourceGroup(name: "Work", references: [status, priority], resources: [
                ApiRestResource(dataType: project, identifier: .uuid(), metadataProperties: [.date("created_at", propertyName: "createdAt")])
            ]).module()
            ApiRestResourceGroup(name: "Teams", resources: [
                ApiRestResource(
                    dataType: .object("Team") { ApiModelProperty.string("name") },
                    identifier: .int64(),
                    operationTypes: [.create, .retrieve, .list(pagination: .array)],
                    security: .secured,
                ),
                ApiRestResource(dataType: .object("Label") { ApiModelProperty.string("text") }, identifier: .string("key"), operationTypes: .readOnly)
            ]).module()
        },
        kotlinFeatures: [.koinModule, .mocks],
    )
}
