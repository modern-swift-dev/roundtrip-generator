import KotlinSupport

public extension KotlinEditorConfigEmitter {
    func file() -> KotlinGeneratedTextFile {
        KotlinGeneratedTextFile(relativePath: ".editorconfig", contents: "# Generated code. Do not edit.\n\(render())")
    }
}
