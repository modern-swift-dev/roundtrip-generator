import Foundation
import GeneratorModels

extension EdgeCase {
    /// A required response header with characters that HTTP does not allow in a name.
    static let invalidRequiredHeaderName = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items") {
                ApiOperation.get(name: "get", path: .relative("/item"), response: .string(), acceptableStatuses: [200, 202])
                    .withSuccessResponse(status: 202, response: .none, requiredHeaders: ["Retry After"])
            }
        }
    }, refusals: .everyTarget("requires response header \"Retry After\" for status 202, which is not a valid HTTP header name"))
}
