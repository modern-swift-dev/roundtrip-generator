import Foundation
import GeneratorModels

extension EdgeCase {
    /// A repeated part that may never occur.
    static let emptyPartLimit = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items") {
                ApiOperation.postMultipart(name: "upload", path: .relative("/items"), multiParts: ["file", "metadata"])
                    .withRepeatedMultipartParts(["file"])
                    .withMaxMultipartParts(["file": 0])
            }
        }
    }, refusals: .everyTarget("limits the number of file multipart parts to 0, which allows none"))
}
