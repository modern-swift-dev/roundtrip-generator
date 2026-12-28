import Foundation

/// Writes the type names in the generated Kotlin files, so that each means the type its emitter meant.
///
/// The contract chooses the names of models, variants and events, and any of them can be the name of another type a file
/// uses: `List`, `HttpHeaders`, or a model of another scope. The declared names stay. In a file where a name would mean two
/// types, one of them is imported under another name, such as `ModelsList`.
package struct KotlinNameResolver {
    private let packagesByID: [UUID: String]
    private let inlineTypesByID: [UUID: String]
    private let packagesByName: [String: String]
    private let runtimeTypes: [String: String]

    /// - Parameters:
    ///   - packagesByID: The packages of the types with a file of their own, by type id.
    ///   - inlineTypesByID: The full names of the types that only exist nested in a model, by type id.
    ///   - packagesByName: The packages of types with a file of their own by name in the contract, for types the contract only names.
    ///   - mappings: The type mappings. Those of the runtime's generic types have no imports of their own.
    ///   - runtimePackage: The package of the runtime.
    package init(
        packagesByID: [UUID: String],
        inlineTypesByID: [UUID: String],
        packagesByName: [String: String] = [:],
        mappings: [KotlinTypeMapping],
        runtimePackage: String,
    ) {
        self.packagesByID = packagesByID
        self.inlineTypesByID = inlineTypesByID
        self.packagesByName = packagesByName
        let runtimeTypeNames = Set(KotlinTypeMapping.defaultMappings.map(\.apiTypeName))
        runtimeTypes = Dictionary(
            mappings.filter { runtimeTypeNames.contains($0.apiTypeName) && $0.imports.isEmpty }.map { ($0.kotlinType, "\(runtimePackage).\($0.kotlinType)") },
            uniquingKeysWith: { first, _ in first },
        )
    }

    /// Resolves the names in the contents of all generated files, and returns the contents in the same order. Files without a
    /// `package` line are not Kotlin sources and stay as they are.
    ///
    /// - Throws: ``KotlinDuplicateTypeError`` when two files declare the same type.
    package func resolve(_ contents: [String]) throws(KotlinDuplicateTypeError) -> [String] {
        let sources = contents.map(KotlinSource.init)
        var generatedNames: [String: Set<String>] = [:]
        var contractNames: [String: Set<String>] = [:]
        for source in sources.compactMap(\.self) {
            for name in source.names where name.isTopLevelType {
                guard generatedNames[source.packageName, default: []].insert(name.name).inserted else {
                    throw KotlinDuplicateTypeError(typeName: name.name, packageName: source.packageName)
                }
                if name.kind != .plain {
                    contractNames[source.packageName, default: []].insert(name.name)
                }
            }
        }
        return zip(sources, contents).map { source, contents in
            guard let source else {
                return contents
            }
            let contractNames = contractNames[source.packageName] ?? []
            return resolve(source, contractNames: contractNames, otherNames: (generatedNames[source.packageName] ?? []).subtracting(contractNames))
        }
    }

    /// - Parameters:
    ///   - contractNames: The types of the contract in the file's package.
    ///   - otherNames: The other generated types in the file's package.
    private func resolve(_ source: KotlinSource, contractNames: Set<String>, otherNames: Set<String>) -> String {
        var importedNames = Dictionary(source.imports.filter { !$0.contains(" as ") }.map { ($0.lastKotlinName, $0) }) { first, _ in first }
        let code = source.names.filter { !$0.isMember && !$0.isText }
        let plainNames = Set(code.filter { $0.kind == .plain }.map(\.name))
        let topLevelNames = Set(source.names.filter(\.isTopLevelType).map(\.name))
        let nestedNames = Set(code.filter { !$0.isTopLevelType && declares($0) }.map(\.name))
        let declaredNames = nestedNames.union(code.filter { $0.isTopLevelType && $0.kind != .plain }.map(\.name))

        var usedNames = plainNames.union(declaredNames).union(importedNames.keys)
        var newImports = Set(source.imports)
        func alias(_ type: String) -> String {
            let alias = type.kotlinAlias { !usedNames.contains($0) }
            usedNames.insert(alias)
            newImports.insert("\(type) as \(alias)")
            return alias
        }

        // The names the generators write themselves, where the contract declares one of them too.
        var plainAliases: [String: String] = [:]
        for name in plainNames.union(importedNames.keys).sorted() {
            if importedNames[name] == nil, let type = runtimeTypes[name] {
                importedNames[name] = type
                newImports.insert(type)
            }
            if declaredNames.contains(name),
               let type = importedNames[name] ?? (otherNames.contains(name) ? "\(source.packageName).\(name)" : defaultImports[name]) {
                plainAliases[name] = alias(type)
                newImports.remove(type)
            } else if contractNames.contains(name), importedNames[name] == nil, let type = defaultImports[name] {
                newImports.insert(type)
            }
        }

        // The types of the contract, where another name in the file hides them.
        var referencedNames: [String: String] = [:]
        for type in Set(source.names.compactMap(referencedType)).sorted() {
            let name = type.lastKotlinName
            let isDeclaredHere = type == "\(source.packageName).\(name)" && topLevelNames.contains(name)
            let isHidden = isDeclaredHere
                ? nestedNames.contains(name) || plainNames.contains(name) && plainAliases[name] == nil
                : usedNames.contains(name)
            guard isHidden, source.names.contains(where: { !$0.isText && referencedType($0) == type }) else {
                referencedNames[type] = name
                usedNames.insert(name)
                newImports.insert(type)
                continue
            }
            referencedNames[type] = alias(type)
        }

        // Types of the same package need no import.
        let imports = newImports.filter { $0.contains(" as ") || $0.kotlinPackageName != source.packageName }
        return source.contents(imports: imports) { name in
            if let type = referencedType(name) {
                return name.isText ? name.name : referencedNames[type]
            }
            guard name.kind == .plain else {
                return name.name
            }
            return name.isMember ? nil : plainAliases[name.name]
        }
    }

    /// Whether the name is that of a type nested in the file.
    private func declares(_ name: KotlinSourceName) -> Bool {
        switch name.kind {
            case .declaration:
                true
            case .plain,
                 .constant:
                false
            case .reference,
                 .outerReference,
                 .referenceByName:
                referencedType(name) == nil
        }
    }

    /// The full name of the type a name of the contract refers to, or nil if that type is nested in the file.
    private func referencedType(_ name: KotlinSourceName) -> String? {
        switch name.kind {
            case .plain,
                 .declaration,
                 .constant:
                nil
            case let .reference(id):
                packagesByID[id].map { "\($0).\(name.name)" }
            case let .outerReference(id):
                packagesByID[id].map { "\($0).\(name.name)" } ?? inlineTypesByID[id]
            case let .referenceByName(apiTypeName):
                packagesByName[apiTypeName].map { "\($0).\(name.name)" }
        }
    }
}

/// Two generated files declare a type with the same name in the same package.
package struct KotlinDuplicateTypeError: Error {
    package let typeName: String
    package let packageName: String

    package var reason: String {
        "has more than one type named \(typeName) in the package \(packageName)"
    }
}

/// The contents of a generated Kotlin file.
private struct KotlinSource {
    let packageName: String
    let imports: [String]
    /// What comes before the `package` line: comments and annotations of the file.
    private let preamble: KotlinCode
    /// What comes after the imports.
    private let body: KotlinCode

    var names: [KotlinSourceName] {
        preamble.names + body.names
    }

    /// Nil without a `package` line.
    init?(_ contents: String) {
        let lines = contents.split(separator: "\n", omittingEmptySubsequences: false)
        guard let packageIndex = lines.firstIndex(where: { $0.hasPrefix("package ") }) else {
            return nil
        }
        packageName = String(lines[packageIndex].dropFirst("package ".count))
        preamble = KotlinCode(lines[..<packageIndex])
        let rest = lines[(packageIndex + 1)...]
        let bodyIndex = rest.firstIndex { !$0.isEmpty && !$0.hasPrefix("import ") } ?? rest.endIndex
        imports = rest[..<bodyIndex].filter { !$0.isEmpty }.map { String($0.dropFirst("import ".count)) }
        body = KotlinCode(rest[bodyIndex...])
    }

    /// The contents with these imports, and with the names that `replacement` returns a text for replaced.
    func contents(imports: Set<String>, replacement: (KotlinSourceName) -> String?) -> String {
        let sorted = imports.sorted { ($0.kotlinImportGroup, $0) < ($1.kotlinImportGroup, $1) }
        let importLines = sorted.isEmpty ? "" : sorted.map { "import \($0)" }.joined(separator: "\n") + "\n\n"
        return "\(preamble.replacingNames(replacement))\npackage \(packageName)\n\n\(importLines)\(body.replacingNames(replacement))"
    }
}

private struct KotlinCode {
    let names: [KotlinSourceName]
    private let bytes: [UInt8]

    init(_ lines: some Collection<Substring>) {
        bytes = Array(lines.joined(separator: "\n").utf8)
        names = KotlinSourceScanner(bytes).names
    }

    func replacingNames(_ replacement: (KotlinSourceName) -> String?) -> String {
        var result: [UInt8] = []
        result.reserveCapacity(bytes.count)
        var position = 0
        for name in names {
            guard let text = replacement(name) else {
                continue
            }
            result += bytes[position ..< name.range.lowerBound]
            result += Array(text.utf8)
            position = name.range.upperBound
        }
        result += bytes[position...]
        return String(bytes: result, encoding: .utf8) ?? ""
    }
}

private extension String {
    var lastKotlinName: String {
        split(separator: ".").last.map(String.init) ?? self
    }

    var kotlinPackageName: String {
        split(separator: ".").dropLast().joined(separator: ".")
    }

    /// A name for this type that says where it is from, such as `ModelsStatus`, or `OrdersModelsStatus` when that is taken.
    func kotlinAlias(isFree: (String) -> Bool) -> String {
        let segments = split(separator: ".").map { $0.prefix(1).uppercased() + $0.dropFirst() }
        for count in 2 ..< max(segments.count, 2) {
            let alias = segments.suffix(count).joined()
            if isFree(alias) {
                return alias
            }
        }
        var alias = segments.joined()
        while !isFree(alias) {
            alias += "_"
        }
        return alias
    }

    /// Aliases come last, after the libraries, Java and Kotlin, as ktlint sorts them.
    var kotlinImportGroup: Int {
        if contains(" as ") {
            return 4
        }
        return hasPrefix("java.") ? 1 : hasPrefix("javax.") ? 2 : hasPrefix("kotlin.") ? 3 : 0
    }
}

/// The types that Kotlin imports by default and generated code uses, by name. `java.lang` only on the JVM.
private let defaultImports: [String: String] = {
    let names = [
        "java.lang": "Class",
        "kotlin": """
        Any Array ArithmeticException AutoCloseable Boolean Byte ByteArray Char CharArray CharSequence ClassCastException Comparable Deprecated
        Double Enum Error Exception Float Function IllegalArgumentException IllegalStateException IndexOutOfBoundsException Int IntArray Lazy
        Long LongArray NoSuchElementException Nothing NullPointerException Number NumberFormatException OptIn Pair RequiresOptIn Result
        RuntimeException Short String Suppress Throwable Throws Triple UByte UInt ULong UShort Unit UnsupportedOperationException
        """,
        "kotlin.annotation": "AnnotationRetention AnnotationTarget MustBeDocumented Repeatable Retention Target",
        "kotlin.collections": """
        ArrayDeque ArrayList Collection HashMap HashSet Iterable Iterator LinkedHashMap LinkedHashSet List Map MutableCollection MutableList
        MutableMap MutableSet Set
        """,
        "kotlin.jvm": "JvmField JvmInline JvmName JvmOverloads JvmStatic JvmSuppressWildcards Synchronized Transient Volatile",
        "kotlin.ranges": "ClosedRange IntRange LongRange",
        "kotlin.sequences": "Sequence",
        "kotlin.text": "Charsets MatchResult Regex RegexOption StringBuilder"
    ]
    return Dictionary(uniqueKeysWithValues: names.flatMap { package, names in
        names.split(whereSeparator: \.isWhitespace).map { (String($0), "\(package).\($0)") }
    })
}()
