import Foundation
import GeneratorModels

private let size = ApiTypeSchema.intEnum(typeName: "Size", values: [(nil, -1), (nil, 0), (nil, 10), (nil, 200), ("huge", 1000)])

private let page = ApiTypeSchema.object("Page") {
    ApiModelProperty.url("home", initialValue: URL(string: "https://example.com/a?b=c&d=%20"))
    ApiModelProperty.string("title", initialValue: "A \"quoted\" title")
    ApiModelProperty.int("columns", initialValue: -2)
    ApiModelProperty.date("published_at", initialValue: Date(timeIntervalSince1970: 1_700_000_000))
    ApiModelProperty.stringEnum("state", values: ["draft", "done"], initialValue: "draft")
    ApiModelProperty.url("next", initialValue: URL(string: "https://example.com"))
}

private let link = ApiTypeSchema.object("Link") {
    ApiModelProperty.string("name")
    ApiModelProperty.url("target", initialValue: URL(string: "https://example.com")).optional
}

extension EdgeCase {
    /// Defaults of model properties, with URLs first and last, and of enum parameters whose values have no name.
    static let propertyDefaults = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Site") {
            ApiService(name: "Pages", references: [size, page, link]) {
                ApiOperation.post(name: "save", path: .relative("/pages"), request: page.asRef, response: link.asRef)
                for value in [-1, 0, 10, 200, 1000] {
                    let name = value < 0 ? "minus\(-value)" : "\(value)"
                    ApiOperation.get(name: "list\(name)", path: .relative("/pages/\(name)"), parameters: [
                        .query("size", .intEnumValue(type: size, defaultValue: value)),
                        .query("sizes", .intEnumArray(type: size, defaultValues: [value, 10])).optional
                    ])
                }
            }
        }
    })
}
