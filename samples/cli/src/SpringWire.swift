import Foundation
import GeneratorModels

extension ApiPackage {
    /// Operations that only the Spring Boot sample's tests call: they send every kind of value a contract allows and
    /// compare the raw HTTP exchange. The sample's own application does not serve them.
    static let springWire = ApiPackage(
        name: "Wire",
        targetDirUrl: globalSpring.targetDirUrl,
        modules: [
            ApiModule(name: "Wire", definitions: [.wireBodies])
        ],
    )
}

private extension ApiService {
    /// Each value echoed as a whole JSON body, alone and inside a list and a map, and as a property of `Values`.
    static let wireBodies: ApiService = {
        let level = ApiTypeSchema.intEnum(typeName: "Level", values: [(name: "low", rawValue: 1), (name: "high", rawValue: 2)])
        let values: [(name: String, type: ApiTypeSchema)] = [
            ("string", .string()),
            ("uuid", .uuid),
            ("url", .url()),
            ("binary", .binary),
            ("instant", .date()),
            ("day", .timelessDate),
            ("time", .time),
            ("int", .int()),
            ("double", .double()),
            ("uint", .uint()),
            ("uint64", .uint64()),
            ("level", level.asRef)
        ]
        let object = ApiTypeSchema.object(
            typeName: "Values",
            properties: values.map { ApiModelProperty(rawName: $0.name, propertyName: $0.name, dataType: $0.type).optional },
        )
        let circle = ApiTypeSchema.object(typeName: "CircleSize", properties: [.double("radius")])
        let shape = ApiTypeSchema.dynamicObject(
            typeName: "Shape",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "size",
            objectTypes: [("circle", "circle", circle.asRef)],
            supportGarbage: false,
        )
        func echo(_ name: String, _ path: String, _ type: ApiTypeSchema) -> ApiOperation {
            .post(name: name, path: .relative("/wire/bodies/\(path)"), security: .unsecured, request: type, response: type)
        }
        return ApiService(
            name: "Bodies",
            operations: values.flatMap { value in
                [
                    echo(value.name, value.name, value.type),
                    echo("\(value.name)List", "\(value.name)/list", .array(value.type)),
                    echo("\(value.name)Map", "\(value.name)/map", .keyedByString(value.type))
                ]
            } + [
                echo("binaryNullableMap", "binary/nullable-map", .keyedByString(.binary, isOptional: true)),
                echo("values", "values", object.asRef),
                echo("shape", "shape", shape.asRef)
            ],
            references: [level, object, circle, shape],
        )
    }()
}
