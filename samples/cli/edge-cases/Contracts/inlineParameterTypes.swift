import Foundation
import GeneratorModels

private func color(_ name: String) -> ApiTypeSchema {
    .stringEnum(typeName: name, values: [(name: "darkRed", rawName: "dark-red"), (name: "blue", rawName: "blue")])
}

private func size(_ name: String) -> ApiTypeSchema {
    .intEnum(typeName: name, values: [(name: "small", rawValue: 1), (name: "large", rawValue: 2)])
}

private let shade = color("Shade")
private let paint = ApiTypeSchema.object("Paint") { ApiModelProperty.object("shade", of: shade) }
private let finish = color("Finish")
private let brush = size("Brush")
private let coat = ApiTypeSchema.object("Coat") { ApiModelProperty.object("finish", of: finish) }

extension EdgeCase {
    /// Enums declared inline in parameters, in every location. Some are also in another
    /// parameter, the body or a registered model, and one is a registered enum of another service.
    static let inlineParameterTypes = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Studio") {
            ApiService(name: "Tools", references: [brush]) {
                ApiOperation.get(name: "brushes", path: .relative("/brushes"), parameters: [.query("brush", .intEnumValue(type: brush))])
            }
            ApiService(name: "Paints", references: [paint]) {
                ApiOperation.get(name: "path", path: .relative("/paints/{color}/{size}"), parameters: [
                    .path("color", .stringEnumValue(type: color("PathColor"))),
                    .path("size", .intEnumValue(type: size("PathSize")))
                ])
                ApiOperation.get(name: "list", path: .relative("/paints"), parameters: [
                    .query("color", .stringEnumValue(type: color("QueryColor"))),
                    .query("size", .intEnumValue(type: size("QuerySize"), defaultValue: 1)).optional,
                    .query("colors", .stringEnumArray(type: color("QueryColors"), defaultValues: ["dark-red"])).optional,
                    .query("sizes", .intEnumArray(type: size("QuerySizes"))),
                    .header("X-Colors", .stringEnumArray(type: color("HeaderColors")), propertyName: "headerColors"),
                    .header("X-Size", .intEnumValue(type: size("HeaderSize")), propertyName: "headerSize").optional,
                    .cookie("cookie_color", .stringEnumValue(type: color("CookieColor")), propertyName: "cookieColor").optional
                ])
                ApiOperation.post(name: "coat", path: .relative("/coats"), parameters: [
                    .query("first", .stringEnumValue(type: finish)),
                    .query("second", .stringEnumValue(type: finish)).optional,
                    .query("shade", .stringEnumValue(type: shade)),
                    .query("brush", .intEnumValue(type: brush))
                ], request: coat, response: paint.asRef)
            }
        }
    })
}
