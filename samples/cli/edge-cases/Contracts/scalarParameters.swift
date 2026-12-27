import Foundation
import GeneratorModels

private let color = ApiTypeSchema.stringEnum(typeName: "Color", values: [(name: "darkRed", rawName: "dark-red"), (name: "blue", rawName: "blue")])
private let size = ApiTypeSchema.intEnum(typeName: "Size", values: [(name: "small", rawValue: 1), (name: "large", rawValue: 2)])
private let types: [(name: String, type: ApiParameter.DataType)] = [
    ("bool", .bool()),
    ("string", .string()),
    ("int", .int()),
    ("int16", .int16()),
    ("int32", .int32()),
    ("int64", .int64()),
    ("uint", .uint()),
    ("uint16", .uint16()),
    ("uint32", .uint32()),
    ("uint64", .uint64()),
    ("color", .stringEnumValue(type: color)),
    ("size", .intEnumValue(type: size))
]

extension EdgeCase {
    /// Every scalar type but dates in the path, the query, a header and a cookie, required and optional.
    static let scalarParameters = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Values") {
                ApiService(name: "Scalars", references: [color, size]) {
                    for (name, type) in types {
                        ApiOperation.get(name: "\(name)Path", path: .relative("/\(name)/{value}"), parameters: [.path("value", type)])
                        ApiOperation.get(name: "\(name)Others", path: .relative("/\(name)"), parameters: [
                            .query("in_query", type, propertyName: "inQuery"),
                            .query("maybe_in_query", type, propertyName: "maybeInQuery").optional,
                            .header("X-Value", type, propertyName: "inHeader"),
                            .header("X-Maybe-Value", type, propertyName: "maybeInHeader").optional,
                            .cookie("value", type, propertyName: "inCookie"),
                            .cookie("maybe_value", type, propertyName: "maybeInCookie").optional
                        ])
                    }
                }
            }
        },
        kotlinFeatures: [.sharedRuntime],
    )
}
