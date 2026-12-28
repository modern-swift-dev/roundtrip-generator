import Foundation
import GeneratorModels

extension EdgeCase {
    /// Operations that only a client has, because another server serves them.
    static let onlyAbsolutePaths = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Shop") {
                ApiService(name: "Orders") {
                    ApiOperation.get(name: "status", path: .absolute("https://status.example.com/now"), response: .string())
                }
            }
        },
    )
}
