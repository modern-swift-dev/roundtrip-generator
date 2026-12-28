import Foundation
import GeneratorModels

private let decoder = ApiTypeSchema.stringEnum(typeName: "Decoder", values: [(name: "video", rawName: "video"), (name: "audio", rawName: "audio")], supportGarbage: true)
private let serializer = ApiTypeSchema.intEnum(typeName: "Serializer", values: [(name: "compact", rawValue: 1), (name: "pretty", rawValue: 2)])
private let list = ApiTypeSchema.object("List") {
    ApiModelProperty.arrayOfString("titles")
    ApiModelProperty.ref("decoder", of: decoder)
}

private let map = ApiTypeSchema.object("Map") {
    ApiModelProperty.arrayOfRef("lists", of: list)
    ApiModelProperty.keyedByString("legend")
}

private let request = ApiTypeSchema.object("Request") {
    ApiModelProperty.ref("map", of: map)
    ApiModelProperty.ref("serializer", of: serializer)
    ApiModelProperty.date("sent_at", propertyName: "sentAt").optional
}

extension EdgeCase {
    /// Models of the package, which share a Kotlin package with the runtime, named like types that it and Kotlin use.
    static let packageTypeNames = EdgeCase(
        ApiPackage(
            name: "Example",
            targetDirUrl: .unused,
            modules: [
                ApiModule(name: "Maps", definitions: [
                    ApiService(
                        name: "Requests",
                        operations: [
                            .post(name: "send", path: .relative("/requests"), request: request.asRef, response: .array(map.asRef), acceptableStatuses: [200]),
                            .get(name: "lists", path: .relative("/lists"), parameters: [
                                .query("decoder", .stringEnumValue(type: decoder.asRef, defaultValue: "video"))
                            ], response: .array(list.asRef))
                        ],
                        references: [],
                    )
                ])
            ],
            references: [decoder, serializer, list, map, request],
        ),
        // The Swift generators and the Express server do not qualify the names they use yet.
        targets: .all(except: .swift, .vapor, .express),
        kotlinFeatures: [.koinModule, .mocks],
    )
}
