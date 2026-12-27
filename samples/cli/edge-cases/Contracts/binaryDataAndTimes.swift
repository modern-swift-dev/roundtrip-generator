import Foundation
import GeneratorModels

private let values: [(name: String, type: ApiTypeSchema)] = [("binary", .binary), ("time", .time)].flatMap { name, type in
    [
        (name, type),
        ("\(name)_list", .array(type)),
        ("\(name)_map", .keyedByString(type)),
        ("\(name)_lists", .keyedByString(.array(type)))
    ]
}

private let object = ApiTypeSchema.object(
    typeName: "Everything",
    properties: values.flatMap { name, type in
        [
            ApiModelProperty(rawName: name, propertyName: name, dataType: type),
            ApiModelProperty(rawName: "maybe_\(name)", propertyName: "maybe_\(name)", dataType: type).optional,
            ApiModelProperty(rawName: "patch_\(name)", propertyName: "patch_\(name)", dataType: type.asPatchable)
        ]
    },
)

extension EdgeCase {
    /// Binary data and times as whole bodies, properties, event data and channel messages, alone and nested.
    static let binaryDataAndTimes = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Values") {
                ApiService(name: "Contents", references: [object]) {
                    for (name, type) in values + [("everything", object.asRef)] {
                        ApiOperation.post(name: "echo_\(name)", path: .relative("/\(name)"), request: type, response: type, acceptableStatuses: [200])
                    }
                    ApiOperation.get(name: "watch", path: .relative("/events"), events: .eventStream {
                        for (name, type) in values {
                            ApiStreamEvent(name, type)
                        }
                    })
                    ApiOperation.webSocket(
                        name: "sync",
                        path: .relative("/sync"),
                        clientMessages: values.map { ApiChannelMessage($0.name, $0.type) },
                        serverMessages: values.map { ApiChannelMessage($0.name, $0.type) },
                    )
                }
            }
        },
        // The TypeScript client does not compile whole bodies that are maps of plain values yet.
        targets: .all(except: .typescript),
    )
}
