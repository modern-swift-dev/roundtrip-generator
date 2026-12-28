import Foundation
import GeneratorModels

extension EdgeCase {
    /// A public error with a successful status.
    static let successPublicError = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Work") {
            ApiService(name: "Reports") {
                ApiOperation.get(
                    name: "read",
                    path: .relative("/reports"),
                    security: .unsecured,
                    response: .string(),
                    acceptableStatuses: [200],
                    publicErrors: [.init(status: 202, response: .none)],
                )
            }
        }
    }, refusals: .everyTarget("Operation Read has public error status 202, which is not between 400 and 599"))
}
