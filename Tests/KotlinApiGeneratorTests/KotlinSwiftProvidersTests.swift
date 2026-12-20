import GeneratorBuilder
@testable import KotlinApiGenerator
import Testing

/// Swift cannot implement Kotlin suspend functions, so it cannot implement the runtime's providers, and Swift sees
/// no default arguments, so it cannot create a client from an `HttpClient`. The runtime supplies both for Swift.
struct KotlinSwiftProvidersTests {
    private let runtime = KotlinRuntimeEmitter().kotlinCode(packageName: "com.example.api").toString()

    @Test(arguments: [
        (provider: "ApiKeyProvider", function: "apiKey", value: "apiKey", type: "String?", completion: "ApiKeyCompletion"),
        (provider: "BaseUrlProvider", function: "baseUrl", value: "baseUrl", type: "String", completion: "BaseUrlCompletion"),
        (
            provider: "DefaultHttpHeaderProvider",
            function: "headers",
            value: "headers",
            type: "Map<String, String>",
            completion: "DefaultHttpHeadersCompletion",
        )
    ])
    func `swift supplies providers as a value or a block`(provider: String, function: String, value: String, type: String, completion: String) {
        #expect(runtime.contains("""
        class Static\(provider)(
            private val \(value): \(type),
        ) : \(provider) {
            override suspend fun \(function)(): \(type) = \(value)
        }
        """))
        #expect(runtime.contains("""
        class Block\(provider)(
            private val block: (completion: \(completion)) -> Unit,
        ) : \(provider) {
            override suspend fun \(function)(): \(type) = suspendCancellableCoroutine { block(\(completion)(it)) }
        }
        """))
        #expect(runtime.contains("""
        class \(completion) internal constructor(
            private val continuation: CancellableContinuation<\(type)>,
        ) {
            fun complete(\(value): \(type)) {
                if (continuation.isActive) continuation.resume(\(value))
            }
        }
        """))
    }

    @Test func `swift creates a client from its providers alone`() {
        #expect(runtime.contains("""
            constructor(
                baseUrlProvider: BaseUrlProvider,
                apiKeyProvider: ApiKeyProvider,
                defaultHttpHeaderProvider: DefaultHttpHeaderProvider,
            ) : this(HttpClient(), baseUrlProvider, apiKeyProvider, defaultHttpHeaderProvider = defaultHttpHeaderProvider)
        """))
    }
}
