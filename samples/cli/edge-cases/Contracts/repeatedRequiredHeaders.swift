import Foundation
import GeneratorModels

extension EdgeCase {
    /// The same required response header twice, in different case.
    static let repeatedRequiredHeaders = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Work") {
            ApiService(name: "Reports") {
                ApiOperation.get(name: "read", path: .relative("/reports"), security: .unsecured, response: .string(), acceptableStatuses: [200, 202])
                    .withSuccessResponse(status: 202, response: .none, requiredHeaders: ["Location", "location"])
            }
        }
    }, refusals: .everyTarget("Operation Read requires response header location of status 202 more than once"))
}
