import Foundation

package struct KotlinTypeName: Hashable {
    package var declaration: String
    package var imports: Set<String>

    package init(_ declaration: String, imports: Set<String> = []) {
        self.declaration = declaration
        self.imports = imports
    }

    package var nullable: KotlinTypeName {
        if declaration.hasSuffix("?") {
            return self
        }
        return .init("\(declaration)?", imports: imports)
    }
}
