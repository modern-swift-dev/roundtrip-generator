import Foundation
import GeneratorModels

extension EdgeCase {
    /// Koin modules and mocks without the types that group the services.
    static let withoutApiModules = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused, generateApiModules: false) {
            ApiModule(name: "Shop") {
                ApiService(name: "Items") {
                    ApiOperation.get(name: "get", path: .relative("/items"), response: .string())
                }
                ApiService(name: "Orders") {
                    ApiOperation.get(name: "get", path: .relative("/orders"), response: .string())
                }
            }
        },
        kotlinFeatures: [.koinModule, .mocks],
    )
}
