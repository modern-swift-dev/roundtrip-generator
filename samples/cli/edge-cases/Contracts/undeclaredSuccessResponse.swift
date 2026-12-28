import Foundation
import GeneratorModels

extension EdgeCase {
    /// A success response for a status that the operation does not accept.
    static let undeclaredSuccessResponse = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Work") {
            ApiService(name: "Reports") {
                ApiOperation.get(name: "read", path: .relative("/reports"), security: .unsecured, response: .string(), acceptableStatuses: [200])
                    .withSuccessResponse(status: 202, response: .none, requiredHeaders: ["Location"])
            }
        }
    }, refusals: .everyTarget("Operation Read overrides the response of status 202, which it does not accept"))
}
