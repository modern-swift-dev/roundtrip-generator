import Foundation
import GeneratorModels

private let item = ApiTypeSchema.object("Item") { ApiModelProperty.string("name") }

extension EdgeCase {
    /// A typed response with a status that only clients accept and that has no body to decode.
    static let bodylessClientStatuses = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Shop") {
                ApiService(name: "Items", references: [item]) {
                    ApiOperation.get(name: "get", path: .relative("/item"), response: item.asRef)
                        .withClientOnlyAcceptableStatuses([204])
                }
            }
        },
        refusals: [
            .typescript: "TypeScript operation Get has a typed response but accepts bodyless HTTP status 204",
            .kotlin: "Kotlin operation Get has a typed response but accepts bodyless HTTP status 204",
            .android: "KotlinAndroid operation Get has a typed response but accepts bodyless HTTP status 204"
        ],
    )
}
