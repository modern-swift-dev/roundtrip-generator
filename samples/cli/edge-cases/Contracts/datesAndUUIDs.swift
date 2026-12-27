import Foundation
import GeneratorModels

private let identity = ApiTypeSchema.object("Identity") {
    ApiModelProperty.uuid("id")
    ApiModelProperty.date("created_at", propertyName: "createdAt")
}

private let values: [(name: String, type: ApiTypeSchema)] = [
    ("uuid", .uuid),
    ("date", .date()),
    ("uuids", .array(.uuid)),
    ("uuids_by_name", .keyedByString(.uuid)),
    ("identities", .array(identity.asRef))
]

extension EdgeCase {
    /// Dates and UUIDs as whole bodies, event data and channel messages, alone and nested.
    static let datesAndUUIDs = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Values") {
                ApiService(name: "Identities", references: [identity]) {
                    for (name, type) in values {
                        ApiOperation.post(name: "echo_\(name)", path: .relative("/\(name)"), request: type, response: type, acceptableStatuses: [200])
                    }
                    ApiOperation.get(name: "watch", path: .relative("/events"), events: .eventStream {
                        ApiStreamEvent("created", .uuid)
                        ApiStreamEvent("expired", .array(.date()))
                    })
                    ApiOperation.webSocket(
                        name: "sync",
                        path: .relative("/sync"),
                        clientMessages: [ApiChannelMessage("seen_at", .date(), propertyName: "seenAt")],
                        serverMessages: [ApiChannelMessage("ids", .array(.uuid))],
                    )
                }
            }
        },
        // The TypeScript client does not compile whole bodies of dates, or of maps of plain values, yet.
        targets: [.swift, .vapor, .express, .openapi],
    )
}
