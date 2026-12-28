import Foundation
import GeneratorModels

/// Names of types that generated code uses itself.
private let names = ["Task", "Error", "Data", "Request", "Response", "Event", "Date", "URL"]

/// Models with these names, whose fields say at which level they are declared.
private func models(_ level: String) -> [ApiTypeSchema] {
    names.map { name in
        .object(name) {
            ApiModelProperty.string("\(level)_field")
            ApiModelProperty.date("created_at")
            ApiModelProperty.url("link").optional
            ApiModelProperty.binary("content").optional
        }
    }
}

private func operations(on models: [ApiTypeSchema], named suffix: String) -> [ApiOperation] {
    let path = "/\(suffix.lowercased())"
    return zip(names, models).flatMap { name, model -> [ApiOperation] in
        let path = "\(path)/\(name.lowercased())"
        return [
            .post(
                name: "create\(name)\(suffix)",
                path: .relative(path),
                security: .secured,
                parameters: [.query("since", .dateTime).optional],
                request: model.asRef,
                response: .array(model.asRef),
                acceptableStatuses: [200],
            ),
            .post(
                name: "upload\(name)\(suffix)",
                path: .relative("\(path)/file"),
                requestType: .file,
                responseType: .json(model.asRef),
                acceptableStatuses: [200],
            ),
            .postMultipart(
                name: "attach\(name)\(suffix)",
                path: .relative("\(path)/parts"),
                multiParts: ["file"],
                response: model.asRef,
                acceptableStatuses: [200],
            )
        ]
    } + [
        .get(name: "watch\(suffix)", path: .relative("\(path)/events"), events: .eventStream(resumable: true) {
            for (name, model) in zip(names, models) {
                ApiStreamEvent("\(name)_changed", model.asRef, propertyName: "changed\(name)")
            }
        }),
        .webSocket(
            name: "join\(suffix)",
            path: .relative("\(path)/channel"),
            clientMessages: zip(names, models).map { ApiChannelMessage("say_\($0)", $1.asRef, propertyName: "say\($0)") },
            serverMessages: zip(names, models).map { ApiChannelMessage("said_\($0)", $1.asRef, propertyName: "said\($0)") },
        )
    ]
}

private let packageModels = models("package")
private let moduleModels = models("module")
private let serviceModels = models("service")

extension EdgeCase {
    /// Models with names that Swift, Foundation or Vapor has too, at the package, module and service level, in every kind of operation.
    static let commonSwiftTypeNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused, references: packageModels) {
            ApiModule(name: "Work", references: moduleModels) {
                ApiService(name: "Items", references: serviceModels) {
                    operations(on: packageModels, named: "OfPackage")
                    operations(on: moduleModels, named: "OfModule")
                    operations(on: serviceModels, named: "OfService")
                }
                ApiService(name: "Others") {
                    operations(on: packageModels, named: "OfOthers")
                }
            }
        },
        refusals: [.typescript: "has duplicate generated type names", .express: "type name collision", .openapi: "duplicateSchemaName"],
    )
}
