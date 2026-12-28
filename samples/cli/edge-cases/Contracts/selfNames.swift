import Foundation
import GeneratorModels

private let links = ApiTypeSchema.object("Links") {
    ApiModelProperty.string("self")
    ApiModelProperty.string("next").optional
    ApiModelProperty.string("precedencegroup").optional
}

private let document = ApiTypeSchema.object("Document") {
    ApiModelProperty.ref("_links", propertyName: "links", of: links)
}

private let reference = ApiTypeSchema.dynamicObject(
    typeName: "DocumentReference",
    objectTypePropertyName: "kind",
    objectDataPropertyName: "target",
    alternateObjectDataPropertyName: "value",
    objectTypes: [(objectTypeName: "self", objectTypeRawName: "self", objectType: document.asRef)],
    extraProperties: [.string("self")],
)

extension EdgeCase {
    /// `self` as the name of a property, a variant, a parameter, a multipart part and an operation, like the links of HAL.
    static let selfNames = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Library") {
            ApiService(name: "Documents", references: [links, document, reference]) {
                ApiOperation.get(name: "self", path: .relative("/documents/{self}"), parameters: [
                    .path("self", .string()),
                    .query("precedencegroup", .int()).optional
                ], response: document.asRef)
                ApiOperation.post(name: "refer", path: .relative("/references"), request: reference.asRef, response: reference.asRef, acceptableStatuses: [200])
                ApiOperation.postMultipart(name: "upload", path: .relative("/documents"), multiParts: ["self"])
            }
        }
    })
}
