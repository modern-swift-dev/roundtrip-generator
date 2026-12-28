import Foundation
import GeneratorModels

extension EdgeCase {
    /// A header name with characters that HTTP does not allow.
    static let invalidHeaderName = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items") {
                ApiOperation.get(name: "list", path: .relative("/items"), parameters: [.header("X Trace:Id", .string(), propertyName: "traceId")])
            }
        }
    }, refusals: .everyTarget("header parameter \"X Trace:Id\", which is not a valid HTTP header name"))
}
