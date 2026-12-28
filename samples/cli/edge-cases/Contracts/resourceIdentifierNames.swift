import Foundation
import GeneratorModels

private let place = ApiTypeSchema.object("Place") { ApiModelProperty.string("name") }
private let owner = ApiTypeSchema.object("Owner") {
    ApiModelProperty.int64("id")
    ApiModelProperty.string("name")
}

private let places = ApiRestResource(dataType: place, identifierProperty: .int64("place_id", propertyName: "placeId"))

extension EdgeCase {
    /// REST resources whose identifier is not called `id`, also as the payloads of a dynamic object.
    static let resourceIdentifierNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiRestResourceGroup(name: "Places", references: [
                .dynamicObject(
                    typeName: "SearchResult",
                    objectTypes: [(objectTypeName: "place", objectTypeRawName: "place", objectType: places.identifiedDataType.asRef)],
                )
            ], resources: [
                places,
                ApiRestResource(
                    dataType: .object("Country") { ApiModelProperty.string("name", hashable: true) },
                    identifierProperty: .string("country_code", hashable: true),
                    identifierPathParamType: .string(),
                ),
                ApiRestResource(dataType: owner, identifierProperty: .uuid("owner_key", propertyName: "ownerKey"), identifierPathParamType: .string())
            ]).module()
        },
    )
}
