import Foundation

/// A group of ``ApiService`` values that generators name and organize together.
public struct ApiModule: Sendable {
    /// The name of the module
    ///
    /// > The `name` is used to generate the directory structure, and prefix the api definitions generated code (ensuring uniqueness).
    public let name: String

    /// The API definitions generated in this module.
    ///
    /// > Definitions are generally mapped closely to their back-end service equivalents.
    public let definitions: [ApiService]

    /// Data types available to every definition in this module.
    ///
    /// > Module references are generated for this module and are not available to other modules unless also declared there.
    public var references: [ApiTypeSchema] = []

    /// Whether the OpenAPI target leaves this module, its operations and the data types it declares out.
    /// Server and client targets generate it as usual. Set with ``internal()``.
    public private(set) var isInternal = false

    /// Creates a module.
    ///
    /// - Parameters:
    ///   - name: The module name, used in directory and type names.
    ///   - definitions: The services of the module.
    ///   - references: Data types shared by the module's services.
    public init(name: String, definitions: [ApiService], references: [ApiTypeSchema] = []) {
        self.name = name
        self.definitions = definitions
        self.references = references
    }

    init(name: String, definitions: [ApiService], references: [ApiTypeSchema], isInternal: Bool) {
        self.init(name: name, definitions: definitions, references: references)
        self.isInternal = isInternal
    }
}

extension ApiModule {
    /// The data types this module declares, for itself and for its definitions.
    var declaredTypes: [ApiTypeSchema] {
        references + definitions.flatMap(\.referencedTypes)
    }
}

public extension ApiModule {
    /// Leaves this module out of the OpenAPI document, keeping it in every server and client target.
    ///
    /// Every operation of the module becomes ``ApiOperation/internal()``. A public operation must not refer to a data type the module declares.
    func `internal`() -> ApiModule {
        ApiModule(
            name: name,
            definitions: definitions.map { definition in
                ApiService(name: definition.name, operations: definition.operations.map { $0.internal() }, references: definition.referencedTypes)
            },
            references: references,
            isInternal: true,
        )
    }
}
