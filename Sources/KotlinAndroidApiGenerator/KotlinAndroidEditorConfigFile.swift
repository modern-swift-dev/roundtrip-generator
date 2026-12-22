import KotlinSupport

public extension KotlinEditorConfigEmitter {
    /// Returns the rendered configuration as an `.editorconfig` file that starts with a generated-code comment.
    func file() -> KotlinAndroidGeneratedTextFile {
        KotlinAndroidGeneratedTextFile(relativePath: ".editorconfig", contents: "# Generated code. Do not edit.\n\(render())")
    }
}
