import Foundation
import GeneratorModels

private let ticketStatus = ApiTypeSchema.stringEnum(typeName: "Status", values: [(name: "open", rawName: "open")])
private let userStatusID = UUID()
private let userStatus = ApiTypeSchema.stringEnum(typeName: "Status", values: [(name: "active", rawName: "active")], uuid: userStatusID)

extension EdgeCase {
    /// A default for an enum of one module, while another module has an enum with the same name. The targets that generate
    /// every model in one place refuse the clash.
    static let enumsWithOneName = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Tickets", references: [ticketStatus]) {
            ApiService(name: "All") {
                ApiOperation.get(name: "list", path: .relative("/tickets"), parameters: [.query("status", .stringEnumValue(type: ticketStatus.asRef, defaultValue: "open"))])
            }
        }
        ApiModule(name: "Users", references: [userStatus]) {
            ApiService(name: "All") {
                ApiOperation.get(
                    name: "list",
                    path: .relative("/users"),
                    parameters: [.query("status", .stringEnumValue(type: .reference(typeName: "Status", uuid: userStatusID), defaultValue: "active"))],
                )
            }
        }
    }, refusals: [
        .typescript: "has duplicate generated type names",
        .express: "type name collision for Status",
        .openapi: "duplicateSchemaName(\"Status\")"
    ])
}
