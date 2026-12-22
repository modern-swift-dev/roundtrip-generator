public struct KotlinTypeMapping: Sendable, Equatable {
    public let apiTypeName: String
    public let kotlinType: String
    public let imports: [String]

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
    func mapping(for apiTypeName: String) -> KotlinTypeMapping? {
        first { $0.apiTypeName == apiTypeName }
    }
}
