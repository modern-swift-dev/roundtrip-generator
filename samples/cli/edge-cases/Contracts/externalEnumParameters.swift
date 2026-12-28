import Foundation
import GeneratorModels

private let status = ApiTypeSchema.reference(typeName: "ExternalStatus", strict: false)
private let level = ApiTypeSchema.reference(typeName: "ExternalLevel", strict: false)

extension EdgeCase {
    /// Enum parameters whose types the application has.
    static let externalEnumParameters = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Shop") {
                ApiService(name: "Orders") {
                    ApiOperation.get(name: "list", path: .relative("/orders/{status}/{level}"), parameters: [
                        .path("status", .stringEnumValue(type: status)),
                        .path("level", .intEnumValue(type: level)),
                        .query("other_status", .stringEnumValue(type: status)).optional,
                        .query("other_level", .intEnumValue(type: level)).optional,
                        .query("statuses", .stringEnumArray(type: status)),
                        .query("levels", .intEnumArray(type: level)).optional
                    ])
                }
            }
        },
        // The other targets need the types, or a mapping to them.
        targets: [.express],
    )
}
