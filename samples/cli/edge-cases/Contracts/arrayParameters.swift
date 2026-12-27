import Foundation
import GeneratorModels

private let color = ApiTypeSchema.stringEnum(typeName: "Color", values: [(name: "darkRed", rawName: "dark-red"), (name: "blue", rawName: "blue")])
private let size = ApiTypeSchema.intEnum(typeName: "Size", values: [(name: "small", rawValue: 1), (name: "large", rawValue: 2)])
private let types: [(name: String, type: ApiParameter.DataType, defaulted: ApiParameter.DataType)] = [
    ("bool", .boolArray(), .boolArray([true, false])),
    ("string", .stringArray(), .stringArray(["a", "b"])),
    ("int", .intArray(), .intArray([1, -2])),
    ("int16", .int16Array(), .int16Array([1, -2])),
    ("int32", .int32Array(), .int32Array([1, -2])),
    ("int64", .int64Array(), .int64Array([1, -2])),
    ("uint", .uintArray(), .uintArray([1, 2])),
    ("uint16", .uint16Array(), .uint16Array([1, 2])),
    ("uint32", .uint32Array(), .uint32Array([1, 2])),
    ("uint64", .uint64Array(), .uint64Array([1, 2])),
    ("color", .stringEnumArray(type: color), .stringEnumArray(type: color, defaultValues: ["blue"])),
    ("size", .intEnumArray(type: size), .intEnumArray(type: size, defaultValues: [1, 2]))
]

extension EdgeCase {
    /// Arrays of every type in every location, required, optional and with a default, and
    /// query names with brackets.
    static let arrayParameters = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Values") {
            ApiService(name: "Arrays", references: [color, size]) {
                for (name, type, defaulted) in types {
                    // No generator accepts an array of enum values in a path.
                    if !["color", "size"].contains(name) {
                        ApiOperation.get(name: "\(name)Path", path: .relative("/\(name)/{values}"), parameters: [.path("values", type)])
                    }
                    ApiOperation.get(name: "\(name)Others", path: .relative("/\(name)"), parameters: [
                        .query("in_query[]", type, propertyName: "inQuery"),
                        .query("filter[maybe]", type, propertyName: "maybeInQuery").optional,
                        .query("defaulted", defaulted).optional,
                        .header("X-Values", type, propertyName: "inHeader"),
                        .header("X-Maybe-Values", type, propertyName: "maybeInHeader").optional,
                        .cookie("values", type, propertyName: "inCookie"),
                        .cookie("maybe_values", type, propertyName: "maybeInCookie").optional
                    ])
                }
            }
        }
    })
}
