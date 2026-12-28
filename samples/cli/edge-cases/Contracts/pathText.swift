import Foundation
import GeneratorModels

extension EdgeCase {
    /// Characters with a meaning in URLs, or in the route patterns of a server, and placeholders that are not identifiers.
    static let pathText = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Store") {
            ApiService(name: "Items") {
                ApiOperation.get(name: "plain", path: .relative("/café au lait/100%"))
                ApiOperation.get(name: "encoded", path: .relative("/caf%c3%a9%20noir/%2F%3F%23"))
                ApiOperation.get(name: "patterns", path: .relative(#"/fn(x)/a+b/*/**/[a]!/\/$%7Bb%7D/%23%7Bc%7D"#))
                ApiOperation.post(name: "batch", path: .relative("/items:batch"), request: nil)
                ApiOperation.get(name: "get", path: .relative("/items/{item-id}/{part.id}"), parameters: [
                    .path("item-id", .string(), propertyName: "itemId"), .path("part.id", .int64(), propertyName: "partId")
                ])
            }
        }
    })
}
