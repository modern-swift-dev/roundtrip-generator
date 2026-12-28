import Foundation
import GeneratorModels

extension EdgeCase {
    /// A path with an encoded line break.
    static let controlCharacterInPath = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items") { ApiOperation.get(name: "get", path: .relative("/items%0A")) }
        }
    }, refusals: .everyTarget("that is not valid UTF-8, or a control character"))
}
