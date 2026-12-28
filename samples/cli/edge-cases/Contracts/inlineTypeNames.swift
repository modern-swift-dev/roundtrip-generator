import Foundation
import GeneratorModels

private let event = ApiTypeSchema.object("CalendarEvent") {
    ApiModelProperty.date("starts_at")
    ApiModelProperty.binary("attachment").optional
    ApiModelProperty(rawName: "day", propertyName: "day", dataType: .object("Date") { ApiModelProperty.int("weekday") })
    ApiModelProperty(rawName: "picture", propertyName: "picture", dataType: .object("Data") {
        ApiModelProperty.binary("bytes")
        ApiModelProperty(rawName: "source", propertyName: "source", dataType: .object("URL") { ApiModelProperty.url("address") })
    })
}

extension EdgeCase {
    /// Inline objects named like the types of the properties next to them, and like the generated types of an operation.
    static let inlineTypeNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Calendar") {
                ApiService(name: "Events", references: [event]) {
                    ApiOperation.get(name: "get", path: .relative("/event"), response: event.asRef)
                    ApiOperation.post(
                        name: "move",
                        path: .relative("/event/moves"),
                        request: .object("Task") { ApiModelProperty.date("until") },
                        response: .object("Response") { ApiModelProperty.date("moved_at") },
                        acceptableStatuses: [200],
                    )
                    ApiOperation.get(name: "watch", path: .relative("/event/changes"), events: .eventStream {
                        ApiStreamEvent("failed", .object("Error") { ApiModelProperty.string("message") })
                    })
                }
            }
        },
        // The generated TypeScript does not compile with models that hide built-in types yet.
        targets: .all(except: .typescript, .express),
    )
}
