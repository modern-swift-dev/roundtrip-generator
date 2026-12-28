import Foundation
import GeneratorModels

extension EdgeCase {
    /// Placeholders with different names in the same position, and a repeated position name further down the path.
    static let placeholderNames = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Store") {
            ApiService(name: "Users") {
                ApiOperation.get(name: "get", path: .relative("/users/{id}"), parameters: [.path("id", .string())], response: .string())
                ApiOperation.delete(name: "delete", path: .relative("/users/{user_id}"), parameters: [
                    .path("user_id", .string(), propertyName: "userId")
                ])
                ApiOperation.get(name: "post", path: .relative("/users/{owner}/posts/{id}"), parameters: [
                    .path("owner", .string()), .path("id", .string())
                ], response: .string())
            }
        }
    })
}
