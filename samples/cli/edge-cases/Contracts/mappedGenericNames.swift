import Foundation
import GeneratorModels

private let names = ["DateInterval", "LocalizedData", "PagedResults", "PatchableValue"]
private let models = names.map { name in
    ApiTypeSchema.object(name) {
        ApiModelProperty.string("zip_code")
        ApiModelProperty.date("made_at")
    }
}

extension EdgeCase {
    /// Models named like the generic types that every runtime has.
    ///
    /// Not for the Kotlin targets: their services use the runtime's type instead of the model.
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
        targets: .all(except: .kotlin, .android, .spring),
    )
}
