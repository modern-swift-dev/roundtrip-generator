import Foundation
import GeneratorModels

extension EdgeCase {
    /// A path placeholder without a parameter cannot be filled in, so every target refuses it.
    static let missingPathParameter = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Admin") {
                ApiService(name: "Users") {
                    ApiOperation.get(name: "get", path: .relative("/users/{user_id}"))
                }
            }
        },
        refusals: .everyTarget("Operation Get has path parameters that do not match the placeholders of /users/{user_id}"),
    )
}
