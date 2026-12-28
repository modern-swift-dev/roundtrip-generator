import Foundation

public extension String {
    /// The string with its first character uppercased and the rest unchanged.
    var uppercasingFirst: String {
        prefix(1).uppercased() + dropFirst()
    }

    /// The string with its first character lowercased and the rest unchanged.
    var lowercasingFirst: String {
        prefix(1).lowercased() + dropFirst()
    }

    /// Returns `true` if the string ends with `value`. Unlike `hasSuffix(_:)`, an empty `value` returns `false`.
    func endingWith(_ value: String) -> Bool {
        let range = range(of: value, options: .backwards)
        return range?.upperBound == endIndex
    }

    /// The camel-case form of the string: split at every non-alphanumeric character, then joined.
    ///
    /// The first part has its first character lowercased and each later part has it uppercased, so `user_id`
    /// becomes `userId`. A leading separator makes the first part empty, so `_id` becomes `Id`.
    var camelized: String {
        guard !isEmpty else {
            return ""
        }

        let parts = components(separatedBy: CharacterSet.alphanumerics.inverted)
        let first = (parts.first ?? "").lowercasingFirst
        let rest = parts.dropFirst().map { String($0).uppercasingFirst }
        return ([first] + rest).joined(separator: "")
    }

    /// The Pascal-case form of the string: split at every non-alphanumeric character, each part's first
    /// character uppercased, then joined. `user_id` becomes `UserId`.
    var capitalCased: String {
        guard !isEmpty else {
            return ""
        }

        let parts = components(separatedBy: CharacterSet.alphanumerics.inverted)
        let first = (parts.first ?? "").uppercasingFirst
        let rest = parts.dropFirst().map { String($0).uppercasingFirst }

        return ([first] + rest).joined(separator: "")
    }

    /// Indents every line by four spaces per level, including empty lines. A trailing newline is dropped.
    ///
    /// - Parameter nbTab: The number of indentation levels.
    func prepad(_ nbTab: UInt = 1) -> String {
        var prefix = ""
        for _ in 0 ..< nbTab {
            prefix += "    "
        }

        var result = ""
        var isFirstLine = true
        enumerateLines { value, _ in
            if !isFirstLine {
                result += "\n"
            }
            result += prefix
            result += value
            isFirstLine = false
        }
        return result
    }

    /// Return true if the string is a number
    var isNumber: Bool {
        !isEmpty && rangeOfCharacter(from: CharacterSet.decimalDigits.inverted) == nil
    }
}

public extension String {
    private static let swiftKeywords: Set<String> = [
        "Any", "Protocol", "Self", "Type", "actor", "any", "as", "associatedtype", "async",
        "await", "break", "case", "catch", "class", "continue", "default", "defer", "deinit",
        "do", "dynamic", "else", "enum", "extension", "fallthrough", "false", "fileprivate",
        "for", "func", "guard", "if", "import", "in", "indirect", "init", "inout", "internal",
        "is", "isolated", "let", "nil", "nonisolated", "operator", "optional", "precedencegroup",
        "private", "protocol", "public", "repeat", "required", "rethrows", "return", "self", "some",
        "static", "struct", "subscript", "super", "switch", "throw", "throws", "true", "try",
        "typealias", "unowned", "var", "weak", "where", "while"
    ]

    /// The string wrapped in backticks if it is a Swift keyword, `_value` if it is empty, and unchanged otherwise.
    ///
    /// Characters that are invalid in an identifier are not replaced.
    var swiftIdentifier: String {
        if isEmpty {
            return "_value"
        }
        if Self.swiftKeywords.contains(self) {
            return "`\(self)`"
        }
        return self
    }

    private var swiftIdentifierWithValidLeadingCharacter: String {
        if first?.isNumber == true {
            return "_\(self)"
        }
        return self
    }

    /// The string as a Swift property name: ``camelized``, prefixed with `_` if it starts with a digit,
    /// then escaped as by ``swiftIdentifier``.
    var swiftPropertyName: String {
        camelized.swiftIdentifierWithValidLeadingCharacter.swiftIdentifier
    }

    /// Return a safe string value for an enum, if the value is a number
    var swiftEnumValueDeclaration: String {
        camelized.swiftIdentifierWithValidLeadingCharacter.swiftIdentifier
    }

    /// The string as a Swift type name: ``capitalCased``, prefixed with `_` if it starts with a digit,
    /// then escaped as by ``swiftIdentifier``.
    var swiftTypeName: String {
        capitalCased.swiftIdentifierWithValidLeadingCharacter.swiftIdentifier
    }

    /// The string as a quoted and escaped Swift string literal.
    var swiftStringLiteral: String {
        debugDescription
    }
}

/// What only the TypeScript generators use.
package extension String {
    /// The keyword that ``swiftIdentifier`` wrapped in backticks, or `nil` for any other string.
    var unescapedSwiftKeyword: String? {
        let keyword = trimmingCharacters(in: CharacterSet(charactersIn: "`"))
        return Self.swiftKeywords.contains(keyword) && keyword.swiftIdentifier == self ? keyword : nil
    }

    /// The string as a quoted and escaped JavaScript string literal, which is also valid JSON.
    var javaScriptStringLiteral: String {
        let escaped = unicodeScalars.map { scalar in
            switch scalar {
                case "\"": "\\\""
                case "\\": "\\\\"
                case "\n": "\\n"
                case "\r": "\\r"
                case "\t": "\\t"
                // Controls, and the separators that end a line in JavaScript.
                case "\u{0}" ... "\u{1F}",
                     "\u{7F}" ... "\u{9F}",
                     "\u{2028}",
                     "\u{2029}":
                    "\\u" + String(scalar.value + 0x10000, radix: 16).dropFirst()
                default: String(scalar)
            }
        }
        return "\"\(escaped.joined())\""
    }

    /// The string, which names a type built into TypeScript or its platform, as code refers to it in a file that declares `names`.
    func builtInType(hiddenBy names: Set<String>) -> String {
        names.contains(self) ? "globalThis.\(self)" : self
    }

    /// The names that this TypeScript source declares with a top-level `export`.
    var exportedTypeScriptNames: Set<String> {
        let declaration = /^export\s+(?:declare\s+)?(?:async\s+)?(?:function\*?|const|let|class|interface|type|enum)\s+([A-Za-z_$][\w$]*)/
        return Set(split(separator: "\n").compactMap { line in
            line.firstMatch(of: declaration).map { String($0.1) }
        })
    }

    /// The names in ``exportedTypeScriptNames`` that are only a type: an interface or a type alias.
    var exportedTypeScriptTypeNames: Set<String> {
        exportedTypeScriptNames.subtracting(split(separator: "\n").filter { !$0.contains(/^export\s+(?:declare\s+)?(?:interface|type)\s/) }.joined(separator: "\n").exportedTypeScriptNames)
    }

    /// The identifiers that this TypeScript source refers to: not those in text and comments, nor names of members.
    var referencedTypeScriptIdentifiers: Set<String> {
        let code = replacing(/"(?:[^"\\]|\\.)*"|`(?:[^`\\]|\\.)*`|\/\/[^\n]*|\/\*(?s:.)*?\*\//, with: "\"\"")
        return Set(code.matches(of: /(\.*)([A-Za-z_$][\w$]*)(\??:)?/).compactMap { match in
            match.1 == "." || match.3 != nil ? nil : String(match.2)
        })
    }
}

/// The kinds of statement that name exports of a TypeScript module.
package enum TypeScriptModuleStatement: String {
    case `import`
    case export
}

package extension Set<String> {
    /// The statements that import or export these names of a TypeScript module: the types with `import type` or `export type`.
    ///
    /// - Parameters:
    ///   - statement: Whether to import or export them.
    ///   - types: The names that are only used as a type.
    ///   - module: The string literal of the module.
    func typeScriptStatements(_ statement: TypeScriptModuleStatement, types: Set<String>, from module: String) -> [String] {
        [("\(statement.rawValue) type", intersection(types)), (statement.rawValue, subtracting(types))].compactMap { start, names in
            names.isEmpty ? nil : "\(start) {\n    \(names.sorted().joined(separator: ",\n    "))\n} from \(module);"
        }
    }
}
