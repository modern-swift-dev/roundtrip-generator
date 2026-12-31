import Foundation
import GeneratorModels

private let wide = ApiTypeSchema.intEnum(typeName: "Wide", values: [
    (name: "lowest", rawValue: .min),
    (name: "large", rawValue: 5_000_000_000),
    (name: "highest", rawValue: .max)
], initialValue: 5_000_000_000)

private let limits = ApiTypeSchema.object(typeName: "Limits", properties: [
    .int("lowest_int", propertyName: "lowestInt", initialValue: .min),
    .int("highest_int", propertyName: "highestInt", initialValue: .max),
    .int64("lowest_int64", propertyName: "lowestInt64", initialValue: .min),
    .int64("highest_int64", propertyName: "highestInt64", initialValue: .max),
    .int32("lowest_int32", propertyName: "lowestInt32", initialValue: .min),
    .int32("highest_int32", propertyName: "highestInt32", initialValue: .max),
    .int16("lowest_int16", propertyName: "lowestInt16", initialValue: .min),
    .int8("lowest_int8", propertyName: "lowestInt8", initialValue: .min),
    .uint("highest_uint", propertyName: "highestUInt", initialValue: .max),
    .uint32("highest_uint32", propertyName: "highestUInt32", initialValue: .max),
    .uint64("highest_uint64", propertyName: "highestUInt64", initialValue: .max),
    ApiModelProperty(rawName: "wide", propertyName: "wide", dataType: wide.asRef),
    .array("ints", of: .int()),
    .array("uints", of: .uint()),
    ApiModelProperty(rawName: "ints_by_name", propertyName: "intsByName", dataType: .keyedByString(.int()))
])

private let parameters: [(name: String, type: ApiParameter.DataType)] = [
    ("lowest_int", .int(.min)),
    ("highest_int", .int(.max)),
    ("ints", .intArray([.min, .max])),
    ("lowest_int64", .int64(.min)),
    ("int64s", .int64Array([.min, .max])),
    ("lowest_int32", .int32(.min)),
    ("lowest_int16", .int16(.min)),
    ("highest_uint", .uint(.max)),
    ("uints", .uintArray([.min, .max])),
    ("highest_uint32", .uint32(.max)),
    ("highest_uint64", .uint64(.max)),
    ("wide", .intEnumValue(type: wide.asRef, defaultValue: 5_000_000_000)),
    ("wides", .intEnumArray(type: wide.asRef, defaultValues: [.min, .max]))
]

extension EdgeCase {
    /// The smallest and largest integers as defaults of properties and parameters, and as enum values.
    static let integerLimits = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Values") {
                ApiService(name: "Integers", references: [wide, limits]) {
                    ApiOperation.get(name: "list", path: .relative("/integers"), parameters: parameters.map {
                        .query($0.name, $0.type).optional
                    })
                    ApiOperation.post(name: "echo", path: .relative("/integers"), request: limits.asRef, response: limits.asRef, acceptableStatuses: [200])
                }
            }
        },
        refusals: [.typescript: "cannot represent the default -9223372036854775808 of parameter lowest_int of operation List exactly"],
    )
}
