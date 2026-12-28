import Foundation
import GeneratorModels

private let pageID = UUID()
private let page = ApiTypeSchema.object(typeName: "Page", properties: [
    .string("title"),
    .object("parent", of: .reference(typeName: "Page", uuid: pageID)).optional
], uuid: pageID)

extension EdgeCase {
    /// A model with an optional property of its own type, which a Swift struct cannot have.
    static let directRecursion = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Site") {
            ApiService(name: "Pages", references: [page]) {
                ApiOperation.get(name: "get", path: .relative("/page"), response: page.asRef)
                ApiOperation.put(name: "replace", path: .relative("/page"), request: page.asRef)
            }
        }
    }, refusals: [
        .swift: "Page contains itself (Page.parent is a Page)",
        .vapor: "Page contains itself (Page.parent is a Page)"
    ])
}
