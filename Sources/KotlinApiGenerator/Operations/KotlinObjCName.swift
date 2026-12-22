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
}
