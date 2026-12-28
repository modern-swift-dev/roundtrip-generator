import Foundation
import GeneratorModels

private let item = ApiTypeSchema.object("Item") { ApiModelProperty.string("name") }

extension EdgeCase {
    /// Operations that leave their statuses out, with and without a response.
    static let defaultStatuses = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items", references: [item]) {
                ApiOperation.post(name: "create", path: .relative("/items"), request: item.asRef, response: item.asRef)
                ApiOperation.post(name: "send", path: .relative("/sent"), request: item.asRef)
                ApiOperation.post(name: "convert", path: .relative("/converted"), requestType: .json(item.asRef), responseType: .json(item.asRef))
                ApiOperation.post(name: "render", path: .relative("/rendered"), responseType: .binary(mimeType: "image/png"))
                ApiOperation.postMultipart(name: "scan", path: .relative("/scanned"), multiParts: ["file"], response: item.asRef)
                ApiOperation.postMultipart(name: "attach", path: .relative("/attached"), multiParts: ["file"])
                ApiOperation.delete(name: "remove", path: .relative("/items"), response: item.asRef)
                ApiOperation.delete(name: "clear", path: .relative("/all"))
            }
        }
    })
}
