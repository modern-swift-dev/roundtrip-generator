import Foundation
import GeneratorModels

extension EdgeCase {
    /// The same acceptable status twice.
    static let duplicateStatuses = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Work") {
            ApiService(name: "Reports") {
                ApiOperation.get(name: "read", path: .relative("/reports"), security: .unsecured, response: .string(), acceptableStatuses: [200, 200])
            }
        }
    }, refusals: .everyTarget("Operation Read declares status 200 more than once"))
}
