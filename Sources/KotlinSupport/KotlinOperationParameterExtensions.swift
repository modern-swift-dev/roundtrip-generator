import Foundation
import GeneratorBuilder
import GeneratorModels

package extension ApiParameter.DataType {
    // swiftlint:disable:next cyclomatic_complexity
    func kotlinOperationTypeDeclaration(mappings: [KotlinTypeMapping]) -> String {
        switch self {
            case .bool:
                "Boolean"
            case .boolArray:
                "List<Boolean>"
            case .string:
                "String"
            case .stringArray:
                "List<String>"
            case .int16:
                "Short"
            case .int16Array:
                "List<Short>"
            case .int32:
                "Int"
            case .int32Array:
                "List<Int>"
            case .int,
                 .int64:
                "Long"
            case .intArray,
                 .int64Array:
                "List<Long>"
            case .uint:
                "UInt"
            case .uintArray:
                "List<UInt>"
            case .uint16:
                "UShort"
            case .uint16Array:
                "List<UShort>"
            case .uint32:
                "UInt"
            case .uint32Array:
                "List<UInt>"
            case .uint64:
                "ULong"
            case .uint64Array:
                "List<ULong>"
            case let .stringEnumValue(type, _):
                type.kotlinTypeDeclaration(mappings: mappings)
            case let .stringEnumArray(type, _):
                "List<\(type.kotlinTypeDeclaration(mappings: mappings))>"
            case let .intEnumValue(type, _):
                type.kotlinTypeDeclaration(mappings: mappings)
            case let .intEnumArray(type, _):
                "List<\(type.kotlinTypeDeclaration(mappings: mappings))>"
            case .dateTime:
                "Instant"
            case .date:
                "LocalDate"
            case .time:
                "LocalTime"
        }
    }

    func kotlinOperationDefaultValue(mappings: [KotlinTypeMapping]) -> String? {
        switch self {
            case let .bool(value):
                value.map { $0 ? "true" : "false" }
            case let .boolArray(value):
                value.map { kotlinListLiteral($0.map { $0 ? "true" : "false" }) }
            case let .string(value):
                value?.kotlinStringLiteral
            case let .stringArray(value):
                value.map { kotlinListLiteral($0.map(\.kotlinStringLiteral)) }
            case let .stringEnumValue(type, value):
                value.map { "\(type.kotlinTypeDeclaration(mappings: mappings)).fromValue(\($0.kotlinStringLiteral))" }
            case let .stringEnumArray(type, values):
                values.map { kotlinListLiteral($0.map { "\(type.kotlinTypeDeclaration(mappings: mappings)).fromValue(\($0.kotlinStringLiteral))" }) }
            case let .intEnumValue(type, value):
                value.map { "\(type.kotlinTypeDeclaration(mappings: mappings)).fromValue(\($0.kotlinLongLiteral))" }
            case let .intEnumArray(type, values):
                values.map { kotlinListLiteral($0.map { "\(type.kotlinTypeDeclaration(mappings: mappings)).fromValue(\($0.kotlinLongLiteral))" }) }
            case .dateTime,
                 .date,
                 .time:
                nil
            case .int,
                 .intArray,
                 .int16,
                 .int16Array,
                 .int32,
                 .int32Array,
                 .int64,
                 .int64Array,
                 .uint,
                 .uintArray,
                 .uint16,
                 .uint16Array,
                 .uint32,
                 .uint32Array,
                 .uint64,
                 .uint64Array:
                kotlinOperationIntegerDefaultValue
        }
    }

    private var kotlinOperationIntegerDefaultValue: String? {
        switch self {
            case let .int(value):
                value.map(\.kotlinLongLiteral)
            case let .intArray(value):
                value.map { kotlinListLiteral($0.map(\.kotlinLongLiteral)) }
            case let .int16(value):
                value.map { "\($0)" }
            case let .int16Array(value):
                value.map { kotlinListLiteral($0.map { "\($0)" }) }
            case let .int32(value):
                value.map { "\($0)" }
            case let .int32Array(value):
                value.map { kotlinListLiteral($0.map { "\($0)" }) }
            case let .int64(value):
                value.map(\.kotlinLongLiteral)
            case let .int64Array(value):
                value.map { kotlinListLiteral($0.map(\.kotlinLongLiteral)) }
            case let .uint(value):
                value.map { "\($0)u" }
            case let .uintArray(value):
                value.map { kotlinListLiteral($0.map { "\($0)u" }) }
            case let .uint16(value):
                value.map { "\($0)u" }
            case let .uint16Array(value):
                value.map { kotlinListLiteral($0.map { "\($0)u" }) }
            case let .uint32(value):
                value.map { "\($0)u" }
            case let .uint32Array(value):
                value.map { kotlinListLiteral($0.map { "\($0)u" }) }
            case let .uint64(value):
                value.map { "\($0)uL" }
            case let .uint64Array(value):
                value.map { kotlinListLiteral($0.map { "\($0)uL" }) }
            default:
                nil
        }
    }

    func kotlinOperationImports(mappings: [KotlinTypeMapping]) -> Set<String> {
        switch self {
            case let .stringEnumValue(type, _),
                 let .stringEnumArray(type, _),
                 let .intEnumValue(type, _),
                 let .intEnumArray(type, _):
                type.kotlinTypeImports(mappings: mappings)
            case .dateTime:
                ["kotlin.time.Instant"]
            case .date:
                ["kotlinx.datetime.LocalDate"]
            case .time:
                ["kotlinx.datetime.LocalTime"]
            default:
                []
        }
    }

    func kotlinOperationFormValueExpression(_ expression: String) -> String {
        switch self {
            case .stringEnumValue,
                 .intEnumValue:
                "\(expression).rawValue.toApiFormValue()"
            case .stringEnumArray,
                 .intEnumArray:
                "\(expression).joinToString(\",\") { it.rawValue.toApiFormValue() }"
            default:
                "\(expression).toApiFormValue()"
        }
    }

    func kotlinOperationPathSegmentExpression(_ expression: String) -> String {
        switch self {
            case .stringEnumValue,
                 .intEnumValue:
                "\(expression).rawValue.toApiPathSegment()"
            default:
                "\(expression).toApiPathSegment()"
        }
    }
}

package extension BinaryInteger {
    /// The value as a Kotlin `Long`. Kotlin has no literal for the smallest one.
    var kotlinLongLiteral: String {
        self == Int64.min ? "Long.MIN_VALUE" : "\(self)L"
    }
}

private func kotlinListLiteral(_ values: [String]) -> String {
    let singleLine = "listOf(\(values.joined(separator: ", ")))"
    guard singleLine.withoutKotlinNameMarks.count > 80 else {
        return singleLine
    }

    return Block {
        "listOf("
        Indentation {
            NodeList(values.map { "\($0)," as any Node })
        }
        ")"
    }
    .toString()
}
