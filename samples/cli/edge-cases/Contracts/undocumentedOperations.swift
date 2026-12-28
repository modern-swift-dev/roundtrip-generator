import Foundation
import GeneratorModels

extension EdgeCase {
    /// Only an internal operation, so there is nothing to document.
    static let undocumentedOperations = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Probes") {
            ApiService(name: "Health") {
                ApiOperation.get(name: "probe", path: .relative("/probe"), response: .string()).internal()
            }
        }
    })
}
