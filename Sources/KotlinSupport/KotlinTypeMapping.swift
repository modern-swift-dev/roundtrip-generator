public struct KotlinTypeMapping: Sendable, Equatable {
    public let apiTypeName: String
    public let kotlinType: String
    public let imports: [String]
    /// Whether the mapping leaves models alone, because the contract declares one with this name.
    fileprivate(set) var isOnlyForGenericTypes = false

    public init(apiTypeName: String, kotlinType: String, imports: [String] = []) {
        self.apiTypeName = apiTypeName
        self.kotlinType = kotlinType
        self.imports = imports
    }

    public static let defaultMappings: [KotlinTypeMapping] = [
        .init(apiTypeName: "DateInterval", kotlinType: "DateInterval"),
        .init(apiTypeName: "LocalizedData", kotlinType: "LocalizedData"),
        .init(apiTypeName: "PagedResults", kotlinType: "PagedResults"),
        .init(apiTypeName: "PatchableValue", kotlinType: "PatchableValue")
    ]
}

package extension [KotlinTypeMapping] {
    /// The mappings for a contract with these models. The runtime's generic types never replace a model.
    func applied(toModelsNamed modelNames: Set<String>) -> Self {
        map { mapping in
            var mapping = mapping
            mapping.isOnlyForGenericTypes = modelNames.contains(mapping.apiTypeName) && KotlinTypeMapping.defaultMappings.contains(mapping)
            return mapping
        }
    }

    /// The names of the models that other types replace.
    var replacedModelNames: Set<String> {
        Set(filter { !$0.isOnlyForGenericTypes }.map(\.apiTypeName))
    }

    /// The mapping of a model or of a type that the contract only names.
    func mapping(for apiTypeName: String) -> KotlinTypeMapping? {
        first { $0.apiTypeName == apiTypeName && !$0.isOnlyForGenericTypes }
    }

    /// The mapping of a type with generic arguments, such as `PagedResults<User>`.
    func mapping(forGeneric apiTypeName: String) -> KotlinTypeMapping? {
        first { $0.apiTypeName == apiTypeName }
    }
}
