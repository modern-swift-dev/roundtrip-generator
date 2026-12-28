import Foundation
import GeneratorModels

private let catalogCategory = ApiTypeSchema.object("Category") {
    ApiModelProperty.string("name")
    ApiModelProperty.stringEnum("state", values: ["open", "closed"])
}

private let blogCategory = ApiTypeSchema.object("Category") {
    ApiModelProperty.string("topic")
}

private let postSummary = ApiTypeSchema.object("Summary") { ApiModelProperty.ref("category", of: blogCategory) }
private let authorSummary = ApiTypeSchema.object("Summary") { ApiModelProperty.int32("posts") }

private func save(_ name: String, _ type: ApiTypeSchema) -> ApiOperation {
    .post(name: name, path: .relative("/\(name)"), request: type.asRef, response: .array(type.asRef))
}

extension EdgeCase {
    /// Types with one name in different modules and services, all of them used by both majors.
    static let apiMajorSharedTypes = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused, modules: [
        ApiModule(name: "Catalog", definitions: [
            ApiService(name: "Categories", operations: [
                save("categories", catalogCategory).versioned(.v1, .v2),
                save("drafts", catalogCategory)
            ])
        ], references: [catalogCategory]),
        ApiModule(name: "Blog", definitions: [
            ApiService(name: "Posts", operations: [save("posts", postSummary).versioned(.v1, .v2)], references: [postSummary]),
            ApiService(name: "Authors", operations: [save("authors", authorSummary).versioned(.v1, .v2)], references: [authorSummary])
        ], references: [blogCategory])
    ]), refusals: [
        .typescript: "has duplicate generated type names",
        .openapi: "would both be the OpenAPI component"
    ])
}
