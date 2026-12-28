import Foundation
import GeneratorModels

private let values = ["1.0", "1e3", "0x1F", "Null", "True", "yes", "no", "on", "~", "2024-01-01", "a: b #c", "é"]
private let types = ["Null", "Yes"].map { name in
    ApiTypeSchema.object(typeName: name, properties: values.enumerated().map { index, value in
        ApiModelProperty(rawName: value, propertyName: "value\(index)", dataType: .string())
    })
}

extension EdgeCase {
    /// Models and JSON properties whose names YAML readers take for a number, a date, a boolean or null.
    static let yamlValueNames = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Names", references: types) {
                for (index, type) in types.enumerated() {
                    ApiOperation.post(name: "echo\(index)", path: .relative("/names/\(index)"), request: type.asRef, response: type.asRef)
                }
            }
        }
    })
}
