import Foundation
import GeneratorModels

private let page = ApiTypeSchema.object("PagedResults") { ApiModelProperty.string("title") }

extension EdgeCase {
    /// A model named `PagedResults` next to paged results.
    ///
    /// Not for the Kotlin targets: their services use the runtime's type instead of the model.
    static let mappedGenericNameWithPages = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Shop") {
                ApiService(name: "Orders", references: [page]) {
                    ApiOperation.get(name: "get", path: .relative("/page"), response: page.asRef)
                    ApiOperation.get(name: "list", path: .relative("/pages"), response: .genericReference(typeName: "PagedResults", genericTypes: [.string()]))
                }
            }
        },
        targets: .all(except: .kotlin, .android, .spring),
        refusals: [
            .typescript: "declares a model named PagedResults and also uses the generic type PagedResults",
            .express: "declares a model named PagedResults and also has paged results"
        ],
    )
}
