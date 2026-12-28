import Foundation
import GeneratorModels

extension EdgeCase {
    /// A Kotlin base package with a keyword.
    static let keywordBasePackage = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Shop") {
                ApiService(name: "Items") {
                    ApiOperation.get(name: "get", path: .relative("/items/{id}"), parameters: [.path("id", .int64())])
                }
            }
        },
        refusals: [
            .kotlin: "Invalid Kotlin base package: in.acme.api. Use identifiers that are not Kotlin keywords",
            .android: "Invalid KotlinAndroid base package: in.acme.api. Use identifiers that are not Kotlin keywords",
            .spring: "Invalid Kotlin Spring Boot base package: in.acme.api. Use identifiers that are not Kotlin keywords"
        ],
        kotlinBasePackage: "in.acme.api",
    )
}
