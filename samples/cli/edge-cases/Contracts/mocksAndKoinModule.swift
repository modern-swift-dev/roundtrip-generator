import Foundation
import GeneratorModels

private let item = ApiTypeSchema.object("Item") {
    ApiModelProperty.string("name")
}

private let category = ApiTypeSchema.object("Category") {
    ApiModelProperty.string("name")
}

private let region = ApiTypeSchema.stringEnum(typeName: "Region", values: [(name: "north", rawName: "north")])

extension EdgeCase {
    /// Koin modules and mocks of every kind of operation, with models of every scope and the runtime of another client.
    static let mocksAndKoinModule = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused, references: [region]) {
            ApiModule(name: "Shop", references: [category]) {
                ApiService(name: "Items", references: [item]) {
                    ApiOperation.get(name: "get", path: .relative("/items/{id}"), parameters: [.path("id", .string())], response: item.asRef)
                    ApiOperation.get(name: "categories", path: .relative("/categories"), response: .array(category.asRef))
                    ApiOperation.get(name: "list", path: .relative("/items"), response: .genericReference(typeName: "PagedResults", genericTypes: [item.asRef]))
                    ApiOperation.get(
                        name: "watch",
                        path: .relative("/items/events"),
                        events: .eventStream(resumable: true, events: [ApiStreamEvent("category", category.asRef)]),
                    )
                    ApiOperation.webSocket(
                        name: "chat",
                        path: .relative("/items/chat"),
                        clientMessages: [ApiChannelMessage("category", category.asRef)],
                        serverMessages: [ApiChannelMessage("region", region.asRef)],
                    )
                    ApiOperation.postMultipart(name: "upload", path: .relative("/items/upload"), multiParts: ["file"], response: category.asRef)
                    ApiOperation.post(name: "send", path: .relative("/items/file"), requestType: .file)
                    ApiOperation.post(name: "object", path: .relative("/items/object"), request: region.asRef)
                }
            }
            ApiModule(name: "Admin") {
                ApiService(name: "Users") {
                    ApiOperation.get(name: "get", path: .relative("/users"), response: region.asRef)
                }
            }
        },
        kotlinFeatures: [.koinModule, .mocks, .sharedRuntime],
    )
}
