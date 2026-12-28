import Foundation
import GeneratorModels

extension EdgeCase {
    /// A text part that the operation does not declare.
    static let undeclaredTextPart = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items") {
                ApiOperation.postMultipart(name: "upload", path: .relative("/items"), multiParts: ["file", "metadata"])
                    .withTextMultipartParts(["metdata"])
            }
        }
    }, refusals: .everyTarget("configures multipart part metdata, which it does not declare"))
}
