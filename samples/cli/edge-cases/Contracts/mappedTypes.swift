import Foundation
import GeneratorModels
import TypeScriptApiGenerator

/// A type that only the application has.
private let external = ApiTypeSchema.reference(typeName: "ExternalKey")
private let status = ApiTypeSchema.reference(typeName: "ExternalStatus")
/// A type that the contract declares too, with one that only it uses.
private let amount = ApiTypeSchema.object("Amount") {
    ApiModelProperty.string("minor_units")
    ApiModelProperty.object("currency", of: .stringEnum(typeName: "Currency", values: [(name: "cad", rawName: "CAD")]))
}

private let holder = ApiTypeSchema.object("Holder") {
    ApiModelProperty(rawName: "key", propertyName: "key", dataType: external)
    ApiModelProperty(rawName: "statuses", propertyName: "statuses", dataType: .array(status))
    ApiModelProperty(rawName: "maybe_status", propertyName: "maybeStatus", dataType: status).optional
    ApiModelProperty(rawName: "amounts", propertyName: "amounts", dataType: .keyedByString(.array(amount.asRef)))
}

private let shapes = [("key", external), ("status", status), ("amount", amount.asRef)].flatMap { name, type in
    [
        (name: name, type: type),
        (name: "\(name)List", type: .array(type)),
        (name: "\(name)Map", type: .keyedByString(type, isOptional: true)),
        (name: "\(name)Page", type: .genericReference(typeName: "PagedResults", genericTypes: [type]))
    ]
} + [(name: "holder", type: holder.asRef)]

extension EdgeCase {
    /// Types that the application has, in every place a contract can use them.
    static let mappedTypes = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Shop") {
                ApiService(name: "Orders", references: [amount, holder]) {
                    for (name, type) in shapes {
                        ApiOperation.post(name: "echo_\(name)", path: .relative("/\(name)"), request: type, response: type, acceptableStatuses: [200])
                    }
                    ApiOperation.get(name: "list", path: .relative("/orders/{status}"), parameters: [
                        .path("status", .stringEnumValue(type: status)),
                        .query("levels", .intEnumArray(type: status)).optional,
                        .header("X-Status", .stringEnumValue(type: status, defaultValue: "open"), propertyName: "defaultStatus")
                    ])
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
        },
        // The other targets need mappings or types of their own.
        targets: [.typescript],
        typeScriptMappings: [
            .init(apiTypeName: "ExternalKey", typeScriptType: "QueryKey", imports: [#"import type { QueryKey } from "@tanstack/react-query";"#]),
            .init(apiTypeName: "ExternalStatus", typeScriptType: "string | number"),
            .init(apiTypeName: "Amount", typeScriptType: "Amount", imports: [#"import type { QueryMeta as Amount } from "@tanstack/react-query";"#])
        ],
    )
}
