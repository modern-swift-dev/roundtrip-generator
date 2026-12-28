import Foundation
import GeneratorModels

private let item = ApiTypeSchema.object("Item", protocols: ["Equatable"]) {
    ApiModelProperty.string("zip_code")
    ApiModelProperty.date("made_at")
}

private func generic(_ typeName: String, of type: ApiTypeSchema) -> ApiTypeSchema {
    .genericReference(typeName: typeName, genericTypes: [type])
}

private let shapes = [("item", item.asRef), ("items", .array(item.asRef)), ("date", .date())].flatMap { name, type in
    [
        (name: "\(name)Pages", type: generic("PagedResults", of: type)),
        (name: "\(name)Texts", type: generic("LocalizedData", of: type)),
        (name: "\(name)PagedTexts", type: generic("PagedResults", of: generic("LocalizedData", of: type)))
    ]
}

private let holder = ApiTypeSchema.object(
    typeName: "Holder",
    properties: shapes.map { ApiModelProperty(rawName: $0.name, propertyName: $0.name, dataType: $0.type) }
        + shapes.map { ApiModelProperty(rawName: "maybe_\($0.name)", propertyName: "maybe\($0.name)", dataType: $0.type).optional },
)

extension EdgeCase {
    /// Pages and localized values of models, lists and dates, as bodies, properties and events.
    static let genericBodies = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Values") {
                ApiService(name: "Generics", references: [item, holder]) {
                    for (name, type) in shapes + [("holder", holder.asRef)] {
                        ApiOperation.post(name: "echo_\(name)", path: .relative("/\(name)"), request: type, response: type, acceptableStatuses: [200])
                    }
                    ApiOperation.get(name: "watch", path: .relative("/events"), events: .eventStream {
                        for (name, type) in shapes {
                            ApiStreamEvent(name, type)
                        }
                    })
                }
            }
        },
    )
}
