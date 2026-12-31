import Foundation
import GeneratorBuilder

/// A validation rule on the wire value of an ``ApiModelProperty``.
public enum ApiModelPropertyConstraint: Sendable {
    /// The value on the wire must equal this Boolean. Every server refuses a request body with the
    /// other value, and the OpenAPI document declares it.
    case booleanLiteral(Bool)
}

/// Whether a property may be left out of the JSON, and whether it may be `null`.
public enum ApiModelPropertyPresence: Sendable, Hashable {
    /// The property must be present.
    case required
    /// The property may be omitted or `null`.
    case optionalNullable
    /// The property may be omitted, but an explicit `null` is invalid.
    case optionalNonNullable
}

/// One property of an object data type, with its wire name, generated name and type.
///
/// The static helpers such as ``string(_:propertyName:initialValue:required:equatable:hashable:)`` derive
/// ``propertyName`` from the wire name.
public struct ApiModelProperty: Sendable {
    /// The raw name, for the coding key
    public var rawName: String

    /// The property name, camelized for the code
    public var propertyName: String

    /// The data type
    public var dataType: ApiTypeSchema

    /// Whether the wire property is required, omittable, and/or nullable.
    public var presence: ApiModelPropertyPresence = .required

    /// Whether ``presence`` is ``ApiModelPropertyPresence/required``.
    ///
    /// Setting `false` makes the property ``ApiModelPropertyPresence/optionalNullable``.
    public var required: Bool {
        get { presence == .required }
        set { presence = newValue ? .required : .optionalNullable }
    }

    /// Is the property part of the equatable protocol
    public var equatable: Bool = false

    /// Is the property part of the hashable protocol
    public var hashable: Bool = false

    /// Published as Field
    public var publishedAsField: Bool = true

    /// Optional wire-level validation that does not alter the generated client property type.
    public var constraint: ApiModelPropertyConstraint?

    /// Whether the property identifies a resource, whatever its name is.
    package var isIdentifier: Bool = false

    /// Whether a patch may set the value to `null`. An omittable property never is, nor is a required one with a fixed value.
    package var patchAcceptsNull: Bool {
        switch presence {
            case .required: constraint == nil
            case .optionalNullable: true
            case .optionalNonNullable: false
        }
    }

    /// Creates a property. Both names are used as given.
    ///
    /// - Parameters:
    ///   - rawName: The name in the JSON payload.
    ///   - propertyName: The name in generated code.
    ///   - dataType: The type of the value.
    ///   - required: `false` makes the property optional and nullable. Use ``omittable`` to reject `null`.
    ///   - equatable: Whether the property takes part in the generated `Equatable` conformance.
    ///   - hashable: Whether the property takes part in the generated `Hashable` conformance.
    ///   - publishedAsField: Whether generated models declare the property. See ``unpublished``.
    ///   - constraint: An extra rule on the wire value.
    public init(
        rawName: String,
        propertyName: String,
        dataType: ApiTypeSchema,
        required: Bool = true,
        equatable: Bool = false,
        hashable: Bool = false,
        publishedAsField: Bool = true,
        constraint: ApiModelPropertyConstraint? = nil,
    ) {
        self.rawName = rawName
        self.propertyName = propertyName
        self.dataType = dataType
        presence = required ? .required : .optionalNullable
        self.equatable = equatable
        self.hashable = hashable
        self.publishedAsField = publishedAsField
        self.constraint = constraint
    }
}

// MARK: - Comparable

extension ApiModelProperty: Comparable {
    /// Orders properties by wire name.
    public static func < (lhs: ApiModelProperty, rhs: ApiModelProperty) -> Bool {
        lhs.rawName < rhs.rawName
    }

    /// Returns `true` when the wire names match. The data type and every other field are ignored.
    public static func == (lhs: ApiModelProperty, rhs: ApiModelProperty) -> Bool {
        lhs.rawName == rhs.rawName
    }
}

// MARK: - Utilities for Fields

public extension ApiModelProperty {
    /// Return an unpublished version of this property.
    var unpublished: ApiModelProperty {
        var copy = self
        copy.publishedAsField = false
        return copy
    }
}

// MARK: - Utilities for optionals

public extension ApiModelProperty {
    /// Return an optional version of this property
    var optional: ApiModelProperty {
        var copy = self
        copy.presence = .optionalNullable
        return copy
    }

    /// Return a property that may be omitted but rejects explicit `null`.
    var omittable: ApiModelProperty {
        var copy = self
        copy.presence = .optionalNonNullable
        return copy
    }

    /// Return a mandatory version of this property
    var mandatory: ApiModelProperty {
        var copy = self
        copy.presence = .required
        return copy
    }
}

// MARK: - Sugar Syntax

public extension ApiModelProperty {
    private static func make(
        _ named: String,
        propertyName: String?,
        dataType: ApiTypeSchema,
        required: Bool = true,
        equatable: Bool = false,
        hashable: Bool = false,
        constraint: ApiModelPropertyConstraint? = nil,
    ) -> ApiModelProperty {
        .init(
            rawName: named,
            propertyName: (propertyName ?? named).swiftPropertyName,
            dataType: dataType,
            required: required,
            equatable: equatable,
            hashable: hashable,
            constraint: constraint,
        )
    }

    /// Creates a Boolean property whose value on the wire is fixed to `value`.
    ///
    /// The property's initial value is `value` and its ``constraint`` is
    /// ``ApiModelPropertyConstraint/booleanLiteral(_:)``.
    ///
    /// - Parameters:
    ///   - named: The name in the JSON payload.
    ///   - propertyName: The name in generated code. Defaults to `named`.
    ///   - value: The only accepted value.
    ///   - required: `false` makes the property optional and nullable.
    static func boolLiteral(
        _ named: String,
        propertyName: String? = nil,
        value: Bool,
        required: Bool = true,
    ) -> ApiModelProperty {
        make(
            named,
            propertyName: propertyName,
            dataType: .bool(value),
            required: required,
            constraint: .booleanLiteral(value),
        )
    }

    /// Create a `Foundation.UUID` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func uuid(_ named: String, propertyName: String? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .uuid, required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.String` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter initialValue: The initial value of the property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func string(_ named: String, propertyName: String? = nil, initialValue: String? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .string(initialValue), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `URL` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter initialValue: The initial value of the property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func url(_ named: String, propertyName: String? = nil, initialValue: URL? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .url(initialValue), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.Int` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter initialValue: The initial value of the property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func int(_ named: String, propertyName: String? = nil, initialValue: Int? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .int(initialValue), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.Int32` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter initialValue: The initial value of the property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func int32(_ named: String, propertyName: String? = nil, initialValue: Int32? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .int32(initialValue), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.Int64` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter initialValue: The initial value of the property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func int64(_ named: String, propertyName: String? = nil, initialValue: Int64? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .int64(initialValue), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.Int16` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter initialValue: The initial value of the property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func int16(_ named: String, propertyName: String? = nil, initialValue: Int16? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .int16(initialValue), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.Int8` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter initialValue: The initial value of the property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func int8(_ named: String, propertyName: String? = nil, initialValue: Int8? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .int8(initialValue), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.UInt` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter initialValue: The initial value of the property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func uint(_ named: String, propertyName: String? = nil, initialValue: UInt? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .uint(initialValue), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.UInt32` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter initialValue: The initial value of the property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func uint32(_ named: String, propertyName: String? = nil, initialValue: UInt32? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .uint32(initialValue), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.UInt64` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter initialValue: The initial value of the property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func uint64(_ named: String, propertyName: String? = nil, initialValue: UInt64? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .uint64(initialValue), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.UInt16` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter initialValue: The initial value of the property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func uint16(_ named: String, propertyName: String? = nil, initialValue: UInt16? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .uint16(initialValue), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.UInt8` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter initialValue: The initial value of the property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func uint8(_ named: String, propertyName: String? = nil, initialValue: UInt8? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .uint8(initialValue), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a ``ApiTypeSchema`` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter dataType: The ``ApiTypeSchema``
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func object(_ named: String, propertyName: String? = nil, of dataType: ApiTypeSchema, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: dataType, required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a ``ApiTypeSchema`` reference
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter dataType: The ``ApiTypeSchema``
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func ref(_ named: String, propertyName: String? = nil, of dataType: ApiTypeSchema, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: dataType.asRef, required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.Bool` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter initialValue: The initial value of the property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func bool(_ named: String, propertyName: String? = nil, initialValue: Bool = false, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .bool(initialValue), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.Double` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter initialValue: The initial value of the property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func double(_ named: String, propertyName: String? = nil, initialValue: Double? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .double(initialValue), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.Date` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter initialValue: The initial value of the property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func date(_ named: String, propertyName: String? = nil, initialValue: Date? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .date(initialValue), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `TimelessDate` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func timelessDate(_ named: String, propertyName: String? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .timelessDate, required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Time` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func time(_ named: String, propertyName: String? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .time, required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.Binary` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter required: Boolean that dictates if this property is required or optional
    static func binary(_ named: String, propertyName: String? = nil, required: Bool = true) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .binary, required: required)
    }

    /// Create a `Swift.Array` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter type: The ``ApiTypeSchema`` of the array elements
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func array(_ named: String, propertyName: String? = nil, of type: ApiTypeSchema, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .array(type), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.Array` of ``ApiTypeSchema`` reference
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter type: The ``ApiTypeSchema`` of the array elements
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func arrayOfRef(_ named: String, propertyName: String? = nil, of type: ApiTypeSchema, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .array(type.asRef), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.Array<String>` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func arrayOfString(_ named: String, propertyName: String? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .array(.string()), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.Array<Int>` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func arrayOfInt(_ named: String, propertyName: String? = nil, required: Bool = true, equatable: Bool = false, hashable: Bool = false) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .array(.int()), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a `Swift.Dictionary<String:ApiTypeSchema>` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter valueType: ``ApiTypeSchema`` for the dictionary
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter valueOptional: Whether the dictionary's values are optional, as in `[String: String?]`. Defaults to `false`
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func keyedByString(
        _ named: String,
        propertyName: String? = nil,
        valueType: ApiTypeSchema = .string(),
        required: Bool = true,
        valueOptional: Bool = false,
        equatable: Bool = false,
        hashable: Bool = false,
    ) -> ApiModelProperty {
        make(named, propertyName: propertyName, dataType: .keyedByString(valueType, isOptional: valueOptional), required: required, equatable: equatable, hashable: hashable)
    }

    /// Create a String `Enum` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter typeName: The name of the enum
    /// - parameter values: The value of the enum
    /// - parameter initialValue: The initial value of the enum. Must match a value of the enum
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    /// - parameter supportGarbage: Decode values the enum does not declare to a `garbage` case instead of failing
    static func stringEnum(
        _ named: String,
        propertyName: String? = nil,
        typeName: String? = nil,
        values: [String],
        initialValue: String? = nil,
        required: Bool = true,
        equatable: Bool = false,
        hashable: Bool = false,
        supportGarbage: Bool = true,
    ) -> ApiModelProperty {
        make(
            named,
            propertyName: propertyName,
            dataType: .stringEnum(
                typeName: (typeName ?? named).capitalCased,
                values: values.map { (name: $0, rawName: $0) },
                initialValue: initialValue,
                supportGarbage: supportGarbage,
            ),
            required: required,
            equatable: equatable,
            hashable: hashable,
        )
    }

    /// Create a String `Enum` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter typeName: The name of the enum
    /// - parameter values: The values of the enum
    /// - parameter initialValue: The initial value of the enum. Must match a value of the enum
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    /// - parameter supportGarbage: Decode values the enum does not declare to a `garbage` case instead of failing
    static func stringEnum(
        _ named: String,
        propertyName: String? = nil,
        typeName: String? = nil,
        values: [(name: String, rawName: String)],
        initialValue: String? = nil,
        required: Bool = true,
        equatable: Bool = false,
        hashable: Bool = false,
        supportGarbage: Bool = true,
    ) -> ApiModelProperty {
        make(
            named,
            propertyName: propertyName,
            dataType: .stringEnum(
                typeName: (typeName ?? named).capitalCased,
                values: values,
                initialValue: initialValue,
                supportGarbage: supportGarbage,
            ),
            required: required,
            equatable: equatable,
            hashable: hashable,
        )
    }

    /// Create a Int `Enum` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter typeName: The name of the enum
    /// - parameter values: The values of the enum
    /// - parameter initialValue: The initial value of the enum. Must match a value of the enum
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func intEnum(
        _ named: String,
        propertyName: String? = nil,
        typeName: String? = nil,
        values: [Int],
        initialValue: Int? = nil,
        required: Bool = true,
        equatable: Bool = false,
        hashable: Bool = false,
    ) -> ApiModelProperty {
        make(
            named,
            propertyName: propertyName,
            dataType: .intEnum(typeName: (typeName ?? named).capitalCased, values: values.map { (nil, $0) }, initialValue: initialValue),
            required: required,
            equatable: equatable,
            hashable: hashable,
        )
    }

    /// Create a Int `Enum` property
    /// - parameter named: The `raw` name of the property
    /// - parameter propertyName: A swift-friendly name for property
    /// - parameter typeName: The name of the enum
    /// - parameter values: The values of the enum
    /// - parameter initialValue: The initial value of the enum. Must match a value of the enum
    /// - parameter required: Boolean that dictates if this property is required or optional
    /// - parameter equatable: Boolean that dictates if this property is part of the `Equatable` protocol
    /// - parameter hashable: Boolean that dictates if this property is part of the `Hashable` protocol
    static func intEnum(
        _ named: String,
        propertyName: String? = nil,
        typeName: String? = nil,
        values: [(name: String, rawValue: Int)],
        initialValue: Int? = nil,
        required: Bool = true,
        equatable: Bool = false,
        hashable: Bool = false,
    ) -> ApiModelProperty {
        make(
            named,
            propertyName: propertyName,
            dataType: .intEnum(typeName: (typeName ?? named).capitalCased, values: values, initialValue: initialValue),
            required: required,
            equatable: equatable,
            hashable: hashable,
        )
    }
}
