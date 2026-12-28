import Foundation
import GeneratorModels

extension EdgeCase {
    /// Two public errors with one status.
    static let repeatedPublicError = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items") {
                ApiOperation.get(name: "get", path: .relative("/item"), response: .string(), publicErrors: [
                    .init(status: 409, response: .none),
                    .init(status: 409, response: .json(.string()))
                ])
            }
        }
    }, refusals: .everyTarget("Operation Get declares public error status 409 more than once"))
}
