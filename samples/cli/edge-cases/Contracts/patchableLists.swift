import Foundation
import GeneratorModels

private let address = ApiTypeSchema.object("Address") { ApiModelProperty.string("zip_code") }
private let patch = ApiTypeSchema.object("Patch") {
    ApiModelProperty(rawName: "names", propertyName: "names", dataType: .array(.string().asPatchable))
    ApiModelProperty(rawName: "addresses", propertyName: "addresses", dataType: .array(address.asRef.asPatchable)).optional
    ApiModelProperty(rawName: "by_name", propertyName: "byName", dataType: .keyedByString(.date().asPatchable)).optional
}

extension EdgeCase {
    /// Lists and maps of patchable values.
    static let patchableLists = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "People") {
            ApiService(name: "Addresses", references: [address, patch]) {
                ApiOperation.patch(name: "update", path: .relative("/addresses"), request: patch.asRef, response: patch.asRef, acceptableStatuses: [200])
            }
        }
    })
}
