import Foundation
import KotlinSupport

/// The Swift and Objective-C names of generated top-level declarations. Kotlin/Native would export each under its
/// simple name, and append underscores to the later of two declarations that share one, in declaration order.
struct KotlinObjCName {
    static let fileAnnotation = "@file:OptIn(ExperimentalObjCName::class)"
    static let imports = ["kotlin.experimental.ExperimentalObjCName", "kotlin.native.ObjCName"]

    /// The client's `objCNamePrefix`, followed by the scope the declarations are generated in, such as `CatalogProducts`.
    let prefix: String

    init(options: KotlinGeneratorOptions, scope: String = "") {
        prefix = (options.objCNamePrefix ?? "") + scope
    }

    /// `@ObjCName` for a declaration of this Kotlin name, or `nil` when Kotlin/Native would export it unprefixed.
    func annotation(for kotlinName: String) -> String? {
        prefix.isEmpty ? nil : "@ObjCName(\("\(prefix)\(kotlinName)".kotlinStringLiteral))"
    }

    /// Why two top-level declarations in these generated files would share a Swift name, or nil if all names differ.
    ///
    /// The runtime's declarations count too: they keep their Kotlin names in Swift.
    static func clash(in files: [String]) -> String? {
        var kotlinNames: [String: String] = [:]
        for file in files {
            var packageName = ""
            var annotatedName: String?
            for line in file.split(separator: "\n") {
                if let match = line.wholeMatch(of: #/package (.+)/#) {
                    packageName = String(match.1)
                } else if let match = line.wholeMatch(of: #/@ObjCName\("(.+)"\)/#) {
                    annotatedName = String(match.1)
                } else if let match = line.prefixMatch(of: #/(?:(?:data|sealed|enum|fun|value|abstract|open) )*(?:class|interface|object) (\w+)/#) {
                    let kotlinName = "\(packageName).\(match.1)"
                    let swiftName = annotatedName ?? String(match.1)
                    annotatedName = nil
                    if let other = kotlinNames.updateValue(kotlinName, forKey: swiftName) {
                        return "\(other) and \(kotlinName) would both have the Swift name \(swiftName)"
                    }
                }
            }
        }
        return nil
    }
}
