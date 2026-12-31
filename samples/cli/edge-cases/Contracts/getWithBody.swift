import Foundation
import GeneratorModels

extension EdgeCase {
    /// A `GET` with a request body, which OkHttp, `URLSession` and `fetch` cannot send.
    static let getWithBody = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items") {
                ApiOperation(
                    name: "search",
                    method: .get,
                    path: .relative("/items"),
                    security: .unsecured,
                    parameters: [],
                    request: .json(.array(.string())),
                    response: .json(.string()),
                    acceptableStatuses: [200],
                    extraImports: [],
                )
            }
        }
    }, refusals: .everyTarget("Operation search sends a request body with GET"))
}
