import Foundation
import GeneratorModels

private func status(_ name: String) -> ApiTypeSchema {
    .stringEnum(typeName: "Status", values: [(name: name, rawName: name)])
}

private let project = ApiTypeSchema.object("Project") {
    ApiModelProperty.object("status", of: status("open"))
}

private let board = ApiTypeSchema.object("Board") { ApiModelProperty.object("status", of: status("wide")) }

extension EdgeCase {
    /// REST resources whose models each declare a different inline enum with the same name. Targets that generate inline
    /// types at the top level refuse the clash.
    static let restInlineNamesakes = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiRestResourceGroup(name: "Admin", resources: [ApiRestResource(dataType: project), ApiRestResource(dataType: board)]).module()
    }, refusals: [
        .typescript: "has duplicate generated type names",
        .express: "type name collision for Status",
        .openapi: "duplicateSchemaName(\"Status\")"
    ])
}
