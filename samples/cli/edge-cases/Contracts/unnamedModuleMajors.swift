import Foundation
import GeneratorModels

private let noteV1 = ApiTypeSchema.object("Note") { ApiModelProperty.string("text") }
private let noteV2 = ApiTypeSchema.object("Note") { ApiModelProperty.array("lines", of: .string()) }

extension EdgeCase {
    /// A module without a name that serves two majors, each with its own model of the package. The models have one name.
    static let unnamedModuleMajors = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused, modules: [
            ApiModule(name: "", definitions: [
                ApiService(name: "Notes", operations: [
                    .get(name: "get", path: .relative("/note"), response: noteV1.asRef).versioned(.v1),
                    .get(name: "get", path: .relative("/note"), response: noteV2.asRef).versioned(.v2)
                ])
            ])
        ], references: [noteV1, noteV2]),
        kotlinFeatures: [.koinModule, .mocks],
    )
}
