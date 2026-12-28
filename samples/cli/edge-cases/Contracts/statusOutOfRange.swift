import Foundation
import GeneratorModels

extension EdgeCase {
    /// A status that HTTP does not have.
    static let statusOutOfRange = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Work") {
            ApiService(name: "Reports") {
                ApiOperation.get(name: "read", path: .relative("/reports"), security: .unsecured, response: .string(), acceptableStatuses: [200, 600])
            }
        }
    }, refusals: .everyTarget("Operation Read has invalid acceptable status 600"))
}
