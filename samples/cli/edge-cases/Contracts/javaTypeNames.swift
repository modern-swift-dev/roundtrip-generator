import Foundation
import GeneratorModels

private let models = ["Class", "Object", "Runnable", "System", "Thread"].map { name in
    ApiTypeSchema.object(name) { ApiModelProperty.string("title") }
}

extension EdgeCase {
    /// Models of the package named like types that Java imports by default, next to a message channel, whose runtime in Spring
    /// Boot uses `Class`.
    static let javaTypeNames = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused, modules: [
        ApiModule(name: "Names") {
            ApiService(name: "Items") {
                ApiOperation.webSocket(
                    name: "join",
                    path: .relative("/channel"),
                    clientMessages: models.map { ApiChannelMessage("say\($0.typeName ?? "")", $0.asRef) },
                    serverMessages: [ApiChannelMessage("done")],
                )
                for (index, model) in models.enumerated() {
                    ApiOperation.post(name: "send\(index)", path: .relative("/\(index)"), request: model.asRef, response: .array(model.asRef), acceptableStatuses: [200])
                }
            }
        }
    ], references: models))
}
