import Foundation
import GeneratorModels

extension EdgeCase {
    /// Two success responses for one status.
    static let repeatedSuccessResponse = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items") {
                ApiOperation.get(name: "get", path: .relative("/item"), response: .string(), acceptableStatuses: [200, 202])
                    .withSuccessResponse(status: 202, response: .none)
                    .withSuccessResponse(status: 202, response: .json(.string()))
            }
        }
    }, refusals: .everyTarget("Operation Get overrides the response of status 202 more than once"))
}
