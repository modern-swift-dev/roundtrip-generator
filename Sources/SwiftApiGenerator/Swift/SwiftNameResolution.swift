import Foundation
import GeneratorBuilder
import GeneratorModels
import SwiftParser
import SwiftSyntax

/// The text of a generated Swift file, before or after its type names are resolved.
package struct SwiftSourceFile: Equatable {
    package let relativePath: String
    package var contents: String

    package init(relativePath: String, contents: String) {
        self.relativePath = relativePath
        self.contents = contents
    }
}

/// The name of a contract type in code that is not resolved yet: the Swift name, followed by the identity of the type.
///
/// The generators write contract types this way, so that ``SwiftNameResolution`` can tell the model `Date` of a contract
/// from the `Date` of Foundation, and two models named `Address` from each other.
package enum SwiftTypeMark {
    private static let separator = "__CONTRACT_TYPE_"
    /// The mark of a reference that only has a name.
    private static let anyIdentity = "ANY"

    package static func mark(_ swiftName: String, uuid: UUID?) -> String {
        // `A.B` is a path to `B`.
        let end = swiftName.lastIndex(of: ".").map(swiftName.index(after:)) ?? swiftName.startIndex
        let name = swiftName[end...].replacingOccurrences(of: "`", with: "")
        return "\(swiftName[..<end])\(name)\(separator)\(uuid?.uuidString.replacingOccurrences(of: "-", with: "") ?? anyIdentity)"
    }

    /// The name without the mark, and the identity: an empty string for a reference that only has a name, `nil` without a mark.
    fileprivate static func split(_ identifier: String) -> (name: String, identity: String?) {
        guard let range = identifier.range(of: separator) else {
            return (identifier.replacingOccurrences(of: "`", with: ""), nil)
        }
        let identity = String(identifier[range.upperBound...])
        return (String(identifier[..<range.lowerBound]), identity == anyIdentity ? "" : identity)
    }

    /// Removes every mark from Swift code.
    package static func strip(_ code: String) -> String {
        guard code.contains(separator) else {
            return code
        }
        let pattern = /([\p{L}\p{N}_]+?)__CONTRACT_TYPE_(?:ANY|[0-9A-F]{32})/
        return code.replacing(pattern) { String($0.output.1).swiftIdentifier }
    }
}

/// Makes every type name in generated code mean the type it was written for.
///
/// Models keep the names of the contract, so a model can hide a type that the generated code uses, such as `Task`, or
/// another model. Where that happens, the name is qualified: `Foundation.Date`, `ShopItemsApi.Address`. Names that nothing
/// hides stay as they are.
///
/// A type at the top level of the module cannot be qualified, because the generator does not know the name of the module.
/// Where one is hidden, a type alias named `Package` and the name of the type stands for it.
package struct SwiftNameResolution {
    private let externalNames: [String: SwiftExternalModule]
    private var typesByScope: [[String]: [String: DeclaredType]] = [:]
    /// The scopes of the types with a name and identity.
    private var scopesByKey: [TypeKey: [[String]]] = [:]

    private struct TypeKey: Hashable {
        let name: String
        let identity: String?
    }

    private struct DeclaredType {
        let identity: String?
        let file: String
        let access: String
    }

    /// - Parameters:
    ///   - files: The files of one Swift module.
    ///   - clients: Files of other modules that import this one.
    ///   - externalNames: The types of other modules that the generators use.
    package static func resolve(
        _ files: [SwiftSourceFile],
        clients: [SwiftSourceFile] = [],
        externalNames: [String: SwiftExternalModule],
    ) throws -> [SwiftSourceFile] {
        let trees = (files + clients).map { Parser.parse(source: $0.contents) }
        var resolution = Self(externalNames: externalNames)
        for (file, tree) in zip(files, trees) {
            try resolution.collectTypes(of: tree, file: file.relativePath)
        }
        var aliases: [String: String] = [:]
        var resolved: [SwiftSourceFile] = []
        for (file, tree) in zip(files + clients, trees) {
            let visitor = ReferenceVisitor(resolution: resolution, aliases: aliases)
            visitor.walk(tree)
            if let error = visitor.error {
                throw error
            }
            aliases = visitor.aliases
            resolved.append(.init(relativePath: file.relativePath, contents: SwiftTypeMark.strip(visitor.edited(file.contents, tree: tree))))
        }
        for (name, alias) in aliases.sorted(by: { $0.key < $1.key }) {
            guard let type = resolution.typesByScope[[]]?[name], let index = resolved.firstIndex(where: { $0.relativePath == type.file }) else {
                continue
            }
            resolved[index].contents += """

            /// ``\(name)`` where another type hides that name.
            \(type.access.isEmpty ? "" : "\(type.access) ")typealias \(alias) = \(name.swiftIdentifier)

            """
        }
        return resolved
    }

    /// The names in the files that are neither declared there nor known: the names a contract brings, or a gap in `externalNames`.
    package static func unknownNames(in files: [SwiftSourceFile], externalNames: [String: SwiftExternalModule]) throws -> Set<String> {
        var resolution = Self(externalNames: externalNames)
        let trees = files.map { Parser.parse(source: $0.contents) }
        for (file, tree) in zip(files, trees) {
            try resolution.collectTypes(of: tree, file: file.relativePath)
        }
        return trees.reduce(into: []) { names, tree in
            let visitor = ReferenceVisitor(resolution: resolution, aliases: [:])
            visitor.walk(tree)
            names.formUnion(visitor.unknownNames)
        }
    }

    private mutating func collectTypes(of tree: SourceFileSyntax, file: String) throws {
        let visitor = DeclarationVisitor(viewMode: .sourceAccurate)
        visitor.walk(tree)
        for (scope, identifier, access) in visitor.types {
            let (name, identity) = SwiftTypeMark.split(identifier)
            if let other = typesByScope[scope]?[name] {
                let path = (scope + [name]).joined(separator: ".")
                let files = other.file == file ? file : "\(other.file) and in \(file)"
                throw ApiValidationError.failed(
                    "The generated Swift code would declare the type \(path) twice, in \(files). Rename the type, operation, service or module of the contract that is named \(name).",
                )
            }
            typesByScope[scope, default: [:]][name] = .init(identity: identity, file: file, access: access)
            scopesByKey[.init(name: name, identity: identity), default: []].append(scope)
        }
    }

    /// A scope around a piece of code, for name lookup.
    fileprivate enum Scope {
        case type([String])
        case genericParameters(Set<String>)
        case values(Set<String>)
    }

    fileprivate enum Lookup: Equatable {
        case type(scope: [String])
        /// A generic parameter, or for expressions a variable.
        case local
        case none
    }

    /// What Swift finds for an unqualified name.
    fileprivate func lookUp(_ name: String, in scopes: [Scope], isExpression: Bool) -> Lookup {
        for scope in scopes.reversed() {
            switch scope {
                case let .type(path):
                    if typesByScope[path]?[name] != nil {
                        return .type(scope: path)
                    }
                case let .genericParameters(names):
                    if names.contains(name) {
                        return .local
                    }
                case let .values(names):
                    if isExpression, names.contains(name) {
                        return .local
                    }
            }
        }
        return typesByScope[[]]?[name] == nil ? .none : .type(scope: [])
    }

    /// The scope of the declared type that a name stands for. Several operations can declare the same inline type; the closest one counts.
    fileprivate func target(name: String, identity: String?, path: [String], in scopes: [Scope]) -> [String]? {
        let candidates = if identity?.isEmpty == true {
            scopesByKey.filter { $0.key.name == name && $0.key.identity != nil }.flatMap(\.value)
        } else {
            scopesByKey[.init(name: name, identity: identity)] ?? []
        }
        if !path.isEmpty {
            return candidates.first { $0 == path }
        }
        let visible = scopes.reversed().lazy.compactMap { scope -> [String]? in
            if case let .type(path) = scope {
                path
            } else {
                nil
            }
        }
        if let closest = (Array(visible) + [[]]).first(where: candidates.contains) {
            return closest
        }
        if identity?.isEmpty == false {
            // Several models can declare the same inline type. The first is the model of the contract, before those made from it.
            return candidates.first
        }
        return identity != nil && candidates.count == 1 ? candidates[0] : nil
    }

    fileprivate func isDeclared(_ name: String) -> Bool {
        typesByScope.values.contains { $0[name] != nil }
    }

    fileprivate func module(of name: String) -> SwiftExternalModule? {
        externalNames[name]
    }
}

/// Collects the types a file declares.
private final class DeclarationVisitor: SyntaxVisitor {
    private(set) var types: [(scope: [String], identifier: String, access: String)] = []
    private var path: [[String]] = [[]]

    private func enter(_ name: TokenSyntax, _ modifiers: DeclModifierListSyntax) -> SyntaxVisitorContinueKind {
        declare(name, modifiers)
        path.append((path.last ?? []) + [SwiftTypeMark.split(name.text).name])
        return .visitChildren
    }

    private func declare(_ name: TokenSyntax, _ modifiers: DeclModifierListSyntax) {
        let access = modifiers.map(\.name.text).first { ["public", "package", "private", "fileprivate"].contains($0) }
        types.append((path.last ?? [], name.text, access ?? ""))
    }

    override func visit(_ node: StructDeclSyntax) -> SyntaxVisitorContinueKind {
        enter(node.name, node.modifiers)
    }

    override func visitPost(_: StructDeclSyntax) {
        path.removeLast()
    }

    override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind {
        enter(node.name, node.modifiers)
    }

    override func visitPost(_: ClassDeclSyntax) {
        path.removeLast()
    }

    override func visit(_ node: ActorDeclSyntax) -> SyntaxVisitorContinueKind {
        enter(node.name, node.modifiers)
    }

    override func visitPost(_: ActorDeclSyntax) {
        path.removeLast()
    }

    override func visit(_ node: EnumDeclSyntax) -> SyntaxVisitorContinueKind {
        enter(node.name, node.modifiers)
    }

    override func visitPost(_: EnumDeclSyntax) {
        path.removeLast()
    }

    override func visit(_ node: ProtocolDeclSyntax) -> SyntaxVisitorContinueKind {
        enter(node.name, node.modifiers)
    }

    override func visitPost(_: ProtocolDeclSyntax) {
        path.removeLast()
    }

    override func visit(_ node: ExtensionDeclSyntax) -> SyntaxVisitorContinueKind {
        path.append(extensionPath(node))
        return .visitChildren
    }

    override func visitPost(_: ExtensionDeclSyntax) {
        path.removeLast()
    }

    override func visit(_ node: TypeAliasDeclSyntax) -> SyntaxVisitorContinueKind {
        declare(node.name, node.modifiers)
        return .skipChildren
    }

    override func visit(_ node: AssociatedTypeDeclSyntax) -> SyntaxVisitorContinueKind {
        declare(node.name, node.modifiers)
        return .skipChildren
    }

    override func visit(_: CodeBlockSyntax) -> SyntaxVisitorContinueKind {
        .skipChildren
    }
}

private func extensionPath(_ node: ExtensionDeclSyntax) -> [String] {
    node.extendedType.trimmedDescription.split(separator: ".").map { SwiftTypeMark.split(String($0)).name }
}

/// Finds the type names of a file that do not mean the type they were written for.
private final class ReferenceVisitor: SyntaxVisitor {
    private let resolution: SwiftNameResolution
    /// The aliases of top-level types, by type name.
    private(set) var aliases: [String: String]
    private(set) var error: ApiValidationError?
    private(set) var unknownNames: Set<String> = []
    private var edits: [(range: Range<AbsolutePosition>, text: String)] = []
    private var modules: Set<SwiftExternalModule> = []
    private var scopes: [SwiftNameResolution.Scope] = []

    init(resolution: SwiftNameResolution, aliases: [String: String]) {
        self.resolution = resolution
        self.aliases = aliases
        super.init(viewMode: .sourceAccurate)
    }

    /// The contents of the file with the names replaced, and the modules imported that they are qualified with.
    func edited(_ contents: String, tree: SourceFileSyntax) -> String {
        var bytes = Array(contents.utf8)
        for (range, text) in edits.sorted(by: { $0.range.lowerBound > $1.range.lowerBound }) {
            bytes.replaceSubrange(range.lowerBound.utf8Offset ..< range.upperBound.utf8Offset, with: Array(text.utf8))
        }
        let imports = tree.statements.compactMap { $0.item.as(ImportDeclSyntax.self) }
        let imported = Set(imports.map(\.path.trimmedDescription))
        let missing = modules.filter { $0.needsImport && !imported.contains($0.rawValue) }.map(\.rawValue).sorted()
        if !missing.isEmpty, let first = imports.first {
            // Every edit is after the imports.
            let lines = missing.map { "import \($0)\n" }.joined()
            bytes.insert(contentsOf: Array(lines.utf8), at: first.positionAfterSkippingLeadingTrivia.utf8Offset)
        }
        return String(bytes: bytes, encoding: .utf8) ?? contents
    }

    // MARK: Scopes

    private var typePath: [String] {
        for case let .type(path) in scopes.reversed() {
            return path
        }
        return []
    }

    private func enterType(_ name: TokenSyntax, _ genericParameters: GenericParameterClauseSyntax?) -> SyntaxVisitorContinueKind {
        enter(genericParameters)
        scopes.append(.type(typePath + [SwiftTypeMark.split(name.text).name]))
        return .visitChildren
    }

    private func enter(_ genericParameters: GenericParameterClauseSyntax?) {
        scopes.append(.genericParameters(Set(genericParameters?.parameters.map(\.name.text) ?? [])))
    }

    override func visit(_ node: StructDeclSyntax) -> SyntaxVisitorContinueKind {
        enterType(node.name, node.genericParameterClause)
    }

    override func visitPost(_: StructDeclSyntax) {
        scopes.removeLast(2)
    }

    override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind {
        enterType(node.name, node.genericParameterClause)
    }

    override func visitPost(_: ClassDeclSyntax) {
        scopes.removeLast(2)
    }

    override func visit(_ node: ActorDeclSyntax) -> SyntaxVisitorContinueKind {
        enterType(node.name, node.genericParameterClause)
    }

    override func visitPost(_: ActorDeclSyntax) {
        scopes.removeLast(2)
    }

    override func visit(_ node: EnumDeclSyntax) -> SyntaxVisitorContinueKind {
        enterType(node.name, node.genericParameterClause)
    }

    override func visitPost(_: EnumDeclSyntax) {
        scopes.removeLast(2)
    }

    override func visit(_ node: ProtocolDeclSyntax) -> SyntaxVisitorContinueKind {
        enterType(node.name, nil)
    }

    override func visitPost(_: ProtocolDeclSyntax) {
        scopes.removeLast(2)
    }

    override func visit(_ node: ExtensionDeclSyntax) -> SyntaxVisitorContinueKind {
        scopes.append(.type(extensionPath(node)))
        return .visitChildren
    }

    override func visitPost(_: ExtensionDeclSyntax) {
        scopes.removeLast()
    }

    private func enterFunction(_ node: some SyntaxProtocol, _ genericParameters: GenericParameterClauseSyntax?) -> SyntaxVisitorContinueKind {
        enter(genericParameters)
        let visitor = ValueVisitor(viewMode: .sourceAccurate)
        visitor.walk(node)
        scopes.append(.values(visitor.names))
        return .visitChildren
    }

    override func visit(_ node: FunctionDeclSyntax) -> SyntaxVisitorContinueKind {
        enterFunction(node, node.genericParameterClause)
    }

    override func visitPost(_: FunctionDeclSyntax) {
        scopes.removeLast(2)
    }

    override func visit(_ node: InitializerDeclSyntax) -> SyntaxVisitorContinueKind {
        enterFunction(node, node.genericParameterClause)
    }

    override func visitPost(_: InitializerDeclSyntax) {
        scopes.removeLast(2)
    }

    // MARK: Names

    override func visit(_: ImportDeclSyntax) -> SyntaxVisitorContinueKind {
        .skipChildren
    }

    /// Attributes such as `@Sendable` are not type names.
    override func visit(_: AttributeSyntax) -> SyntaxVisitorContinueKind {
        .skipChildren
    }

    override func visit(_ node: IdentifierTypeSyntax) -> SyntaxVisitorContinueKind {
        resolve(node.name, path: [], isExpression: false, node: node.name)
        return .visitChildren
    }

    override func visit(_ node: MemberTypeSyntax) -> SyntaxVisitorContinueKind {
        guard SwiftTypeMark.split(node.name.text).identity != nil else {
            return .visitChildren
        }
        resolve(node.name, path: node.baseType.trimmedDescription.split(separator: ".").map(String.init), isExpression: false, node: node)
        return .skipChildren
    }

    override func visit(_ node: DeclReferenceExprSyntax) -> SyntaxVisitorContinueKind {
        if let member = node.parent?.as(MemberAccessExprSyntax.self), member.declName == node {
            return .skipChildren
        }
        resolve(node.baseName, path: [], isExpression: true, node: node)
        return .skipChildren
    }

    override func visit(_ node: MemberAccessExprSyntax) -> SyntaxVisitorContinueKind {
        guard let base = node.base, SwiftTypeMark.split(node.declName.baseName.text).identity != nil else {
            return .visitChildren
        }
        resolve(node.declName.baseName, path: base.trimmedDescription.split(separator: ".").map(String.init), isExpression: true, node: node)
        return .skipChildren
    }

    private func resolve(_ token: TokenSyntax, path: [String], isExpression: Bool, node: some SyntaxProtocol) {
        guard error == nil, case .identifier = token.tokenKind else {
            return
        }
        let (name, identity) = SwiftTypeMark.split(token.text)
        let found = resolution.lookUp(path.first ?? name, in: scopes, isExpression: isExpression)
        guard found != .local else {
            return
        }
        if let scope = resolution.target(name: name, identity: identity, path: path, in: scopes) {
            resolve(name, scope: scope, path: path, found: found, isExpression: isExpression, node: node)
        } else if identity != nil {
            // The type comes from another package, or a contract refers to it only by name.
            if case let .type(scope) = found, identity?.isEmpty == false {
                error = .failed(
                    "The type \((path + [name]).joined(separator: ".")) of another package cannot be used in the generated Swift code, because \((scope + [name]).joined(separator: ".")) hides it. Rename one of them.",
                )
            }
        } else if let module = resolution.module(of: name) {
            guard found != .none else {
                return
            }
            guard module.canQualify, resolution.lookUp(module.rawValue, in: scopes, isExpression: isExpression) == .none else {
                error = .failed(
                    "The generated Swift code uses the type \(name) of \(module.rawValue), which a type of the contract hides. Rename the type \(module.canQualify ? module.rawValue : name) of the contract.",
                )
                return
            }
            modules.insert(module)
            replace(node, with: "\(module.rawValue).\(name)")
        } else if found == .none, name.first?.isUppercase == true {
            unknownNames.insert(name)
        }
    }

    /// Replaces a name when it does not lead to the type declared in `scope`.
    private func resolve(
        _ name: String,
        scope: [String],
        path: [String],
        found: SwiftNameResolution.Lookup,
        isExpression: Bool,
        node: some SyntaxProtocol,
    ) {
        if case let .type(foundScope) = found, foundScope + path == scope {
            return
        }
        let fullPath = scope + [name]
        // The shortest path that leads there, such as `Project.Status` next to `Project`.
        for start in fullPath.indices.dropFirst().reversed()
            where resolution.lookUp(fullPath[start], in: scopes, isExpression: isExpression) == .type(scope: Array(fullPath[..<start])) {
            replace(node, with: fullPath[start...].map(\.swiftIdentifier).joined(separator: "."))
            return
        }
        guard let root = fullPath.first else {
            return
        }
        if resolution.lookUp(root, in: scopes, isExpression: isExpression) == .type(scope: []) {
            replace(node, with: fullPath.map(\.swiftIdentifier).joined(separator: "."))
            return
        }
        if aliases[root] == nil {
            var alias = "Package\(root)"
            while resolution.isDeclared(alias) || resolution.module(of: alias) != nil {
                alias = "Package\(alias)"
            }
            aliases[root] = alias
        }
        replace(node, with: ([aliases[root] ?? root] + fullPath.dropFirst().map(\.swiftIdentifier)).joined(separator: "."))
    }

    private func replace(_ node: some SyntaxProtocol, with text: String) {
        edits.append((node.positionAfterSkippingLeadingTrivia ..< node.endPositionBeforeTrailingTrivia, text))
    }
}

/// Collects the parameters and variables of a function.
private final class ValueVisitor: SyntaxVisitor {
    private(set) var names: Set<String> = []

    override func visit(_ node: FunctionParameterSyntax) -> SyntaxVisitorContinueKind {
        names.insert((node.secondName ?? node.firstName).text)
        return .visitChildren
    }

    override func visit(_ node: IdentifierPatternSyntax) -> SyntaxVisitorContinueKind {
        names.insert(node.identifier.text)
        return .visitChildren
    }
}
