import Foundation
import GeneratorModels

private let names = ["create", "bulkCreate", "massBulkCreate"]

extension EdgeCase {
    /// Operations of every kind whose names end with the names of others, in two services.
    static let overlappingOperationNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Shop") {
                for service in ["Orders", "Carts"] {
                    ApiService(name: service) {
                        for name in names {
                            let path = "/\(service.lowercased())/\(name)"
                            ApiOperation.post(name: name, path: .relative(path), request: .string(), response: .string())
                            ApiOperation.get(name: "\(name)Events", path: .relative("\(path)/events"), events: .eventStream(events: [ApiStreamEvent("done")]))
                            ApiOperation.webSocket(
                                name: "\(name)Chat",
                                path: .relative("\(path)/chat"),
                                clientMessages: [ApiChannelMessage("leave")],
                                serverMessages: [ApiChannelMessage("done")],
                            )
                            ApiOperation.postMultipart(name: "\(name)Upload", path: .relative("\(path)/upload"), multiParts: ["file"])
                            ApiOperation.get(
                                name: "\(name)List",
                                path: .relative("\(path)/list"),
                                response: .genericReference(typeName: "PagedResults", genericTypes: [name == "create" ? .string() : name == "bulkCreate" ? .int() : .bool()]),
                            )
                        }
                    }
                }
            }
        },
        // The TypeScript client does not compile requests whose body is a plain string yet.
        targets: .all(except: .typescript),
        kotlinFeatures: [.mocks],
    )
}
