import Foundation
import GeneratorBuilder
import GeneratorModels
@testable import KotlinApiGenerator
import Testing

/// KMP-NativeCoroutines warns about every suspend function and Flow exported to Objective-C without one of its
/// annotations, so the iOS build stays free of warnings only if each generated declaration carries one.
struct KotlinNativeCoroutinesTests {
    @Test func `swift apps observe api errors through native flows`() throws {
        let runtime = KotlinRuntimeEmitter().kotlinCode(packageName: "com.example.api").toString()
        let modules = try file("ApiModules.kt")

        #expect(runtime.contains("""
        interface RestClient {
            @NativeCoroutines
            val errors: SharedFlow<ApiError>
        """))
        #expect(modules.contains("""
            @NativeCoroutines
            val errors: SharedFlow<ApiError> = MutableSharedFlow(),
        """))
        #expect(modules.contains("import com.rickclephas.kmp.nativecoroutines.NativeCoroutines"))
    }

    @Test func `runtime plumbing keeps its kotlin native export`() {
        let runtime = KotlinRuntimeEmitter().kotlinCode(packageName: "com.example.api").toString()

        for declaration in [
            "suspend fun apiKey(): String?",
            "suspend fun requireApiKey(): String",
            "suspend fun baseUrl(): String",
            "suspend fun headers(): Map<String, String>",
            "suspend fun <T> decode(",
            "suspend fun execute(",
            "suspend fun <T> execute(",
            "suspend fun upload(",
            "suspend fun <T> upload(",
            "suspend fun postMultipart(",
            "suspend fun <T> postMultipart(",
            "fun <E : Any> eventStream("
        ] {
            #expect(runtime.contains("@NativeCoroutinesIgnore\n    \(declaration)"), "\(declaration)")
        }
        #expect(!runtime.contains("@NativeCoroutinesIgnore\n    override"))
        #expect(runtime.contains("import com.rickclephas.kmp.nativecoroutines.NativeCoroutines\n"))
        #expect(runtime.contains("import com.rickclephas.kmp.nativecoroutines.NativeCoroutinesIgnore\n"))
    }

    @Test func `event decoders keep their kotlin native export`() throws {
        let operation = try file("WatchOperation.kt")

        #expect(operation.contains("""
            @NativeCoroutinesIgnore
            suspend fun decodeEvent(
        """))
        #expect(operation.contains("import com.rickclephas.kmp.nativecoroutines.NativeCoroutinesIgnore"))
    }

    private func file(_ name: String) throws -> String {
        let notice = ApiTypeSchema.object(typeName: "Notice", properties: [.string("text")])
        let watch = ApiOperation.get(
            name: "watch",
            path: .relative("/watch"),
            security: .unsecured,
            events: .eventStream(events: [ApiStreamEvent("posted", notice.asRef)]),
        )
        let package = ApiPackage(
            name: "Streams",
            targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [watch], references: [notice])])],
        )
        let files = try KotlinApiPackageGenerator(package: package).generatedFiles()
        return try #require(files.first { $0.relativePath.hasSuffix("/\(name)") }?.contents)
    }
}
