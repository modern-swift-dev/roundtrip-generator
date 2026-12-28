import Foundation
import GeneratorModels

private func color(_ name: String) -> ApiTypeSchema {
    .stringEnum(typeName: name, values: [(name: "red", rawName: "red"), (name: "blue", rawName: "blue")])
}

private func grade(_ name: String) -> ApiTypeSchema {
    .intEnum(typeName: name, values: [(name: "low", rawValue: 1), (name: "high", rawValue: 2)])
}

private func note(_ name: String) -> ApiTypeSchema {
    .object(name) {
        ApiModelProperty.string("text")
        ApiModelProperty.object("inks", of: .array(color("\(name)Ink")))
    }
}

private let article = ApiTypeSchema.object("Article") {
    ApiModelProperty.object("color", of: color("Color"))
    ApiModelProperty.object("colors", of: .array(color("ArrayColor")))
    ApiModelProperty.object("color_map", propertyName: "colorMap", of: .keyedByString(color("MapColor")))
    ApiModelProperty.object("color_grid", propertyName: "colorGrid", of: .array(.array(color("GridColor"))))
    ApiModelProperty.object("grades", of: .array(grade("ArrayGrade")))
    ApiModelProperty.object("grade_map", propertyName: "gradeMap", of: .keyedByString(grade("MapGrade")))
    ApiModelProperty.object("notes", of: .array(note("ArrayNote")))
    ApiModelProperty.object("note_map", propertyName: "noteMap", of: .keyedByString(note("MapNote")))
}

private let change = ApiTypeSchema.object("ArticleChange") {
    ApiModelProperty.object("color", of: color("ChangedColor").asPatchable)
    ApiModelProperty.object("grades", of: ApiTypeSchema.array(grade("Grade")).asPatchable)
    ApiModelProperty.object("note", of: note("Note").asPatchable)
}

private let page = ApiTypeSchema.object("Shelf") {
    ApiModelProperty.object("notes", of: .genericReference(typeName: "PagedResults", genericTypes: [note("ShelfNote")]))
}

extension EdgeCase {
    /// Enums and objects declared inline in arrays, maps and generic arguments.
    static let inlineTypes = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Press") {
            ApiService(name: "Articles", references: [article, change, page]) {
                ApiOperation.put(name: "replace", path: .relative("/article"), request: article.asRef, response: article.asRef)
                ApiOperation.patch(name: "change", path: .relative("/article"), request: change.asRef, response: article.asRef)
                ApiOperation.get(name: "shelf", path: .relative("/shelf"), response: page.asRef)
            }
        }
    })
}
