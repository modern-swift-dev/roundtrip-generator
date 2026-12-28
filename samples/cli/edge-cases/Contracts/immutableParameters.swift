import Foundation
import GeneratorModels

extension EdgeCase {
    /// Immutable parameters: set once if they have no default, and constants if they have one.
    static let immutableParameters = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items") {
                ApiOperation.get(name: "list", path: .relative("/items/{group}"), parameters: [
                    .path("group", .string()).immutable,
                    .query("filter", .string()).immutable,
                    .query("sort", .string()).optional.immutable,
                    .query("version", .int(2)).immutable,
                    .query("view", .string("nil")).optional.immutable,
                    .header("X-Trace", .string(), propertyName: "trace").optional.immutable,
                    .cookie("ids", .int64Array()).optional.immutable
                ])
                ApiOperation.get(name: "count", path: .relative("/count"), parameters: [.query("since", .date).optional.immutable])
            }
        }
    })
}
