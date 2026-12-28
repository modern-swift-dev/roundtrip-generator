import Foundation
import GeneratorModels

/// Names of types that TypeScript, Node.js, Express or the generated runtimes have too.
private let names = [
    "AbortSignal", "Application", "Array", "ArrayBuffer", "AsyncIterable", "Awaited", "Blob", "Boolean", "Buffer", "Date", "Error", "Function",
    "Handler", "Map", "NextFunction", "NonNullable", "Number", "Object", "Partial", "Promise", "Readonly", "ReadonlyMap", "Record",
    "Request", "RequestHandler", "Response", "ReturnType", "Set", "StreamMessage", "String", "Symbol", "Uint8Array", "URL", "WeakMap"
]

private let models = names.map { name in
    ApiTypeSchema.object(name) {
        ApiModelProperty.date("created_at")
        ApiModelProperty.url("link").optional
        ApiModelProperty.binary("content").optional
        ApiModelProperty.keyedByString("labels", valueType: .string()).optional
    }
}

private let everything = ApiTypeSchema.object(
    typeName: "Everything",
    properties: zip(names, models).map { ApiModelProperty(rawName: $0, propertyName: $0, dataType: $1.asRef) },
)
private let envelope = ApiTypeSchema.dynamicObject(
    typeName: "Envelope",
    objectTypePropertyName: "kind",
    objectTypes: zip(names, models).map { (objectTypeName: $0, objectTypeRawName: $0, objectType: $1.asRef) },
)

extension EdgeCase {
    /// Models named like types of the language, the platform and the frameworks, in every kind of operation.
    static let builtInTypeNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Names") {
                ApiService(name: "Items", references: models + [everything, envelope]) {
                    for (name, model) in zip(names, models) {
                        ApiOperation.post(
                            name: "send\(name)", path: .relative("/\(name)"), security: .secured, request: model.asRef, response: .array(model.asRef), acceptableStatuses: [200],
                        )
                    }
                    ApiOperation.post(name: "sendAll", path: .relative("/everything"), request: everything.asRef, response: envelope.asRef, acceptableStatuses: [200])
                    ApiOperation.get(name: "watch", path: .relative("/events"), events: .eventStream(resumable: true) {
                        for (name, model) in zip(names, models) {
                            ApiStreamEvent("\(name)_changed", model.asRef, propertyName: "changed\(name)")
                        }
                    })
                    ApiOperation.webSocket(
                        name: "join",
                        path: .relative("/channel"),
                        clientMessages: zip(names, models).map { ApiChannelMessage("say_\($0)", $1.asRef, propertyName: "say\($0)") },
                        serverMessages: zip(names, models).map { ApiChannelMessage("said_\($0)", $1.asRef, propertyName: "said\($0)") },
                    )
                }
            }
        },
    )
}
