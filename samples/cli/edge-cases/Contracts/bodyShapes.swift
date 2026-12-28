import Foundation
import GeneratorModels

private let status = ApiTypeSchema.stringEnum(typeName: "Status", values: [(name: "open", rawName: "open"), (name: "closed", rawName: "closed")])
private let level = ApiTypeSchema.intEnum(typeName: "Level", values: [(name: "low", rawValue: 1), (name: "high", rawValue: 2)])
private let item = ApiTypeSchema.object("Item") {
    ApiModelProperty.string("zip_code")
    ApiModelProperty.date("made_at")
}

private let single: [(name: String, type: ApiTypeSchema)] = [
    ("string", .string()), ("uuid", .uuid), ("bool", .bool()), ("double", .double()),
    ("int", .int()), ("int8", .int8()), ("int16", .int16()), ("int32", .int32()), ("int64", .int64()),
    ("uint", .uint()), ("uint8", .uint8()), ("uint16", .uint16()), ("uint32", .uint32()), ("uint64", .uint64()),
    ("date", .date()), ("day", .timelessDate), ("time", .time), ("url", .url()), ("binary", .binary),
    ("status", status.asRef), ("level", level.asRef), ("item", item.asRef)
]

private let shapes = single.flatMap { name, type in
    [
        (name: name, type: type),
        (name: "\(name)List", type: .array(type)),
        (name: "\(name)Lists", type: .array(.array(type))),
        (name: "\(name)Map", type: .keyedByString(type)),
        (name: "\(name)OptionalMap", type: .keyedByString(type, isOptional: true)),
        (name: "\(name)ListMap", type: .keyedByString(.array(type))),
        (name: "\(name)Maps", type: .keyedByString(.keyedByString(type))),
        (name: "\(name)MapList", type: .array(.keyedByString(type)))
    ]
}

extension EdgeCase {
    /// Every scalar type, enum and model, and lists and maps of them, as request, response, event and channel message.
    static let bodyShapes = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Values") {
            ApiService(name: "Shapes", references: [status, level, item]) {
                for (name, type) in shapes {
                    ApiOperation.post(name: "echo_\(name)", path: .relative("/\(name)"), request: type, response: type, acceptableStatuses: [200])
                }
                ApiOperation.get(name: "watch", path: .relative("/events"), events: .eventStream {
                    for (name, type) in shapes {
                        ApiStreamEvent(name, type)
                    }
                })
                ApiOperation.webSocket(
                    name: "sync",
                    path: .relative("/sync"),
                    clientMessages: shapes.map { ApiChannelMessage($0.name, $0.type) },
                    serverMessages: shapes.map { ApiChannelMessage($0.name, $0.type) },
                )
            }
        }
    })
}
