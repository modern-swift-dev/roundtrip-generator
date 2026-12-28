import Foundation
import GeneratorModels

extension EdgeCase {
    /// A status that is both acceptable and a public error.
    static let statusOfPublicErrorAccepted = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Work") {
            ApiService(name: "Reports") {
                ApiOperation.get(
                    name: "read",
                    path: .relative("/reports"),
                    security: .unsecured,
                    response: .string(),
                    acceptableStatuses: [200, 409],
                    publicErrors: [.init(status: 409, response: .none)],
                )
            }
        }
    }, refusals: .everyTarget("Operation Read declares status 409 as both an acceptable status and a public error"))
}
