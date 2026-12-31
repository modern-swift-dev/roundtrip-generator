import Foundation
import GeneratorModels

extension EdgeCase {
    /// Fixed segments where another operation has a placeholder, which Vapor's router does not try once the fixed segment
    /// matched: with a body, an operation named `self`, and different names behind the fixed segment.
    static let fixedSegmentsBesidePlaceholders = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Store") {
            ApiService(name: "Users") {
                ApiOperation.get(name: "me", path: .relative("/users/me"), response: .string())
                ApiOperation.get(name: "mySection", path: .relative("/users/me/{section}"), parameters: [.path("section", .string())], response: .string())
                ApiOperation.get(name: "self", path: .relative("/users/{id}/{kind}/{entry}"), parameters: [
                    .path("id", .string()), .path("kind", .string()), .path("entry", .string())
                ], response: .string())
                ApiOperation.post(name: "saveMe", path: .relative("/users/a;b c"), request: .string())
                ApiOperation.post(name: "savePost", path: .relative("/users/{id}/posts"), parameters: [.path("id", .string())], request: .string())
            }
        }
    })
}
