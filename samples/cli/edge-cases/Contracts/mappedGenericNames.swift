import Foundation
import GeneratorModels

private let names = ["DateInterval", "LocalizedData", "PagedResults", "PatchableValue"]
private let models = names.map { name in
    let id = UUID()
    return ApiTypeSchema.object(typeName: name, properties: [
        .string("zip_code"),
        .date("made_at"),
        .array("children", of: .reference(typeName: name, uuid: id))
    ], uuid: id)
}

extension EdgeCase {
    /// Models named like the generic types that every runtime has. They lead back to themselves.
    static let mappedGenericNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Shop") {
                ApiService(name: "Orders", references: models) {
                    for (name, model) in zip(names, models) {
                        ApiOperation.post(name: "echo\(name)", path: .relative("/\(name)"), request: model.asRef, response: .array(model.asRef), acceptableStatuses: [200])
                    }
                    ApiOperation.get(name: "watch", path: .relative("/events"), events: .eventStream {
                        for (name, model) in zip(names, models) {
                            ApiStreamEvent("\(name)_changed", model.asRef, propertyName: "changed\(name)")
                        }
                    })
                }
            }
        },
        kotlinFeatures: [.koinModule, .mocks],
    )
}
