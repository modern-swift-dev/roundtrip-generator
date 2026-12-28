import Foundation
import GeneratorModels

extension ApiPackage {
    /// Operations that only the tests of the Kotlin samples call: they send every kind of value a contract allows and
    /// compare the raw HTTP exchange. The Spring sample's own application does not serve them.
    private static let wire = ApiPackage(
        name: "Wire",
        targetDirUrl: globalSpring.targetDirUrl,
        modules: [
            ApiModule(name: "Wire", definitions: [.wireBodies, .wireParameters, .wireStreams])
        ],
    )

    static let wireSpring = wire.output(to: globalSpring.targetDirUrl)
    static let wireKotlin = wire.output(to: catalogV1Kotlin.targetDirUrl)
    static let wireAndroid = wire.output(to: catalogV1Android.targetDirUrl)
}

private extension ApiService {
    /// One property of each presence. An omittable property is never `null` in JSON, and an optional one may be.
    private static let presence = ApiTypeSchema.object(
        typeName: "Presence",
        properties: [.string("name"), .string("nick").omittable, .string("note").optional],
    )

    /// Each value echoed as a whole JSON body, alone and inside a list and a map, and as a property of `Values`.
    static let wireBodies: ApiService = {
        let level = ApiTypeSchema.intEnum(typeName: "Level", values: [(name: "low", rawValue: 1), (name: "high", rawValue: 5_000_000_000)])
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
        let localizedBinary = ApiTypeSchema.genericReference(typeName: "LocalizedData", genericTypes: [.binary])
        let circle = ApiTypeSchema.object(typeName: "CircleSize", properties: [.double("radius")])
        let shape = ApiTypeSchema.dynamicObject(
            typeName: "Shape",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "size",
            objectTypes: [("circle", "circle", circle.asRef)],
            supportGarbage: false,
        )
        let owner = ApiTypeSchema.object(
            typeName: "NameOwner",
            properties: [ApiModelProperty(rawName: "full_name", propertyName: "full_name", dataType: .string())],
        )
        let created = ApiModelProperty(rawName: "created_at", propertyName: "created_at", dataType: .string())
        let names = ApiTypeSchema.object(
            typeName: "Names",
            properties: [
                created,
                ApiModelProperty(rawName: "URL", propertyName: "URL", dataType: .string()),
                ApiModelProperty(rawName: "class", propertyName: "class", dataType: .string()),
                ApiModelProperty(rawName: "owned_by", propertyName: "owned_by", dataType: owner),
                ApiModelProperty(rawName: "phone_number", propertyName: "phone_number", dataType: ApiTypeSchema.string().asPatchable)
            ],
        )
        let namedShape = ApiTypeSchema.dynamicObject(
            typeName: "NamedShape",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "size",
            objectTypes: [("circle", "circle", circle.asRef)],
            extraProperties: [created],
        )
        let blobs = ApiTypeSchema.array(.binary)
        let binaries = ApiTypeSchema.object(
            typeName: "Binaries",
            properties: [
                .string("result"),
                .string("other"),
                ApiModelProperty(rawName: "direct", propertyName: "direct", dataType: .binary),
                ApiModelProperty(rawName: "optional", propertyName: "optional", dataType: .binary).optional,
                ApiModelProperty(rawName: "list", propertyName: "list", dataType: blobs),
                ApiModelProperty(rawName: "map", propertyName: "map", dataType: .keyedByString(.binary)),
                ApiModelProperty(rawName: "nullable_map", propertyName: "nullableMap", dataType: .keyedByString(.binary, isOptional: true)),
                ApiModelProperty(rawName: "lists", propertyName: "lists", dataType: .keyedByString(blobs)).optional,
                ApiModelProperty(rawName: "patch", propertyName: "patch", dataType: ApiTypeSchema.binary.asPatchable),
                ApiModelProperty(rawName: "patch_list", propertyName: "patchList", dataType: blobs.asPatchable),
                ApiModelProperty(rawName: "localized", propertyName: "localized", dataType: localizedBinary)
            ],
        )
        let payload = ApiTypeSchema.dynamicObject(
            typeName: "BinaryPayload",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "data",
            objectTypes: [("one", "one", .binary), ("many", "many", blobs)],
            supportGarbage: false,
            extraProperties: [ApiModelProperty(rawName: "previews", propertyName: "previews", dataType: blobs)],
        )
        let side = ApiTypeSchema.intEnum(typeName: "Side", values: [(name: nil, rawValue: -1), (name: nil, rawValue: 1)])
        let members = ApiTypeSchema.object(
            typeName: "Members",
            properties: [
                .stringEnum("role", typeName: "Role", values: [(name: "companion", rawName: "companion"), (name: "serializer", rawName: "serializer")]),
                ApiModelProperty(rawName: "first", propertyName: "first", dataType: side),
                ApiModelProperty(rawName: "second", propertyName: "second", dataType: side)
            ],
        )
        let label = ApiTypeSchema.object(typeName: "Label", properties: [.int32("id")], protocols: ["Identifiable"])
        let tag = ApiTypeSchema.dynamicObject(
            typeName: "Tag",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "value",
            objectTypes: [("companion", "companion", label.asRef), ("serializer", "serializer", label.asRef)],
            extraProperties: [.string("id")],
        )
        // Variants named like their payload, like that of another variant, and like a Kotlin type.
        let round = ApiTypeSchema.object(typeName: "Circle", properties: [.double("radius")])
        let square = ApiTypeSchema.object(typeName: "Square", properties: [.double("side")])
        func figure(_ typeName: String, supportGarbage: Bool) -> ApiTypeSchema {
            .dynamicObject(
                typeName: typeName,
                objectTypePropertyName: "kind",
                objectDataPropertyName: "value",
                objectTypes: [
                    ("Circle", "circle", round.asRef),
                    ("Box", "box", square.asRef),
                    ("Square", "square", .array(round.asRef)),
                    ("string", "string", .string())
                ],
                supportGarbage: supportGarbage,
            )
        }
        let openFigure = figure("OpenFigure", supportGarbage: true)
        let closedFigure = figure("ClosedFigure", supportGarbage: false)
        func echo(_ name: String, _ path: String, _ type: ApiTypeSchema) -> ApiOperation {
            .post(name: name, path: .relative("/wire/bodies/\(path)"), security: .unsecured, request: type, response: type, acceptableStatuses: [200])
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
                echo("binaryLists", "binary/lists", .keyedByString(blobs)),
                echo("binaryLocalized", "binary/localized", localizedBinary),
                echo("binaries", "binaries", binaries.asRef),
                echo("binaryPayload", "binary-payload", payload.asRef),
                echo("values", "values", object.asRef),
                echo("shape", "shape", shape.asRef),
                echo("names", "names", names.asRef),
                echo("presence", "presence", presence.asRef),
                echo("namedShape", "named-shape", namedShape.asRef),
                echo("members", "members", members.asRef),
                echo("tag", "tag", tag.asRef),
                echo("openFigure", "open-figure", openFigure.asRef),
                echo("closedFigure", "closed-figure", closedFigure.asRef)
            ],
            references: [level, object, circle, shape, names, namedShape, binaries, payload, presence, members, label, tag, round, square, openFigure, closedFigure],
        )
    }()

    /// Unsigned integers in every location, and text in the path of an operation and of a message channel.
    static let wireParameters: ApiService = {
        let choice = ApiTypeSchema.stringEnum(typeName: "Choice", values: [(name: "slashed", rawName: "a/b\\c")], supportGarbage: false)
        let unsigned: [(name: String, type: ApiParameter.DataType)] = [
            ("uint", .uint()), ("uint_list", .uintArray()),
            ("uint16", .uint16()), ("uint16_list", .uint16Array()),
            ("uint32", .uint32()), ("uint32_list", .uint32Array()),
            ("uint64", .uint64()), ("uint64_list", .uint64Array())
        ]
        // Local variables of the generated clients have these names. Each operation has them in two locations, side by side.
        let locations: [(name: String, parameter: (String) -> ApiParameter)] = [
            ("path", { .path($0, .string()) }),
            ("query", { .query($0, .string()) }),
            ("optional_query", { .query($0, .stringArray()).optional }),
            ("header", { .header("X-\($0)", .string(), propertyName: $0) }),
            ("optional_header", { .header("X-\($0)", .string(), propertyName: $0).optional }),
            ("cookie", { .cookie($0, .string()) }),
            ("optional_cookie", { .cookie($0, .string()).optional })
        ]
        let localNames = locations.indices.map { index in
            let (values, cookies) = (locations[index], locations[(index + 1) % locations.count])
            let placeholder = values.name == "path" ? "/{values}" : cookies.name == "path" ? "/{cookies}" : ""
            return ApiOperation.get(
                name: "values_in_\(values.name)",
                path: .relative("/wire/parameters/values_in_\(values.name)\(placeholder)"),
                security: .unsecured,
                parameters: [values.parameter("values"), cookies.parameter("cookies")],
                response: .string(),
            )
        }
        return ApiService(
            name: "Parameters",
            operations: localNames + unsigned.map { value in
                .get(
                    name: value.name,
                    path: .relative("/wire/parameters/\(value.name)/{in_path}"),
                    security: .unsecured,
                    parameters: [
                        .path("in_path", value.type),
                        .query("in_query", value.type),
                        .header("X-In-Header", value.type),
                        .cookie("in_cookie", value.type)
                    ],
                    response: .string(),
                )
            } + [
                .get(
                    name: "defaults",
                    path: .relative("/wire/parameters/defaults"),
                    security: .unsecured,
                    parameters: [
                        .query("optional", .uint()).optional,
                        .query("optional_list", .uint64Array()).optional,
                        .query("defaulted", .uint32(4_000_000_000)),
                        .query("defaulted_list", .uint64Array([1, .max])),
                        .query("defaulted_int", .int(5_000_000_000)),
                        .query("defaulted_ints", .intArray([.min, .max]))
                    ],
                    response: .string(),
                ),
                .get(
                    name: "text",
                    path: .relative("/wire/parameters/text/{text}"),
                    security: .unsecured,
                    parameters: [.path("text", .string())],
                    response: .string(),
                ),
                .get(
                    name: "choice",
                    path: .relative("/wire/parameters/choice/{choice}"),
                    security: .unsecured,
                    parameters: [.path("choice", .stringEnumValue(type: choice.asRef))],
                    response: .string(),
                ),
                .webSocket(
                    name: "channel",
                    path: .relative("/wire/parameters/text/{text}/channel/{ids}"),
                    security: .unsecured,
                    parameters: [.path("text", .string()), .path("ids", .uintArray())],
                    clientMessages: [ApiChannelMessage("leave")],
                    serverMessages: [ApiChannelMessage("text", .string())],
                )
            ],
            references: [choice],
        )
    }()

    /// Values whose JSON the Kotlin targets do not leave to kotlinx.serialization, in stream events and channel messages.
    static let wireStreams: ApiService = {
        let values: [(name: String, type: ApiTypeSchema)] = [
            ("bytes", .binary),
            ("bytes_list", .array(.binary)),
            ("bytes_map", .keyedByString(.binary)),
            ("hour", .time),
            ("number", .int()),
            ("fields", presence.asRef),
            ("companion", .string())
        ]
        return ApiService(
            name: "Streams",
            operations: [
                .get(
                    name: "events",
                    path: .relative("/wire/streams/events"),
                    security: .unsecured,
                    events: .eventStream(events: values.map { ApiStreamEvent($0.name, $0.type) }),
                ),
                .webSocket(
                    name: "channel",
                    path: .relative("/wire/streams/channel"),
                    security: .unsecured,
                    clientMessages: values.map { ApiChannelMessage($0.name, $0.type) },
                    serverMessages: values.map { ApiChannelMessage($0.name, $0.type) },
                )
            ],
        )
    }()
}
