import Foundation
import GeneratorModels

private let moduleStatus = ApiTypeSchema.stringEnum(typeName: "Status", values: [(name: "open", rawName: "open"), (name: "closed", rawName: "closed")])
private let moduleItem = ApiTypeSchema.object("Item") {
    ApiModelProperty.string("name")
    ApiModelProperty.ref("status", of: moduleStatus)
}

private let serviceStatus = ApiTypeSchema.object("Status") {
    ApiModelProperty.ref("value", of: moduleStatus)
    ApiModelProperty.string("reason").optional
}

private let serviceItem = ApiTypeSchema.object("Item") {
    ApiModelProperty.ref("parent", of: moduleItem)
    ApiModelProperty.arrayOfRef("history", of: serviceStatus)
}

extension EdgeCase {
    /// Models of a service named like models of its module that they use.
    static let repeatedTypeNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Orders", references: [moduleStatus, moduleItem]) {
                ApiService(name: "Lines", references: [serviceStatus, serviceItem]) {
                    ApiOperation.get(
                        name: "find",
                        path: .relative("/lines"),
                        parameters: [.query("status", .stringEnumValue(type: moduleStatus.asRef))],
                        response: .array(serviceItem.asRef),
                    )
                    ApiOperation.put(
                        name: "replace", path: .relative("/lines/first"), request: moduleItem.asRef, response: serviceStatus.asRef, acceptableStatuses: [200],
                    )
                }
            }
        },
        refusals: [.typescript: "has duplicate generated type names", .express: "type name collision", .openapi: "duplicateSchemaName"],
        kotlinFeatures: [.mocks],
    )
}
