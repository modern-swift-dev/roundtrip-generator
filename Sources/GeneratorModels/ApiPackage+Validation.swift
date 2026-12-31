import Foundation
import GeneratorBuilder

public extension ApiPackage {
    /// Validates the rules that hold whatever the target: every generator calls it first, then checks only the names it generates.
    /// Referenced modules belong to another package, which validates them. A contract with API majors is validated as
    /// ``allMajors(pathPrefix:)`` returns it, so errors name modules such as `V1Catalog`.
    ///
    /// - parameter mappedTypeNames: The models that a target's options replace with other types. They need no declaration.
    func validateContract(mappedTypeNames: Set<String> = []) throws {
        guard majors.isEmpty else {
            return try allMajors().validateContract(mappedTypeNames: mappedTypeNames)
        }
        try validateEventStreams()
        try validateMessageChannels()

        let names = modules.flatMap { module in
            module.definitions.flatMap { definition in
                definition.operations.map { "\(module.name).\(definition.name).\($0.name)" }
            }
        }
        if let name = names.firstDuplicate(by: \.self) {
            throw ApiValidationError.failed("Operation \(name) is declared more than once")
        }

        let operations = modules.flatMap(\.definitions).flatMap(\.operations)
        let catalog = ApiDeclarationCatalog(declarationsByID)
        try validateReferences(catalog: catalog, mappedTypeNames: mappedTypeNames)

        var validator = ApiDataTypeValidator()
        for dataType in references + commonReferences + modules.flatMap(\.declaredTypes) + operations.flatMap(\.rootDataTypes) {
            try validator.validate(dataType)
        }

        for operation in operations {
            try operation.validateParameters(catalog: catalog)
            try operation.validateRequest()
            try operation.validateResponse()
            try operation.validateStatuses()
            try operation.validateMultipartParts()
            try operation.validatePath()
        }
        try validateRoutes()
    }
}

extension ApiPackage {
    var operationsIncludingReferencedModules: [ApiOperation] {
        (referencedModules + modules).flatMap(\.definitions).flatMap(\.operations)
    }
}

extension Array where Element: Hashable {
    func firstDuplicate(by key: (Element) -> some Hashable) -> Element? {
        var seen: Set<AnyHashable> = []
        return first { !seen.insert(AnyHashable(key($0))).inserted }
    }
}

extension String {
    /// The name with case and punctuation removed, so names that targets would generate identically compare equal.
    var namingKey: String {
        String(lowercased().filter { $0.isLetter || $0.isNumber })
    }

    /// Whether the text is a `token` of RFC 9110, as header names must be.
    var isHTTPHeaderName: Bool {
        !isEmpty && unicodeScalars.allSatisfy { scalar in
            switch scalar {
                case "a" ... "z",
                     "A" ... "Z",
                     "0" ... "9": true
                default: "!#$%&'*+-.^_`|~".unicodeScalars.contains(scalar)
            }
        }
    }
}

// MARK: References

private extension ApiPackage {
    func validateReferences(catalog: ApiDeclarationCatalog, mappedTypeNames: Set<String>) throws {
        let validator = ApiReferenceValidator(package: self, catalog: catalog, mappedTypeNames: mappedTypeNames)
        for type in references {
            try validator.validate(type, in: "Package \(name)")
        }
        for module in modules {
            for type in module.references {
                try validator.validate(type, in: "Module \(module.name)")
            }
            for service in module.definitions {
                for type in service.referencedTypes {
                    try validator.validate(type, in: "ApiService \(module.name).\(service.name)")
                }
                for operation in service.operations {
                    for type in operation.rootDataTypes {
                        try validator.validate(type, in: "Operation \(module.name).\(service.name).\(operation.name)")
                    }
                }
            }
        }
    }
}

private extension ApiPackage {
    /// The places that declare a type with this name, in words for an error.
    func declarers(ofTypesNamed name: String) -> [String] {
        var owners = [(owner: "Package \(self.name)", types: references), (owner: "commonReferences", types: commonReferences)]
        for module in modules + referencedModules {
            owners.append((owner: "Module \(module.name)", types: module.references))
            for service in module.definitions {
                owners.append((owner: "ApiService \(module.name).\(service.name)", types: service.referencedTypes))
                for operation in service.operations {
                    owners.append((owner: "Operation \(module.name).\(service.name).\(operation.name)", types: operation.rootDataTypes))
                }
            }
        }
        return owners.flatMap { owner, types in
            types.flatMap { type in
                type.withInlineTypes.filter { $0.typeName == name }.map { found in
                    found.uuid == type.uuid ? owner : "\(owner) (in \(type.typeName ?? "a type"))"
                }
            }
        }
    }
}

/// Finds references to models that nothing declares, or that only have a name that several models have. A reference that is
/// not strict stands for a type of the application.
private struct ApiReferenceValidator {
    let package: ApiPackage
    let catalog: ApiDeclarationCatalog
    let mappedTypeNames: Set<String>

    /// - parameter user: What the type is written in, for the error.
    func validate(_ type: ApiTypeSchema, in user: String) throws {
        if let name = type.typeName, mappedTypeNames.contains(name) {
            return
        }
        switch type {
            case let .reference(typeName, strict, _, _, embedded):
                guard strict, catalog.declaration(of: type) == nil else {
                    return
                }
                let isNameDeclared = catalog.declares(name: typeName)
                if isNameDeclared, embedded == nil {
                    let declarers = package.declarers(ofTypesNamed: typeName).joined(separator: " and ")
                    throw ApiValidationError.failed(
                        "\(user): the reference \(typeName) is ambiguous, because several models have this name: \(declarers) declare one. Refer to the one you mean with .asRef, or with its uuid.",
                    )
                }
                let mismatch = isNameDeclared
                    ? " A type with this name is registered but has a different UUID; reuse the same ApiTypeSchema value when creating .asRef and registering it."
                    : ""
                throw ApiValidationError.failed(
                    "\(user): missing reference \(typeName). Register the type in ApiService.references, ApiModule.references, or ApiPackage.references; use ApiPackage.commonReferences for types supplied by another package, and .reference(typeName:strict:) with strict: false for types of the application.\(mismatch)",
                )
            case let .array(type),
                 let .keyedByString(type, _):
                try validate(type, in: user)
            case let .genericReference(_, types):
                for type in types {
                    try validate(type, in: user)
                }
            case let .object(typeName, properties, _, _, _, _):
                try validate(properties, of: "Model \(typeName)")
            case let .dynamicObject(typeName, _, _, _, objectTypes, _, _, _, extraProperties):
                for objectType in objectTypes {
                    try validate(objectType.objectType, in: "Dynamic object \(typeName), object type \(objectType.objectTypeName)")
                }
                try validate(extraProperties, of: "Dynamic object \(typeName)")
            default:
                break
        }
    }

    private func validate(_ properties: [ApiModelProperty], of model: String) throws {
        for property in properties where property.publishedAsField {
            try validate(property.dataType, in: "\(model), property \(property.propertyName)")
        }
    }
}

// MARK: Data types

/// The value every tolerant enum and dynamic object decodes unknown values to.
private let garbageRawName = "__garbage__"

private struct ApiDataTypeValidator {
    private var seen: Set<UUID> = []

    mutating func validate(_ dataType: ApiTypeSchema) throws {
        if let uuid = dataType.uuid, !seen.insert(uuid).inserted {
            return
        }
        switch dataType {
            case let .reference(_, _, _, _, resolved):
                if let resolved {
                    try validate(resolved)
                }
            case let .object(typeName, properties, _, _, _, _):
                try requireUnique(properties.map(\.propertyName), "Model \(typeName) declares property")
                try requireUnique(properties.map(\.rawName), "Model \(typeName) declares JSON property")
                try requireBooleans(properties, "Model \(typeName)")
                for property in properties {
                    try validate(property.dataType)
                }
            case let .array(type),
                 let .keyedByString(type, _):
                try validate(type)
            case let .genericReference(_, types):
                for type in types {
                    try validate(type)
                }
            case let .stringEnum(typeName, values, initialValue, _, supportGarbage):
                try requireNotEmpty(values, "Enum \(typeName) has no values")
                try requireUnique(values.map(\.name), "Enum \(typeName) declares case")
                try requireUnique(values.map(\.rawName), "Enum \(typeName) declares value")
                if supportGarbage {
                    try requireNoGarbage(names: values.map(\.name), rawNames: values.map(\.rawName), "Enum \(typeName)", kind: "case")
                }
                if let initialValue, !values.map(\.name).contains(initialValue) {
                    throw ApiValidationError.failed("Enum \(typeName) has no case for its initial value \(initialValue)")
                }
            case let .intEnum(typeName, values, initialValue, _):
                try requireNotEmpty(values, "Enum \(typeName) has no values")
                try requireUnique(values.compactMap(\.name), "Enum \(typeName) declares case")
                try requireUnique(values.map(\.rawValue), "Enum \(typeName) declares value")
                if let initialValue, !values.map(\.rawValue).contains(initialValue) {
                    throw ApiValidationError.failed("Enum \(typeName) has no case for its initial value \(initialValue)")
                }
            case let .double(value):
                if let value, !value.isFinite {
                    throw ApiValidationError.failed("Double initial value must be finite")
                }
            case .dynamicObject:
                try validateDynamicObject(dataType)
            default:
                break
        }
    }

    private mutating func validateDynamicObject(_ dataType: ApiTypeSchema) throws {
        guard case let .dynamicObject(typeName, typeProperty, dataProperty, alternateDataProperty, objectTypes, supportGarbage, _, _, extraProperties) = dataType else {
            return
        }
        let subject = "Dynamic object \(typeName)"
        try requireNotEmpty(objectTypes, "\(subject) has no object types")
        try requireUnique(objectTypes.map(\.objectTypeName), "\(subject) declares object type")
        try requireUnique(objectTypes.map(\.objectTypeRawName), "\(subject) declares object type value")
        if supportGarbage {
            try requireNoGarbage(names: objectTypes.map(\.objectTypeName), rawNames: objectTypes.map(\.objectTypeRawName), subject, kind: "variant")
        }
        try requireUnique(extraProperties.map(\.propertyName), "\(subject) declares extra property")

        try requireBooleans(extraProperties, subject)

        let isSelfEncoded = dataProperty == "__self__"
        // The data and its alternate can have one name, for example when the data has the alternate's default name.
        let dataNames = dataProperty == alternateDataProperty ? [dataProperty] : [dataProperty, alternateDataProperty]
        let reservedNames = isSelfEncoded ? [typeProperty] : [typeProperty] + dataNames
        let names = reservedNames + extraProperties.map(\.rawName)
        try requireUnique(names, "\(subject) declares JSON property")

        for objectType in objectTypes {
            if isSelfEncoded, let name = objectType.objectType.objectRawNames.first(where: names.contains) {
                throw ApiValidationError.failed("\(subject) encodes object type \(objectType.objectTypeName) in itself, but both declare JSON property \(name)")
            }
            try validate(objectType.objectType)
        }
        for property in extraProperties {
            try validate(property.dataType)
        }
    }

    private func requireNotEmpty(_ values: [some Any], _ message: String) throws {
        if values.isEmpty {
            throw ApiValidationError.failed(message)
        }
    }

    private func requireUnique(_ values: [some Hashable], _ subject: String) throws {
        if let value = values.firstDuplicate(by: \.self) {
            throw ApiValidationError.failed("\(subject) \(value) more than once")
        }
    }

    private func requireBooleans(_ properties: [ApiModelProperty], _ subject: String) throws {
        for property in properties {
            if case .booleanLiteral = property.constraint, !property.dataType.isBoolean {
                throw ApiValidationError.failed("\(subject) fixes property \(property.rawName) to a boolean, but it is not one")
            }
        }
    }

    /// Refuses the name and the value of the `garbage` case or variant that stands for unknown values.
    private func requireNoGarbage(names: [String], rawNames: [String], _ subject: String, kind: String) throws {
        if names.contains(where: { $0.capitalCased == "Garbage" }) {
            throw ApiValidationError.failed("\(subject) declares the reserved garbage \(kind); pass supportGarbage: false to declare it")
        }
        if rawNames.contains(garbageRawName) {
            throw ApiValidationError.failed("\(subject) declares the reserved \(garbageRawName) value; pass supportGarbage: false to declare it")
        }
    }
}

private extension ApiTypeSchema {
    /// Whether the type is a boolean, also in a patch model.
    var isBoolean: Bool {
        switch self {
            case .bool:
                true
            case let .genericReference("PatchableValue", types):
                types.allSatisfy(\.isBoolean)
            default:
                false
        }
    }

    /// The JSON property names of an object or a reference to one.
    var objectRawNames: [String] {
        switch self {
            case let .object(_, properties, _, _, _, _):
                properties.map(\.rawName)
            case let .reference(_, _, _, _, resolved):
                resolved?.objectRawNames ?? []
            default:
                []
        }
    }
}

// MARK: Operations

private extension ApiTypeSchema {
    /// The declaration of an enum, or nil when the contract does not declare it.
    func enumDeclaration(in catalog: ApiDeclarationCatalog) -> ApiTypeSchema? {
        guard case let .reference(_, _, _, _, embedded) = self else {
            return self
        }
        return catalog.declaration(of: self) ?? embedded?.enumDeclaration(in: catalog)
    }
}

extension ApiOperation {
    func fail(_ reason: String) -> ApiValidationError {
        .failed("Operation \(name) \(reason)")
    }
}

private extension ApiOperation {
    func validateParameters(catalog: ApiDeclarationCatalog) throws {
        let parameters = expandedParameters
        if let name = parameters.map(\.propertyName).firstDuplicate(by: \.self) {
            throw fail("declares parameter \(name) more than once")
        }
        for location in Set(parameters.map(\.location)) {
            let names = parameters.filter { $0.location == location }.map(\.rawName)
                + (location == .header && response.eventStream?.resumable == true ? ["Last-Event-ID"] : [])
            // HTTP header names are case-insensitive.
            if let name = names.firstDuplicate(by: { location == .header ? $0.lowercased() : $0 }) {
                throw fail("declares \(location.rawValue) parameter \(name) more than once")
            }
        }
        if parameters.contains(where: { $0.location == .cookie }),
           parameters.contains(where: { $0.location == .header && $0.rawName.caseInsensitiveCompare("Cookie") == .orderedSame }) {
            throw fail("cannot combine a Cookie header parameter with cookie parameters")
        }
        if let name = parameters.first(where: { $0.location == .header && !$0.rawName.isHTTPHeaderName })?.rawName {
            throw fail("has header parameter \"\(name)\", which is not a valid HTTP header name")
        }
        for parameter in parameters {
            try validateEnum(of: parameter, catalog: catalog)
        }
    }

    private func validateEnum(of parameter: ApiParameter, catalog: ApiDeclarationCatalog) throws {
        switch parameter.dataType {
            case .stringEnumArray where parameter.location == .path,
                 .intEnumArray where parameter.location == .path:
                throw fail("cannot use an enum array as path parameter \(parameter.rawName)")
            case let .stringEnumValue(type, value):
                try validateEnum(of: parameter, type: type.enumDeclaration(in: catalog), defaults: value.map { [$0] } ?? [], values: \.stringEnumRawNames)
            case let .stringEnumArray(type, values):
                try validateEnum(of: parameter, type: type.enumDeclaration(in: catalog), defaults: values ?? [], values: \.stringEnumRawNames)
            case let .intEnumValue(type, value):
                try validateEnum(of: parameter, type: type.enumDeclaration(in: catalog), defaults: value.map { [$0] } ?? [], values: \.intEnumRawValues)
            case let .intEnumArray(type, values):
                try validateEnum(of: parameter, type: type.enumDeclaration(in: catalog), defaults: values ?? [], values: \.intEnumRawValues)
            default:
                break
        }
    }

    /// `type` is `nil` for an external type, whose values only the application knows.
    private func validateEnum<Value: Hashable>(
        of parameter: ApiParameter,
        type: ApiTypeSchema?,
        defaults: [Value],
        values: (ApiTypeSchema) -> [Value]?,
    ) throws {
        guard let type else {
            return
        }
        guard let values = values(type) else {
            throw fail("has \(parameter.location.rawValue) parameter \(parameter.rawName) whose type is not the enum it declares")
        }
        if let value = defaults.first(where: { !values.contains($0) }) {
            throw fail("has \(parameter.location.rawValue) parameter \(parameter.rawName) whose default \(value) is not a value of its enum")
        }
    }

    func validateRequest() throws {
        if case .none = request {
            return
        }
        if case .json(nil) = request {
            return
        }
        if method == .get {
            throw fail("sends a request body with GET, which most HTTP clients refuse; use another method, such as POST")
        }
    }

    func validateResponse() throws {
        if case .json(nil) = response {
            throw fail("has a typed response without a data type")
        }
    }

    func validateStatuses() throws {
        if acceptableStatuses.isEmpty {
            throw fail("must have at least one acceptable status")
        }
        if let status = clientAcceptableStatuses.first(where: { !(100 ... 599).contains($0) }) {
            throw fail("has invalid acceptable status \(status)")
        }
        if let status = clientAcceptableStatuses.firstDuplicate(by: \.self) {
            throw fail("declares status \(status) more than once")
        }
        try validatePublicErrorStatuses()
        try validateSuccessResponses()
    }

    private func validatePublicErrorStatuses() throws {
        let statuses = publicErrors.map(\.status)
        if let status = statuses.first(where: { !(400 ... 599).contains($0) }) {
            throw fail("has public error status \(status), which is not between 400 and 599")
        }
        if let status = statuses.firstDuplicate(by: \.self) {
            throw fail("declares public error status \(status) more than once")
        }
        if let status = statuses.first(where: acceptableStatuses.contains) {
            throw fail("declares status \(status) as both an acceptable status and a public error")
        }
    }

    private func validateSuccessResponses() throws {
        if let status = successResponses.map(\.status).first(where: { !acceptableStatuses.contains($0) }) {
            throw fail("overrides the response of status \(status), which it does not accept")
        }
        if let status = successResponses.map(\.status).firstDuplicate(by: \.self) {
            throw fail("overrides the response of status \(status) more than once")
        }
        for success in successResponses {
            if let header = success.requiredHeaders.first(where: { !$0.isHTTPHeaderName }) {
                throw fail("requires response header \"\(header)\" for status \(success.status), which is not a valid HTTP header name")
            }
            if let header = success.requiredHeaders.firstDuplicate(by: { $0.lowercased() }) {
                throw fail("requires response header \(header) of status \(success.status) more than once")
            }
        }
    }

    func validateMultipartParts() throws {
        let parts: [String]
        if case let .multiPart(names) = request {
            guard !names.isEmpty, !names.contains(where: \.isEmpty) else {
                throw fail("has no multipart part names, or an empty one")
            }
            if let name = names.firstDuplicate(by: \.self) {
                throw fail("declares multipart part \(name) more than once")
            }
            parts = names
        } else {
            parts = []
        }
        if let name = repeatedMultipartParts.union(optionalMultipartParts).union(textMultipartParts).subtracting(parts).min() {
            throw fail("configures multipart part \(name), which it does not declare")
        }
        if let name = Set(maxMultipartParts.keys).subtracting(repeatedMultipartParts).min() {
            throw fail("limits the number of \(name) multipart parts, which it does not repeat")
        }
        if let (name, limit) = maxMultipartParts.filter({ $0.value < 1 }).min(by: { $0.key < $1.key }) {
            throw fail("limits the number of \(name) multipart parts to \(limit), which allows none")
        }
    }

    func validatePath() throws {
        let pathParameters = expandedParameters.filter { $0.location == .path }
        switch path {
            case let .relative(path):
                if let delimiter = path.first(where: { "?#".contains($0) }) {
                    throw fail("has a \(delimiter) in its relative path \(path); declare a query parameter instead")
                }
                try validatePlaceholders(in: path, pathStart: path.startIndex, pathParameters: pathParameters)
                try validateSegments(of: path)
            case let .absolute(url):
                try validatePlaceholders(in: url, pathStart: pathStart(inAbsoluteURL: url), pathParameters: pathParameters)
                guard let filled = URL(string: filledPath(url, pathParameters: pathParameters)),
                      filled.scheme?.isEmpty == false,
                      filled.host?.isEmpty == false else {
                    throw fail("has invalid absolute url \(url)")
                }
            case .runtime:
                guard pathParameters.isEmpty else {
                    throw fail("cannot use path parameters with a runtime url")
                }
        }
    }

    private func filledPath(_ path: String, pathParameters: [ApiParameter]) -> String {
        pathParameters.reduce(path) { $0.replacingOccurrences(of: "{\($1.rawName)}", with: "value") }
    }

    private func pathStart(inAbsoluteURL url: String) -> String.Index {
        guard let scheme = url.range(of: "://") else {
            return url.endIndex
        }
        let delimiter = url[scheme.upperBound...].firstIndex { "/?#".contains($0) } ?? url.endIndex
        return delimiter < url.endIndex && url[delimiter] == "/" ? delimiter : url.endIndex
    }

    /// Requires each path parameter to have exactly one `{placeholder}`, between `pathStart` and the query or fragment.
    private func validatePlaceholders(in url: String, pathStart: String.Index, pathParameters: [ApiParameter]) throws {
        let pathEnd = url[pathStart...].firstIndex { "?#".contains($0) } ?? url.endIndex
        let path = url[pathStart ..< pathEnd]
        var placeholders: [String] = []
        var rest = path
        while let start = rest.firstIndex(of: "{"), let end = rest[start...].firstIndex(of: "}") {
            placeholders.append(String(rest[rest.index(after: start) ..< end]))
            rest = rest[rest.index(after: end)...]
        }
        let braces = url.count { "{}".contains($0) }
        guard braces == 2 * placeholders.count,
              !placeholders.contains(""),
              placeholders.sorted() == pathParameters.map(\.rawName).sorted(),
              placeholders.firstDuplicate(by: \.self) == nil else {
            throw fail("has path parameters that do not match the placeholders of \(url)")
        }
        if let parameter = pathParameters.first(where: { !$0.isRequired }) {
            throw fail("has optional path parameter \(parameter.rawName)")
        }
    }
}

private extension ApiTypeSchema {
    var stringEnumRawNames: [String]? {
        guard case let .stringEnum(_, values, _, _, _) = self else {
            return nil
        }
        return values.map(\.rawName)
    }

    var intEnumRawValues: [Int]? {
        guard case let .intEnum(_, values, _, _) = self else {
            return nil
        }
        return values.map(\.rawValue)
    }
}
