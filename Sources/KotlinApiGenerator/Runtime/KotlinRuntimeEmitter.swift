import Foundation
import GeneratorBuilder

struct KotlinRuntimeEmitter {
    func kotlinCode(packageName: String? = nil) -> any Node {
        KotlinFileEmitter.renderNode(
            packageName: packageName,
            imports: [
                "com.rickclephas.kmp.nativecoroutines.NativeCoroutines",
                "com.rickclephas.kmp.nativecoroutines.NativeCoroutinesIgnore",
                "io.ktor.client.HttpClient",
                "io.ktor.client.network.sockets.SocketTimeoutException",
                "io.ktor.client.plugins.HttpTimeoutConfig",
                "io.ktor.client.plugins.expectSuccess",
                "io.ktor.client.plugins.onUpload",
                "io.ktor.client.plugins.timeout",
                "io.ktor.client.request.forms.MultiPartFormDataContent",
                "io.ktor.client.request.forms.formData",
                "io.ktor.client.request.HttpRequestBuilder",
                "io.ktor.client.request.header",
                "io.ktor.client.request.prepareRequest",
                "io.ktor.client.request.request",
                "io.ktor.client.request.setBody",
                "io.ktor.client.statement.bodyAsBytes",
                "io.ktor.client.statement.bodyAsChannel",
                "io.ktor.http.ContentType",
                "io.ktor.http.Headers",
                "io.ktor.http.HttpMethod",
                "io.ktor.http.content.ByteArrayContent",
                "io.ktor.http.contentType",
                "io.ktor.http.takeFrom",
                "io.ktor.util.reflect.TypeInfo",
                "io.ktor.utils.io.readAvailable",
                "kotlin.io.encoding.Base64",
                "kotlin.io.encoding.ExperimentalEncodingApi",
                "kotlin.time.Duration",
                "kotlin.time.Duration.Companion.seconds",
                "kotlin.time.Instant",
                "kotlin.coroutines.resume",
                "kotlinx.coroutines.CancellableContinuation",
                "kotlinx.coroutines.coroutineScope",
                "kotlinx.coroutines.suspendCancellableCoroutine",
                "kotlinx.coroutines.delay",
                "kotlinx.coroutines.launch",
                "kotlinx.coroutines.withTimeoutOrNull",
                "kotlinx.coroutines.channels.Channel",
                "kotlinx.coroutines.flow.Flow",
                "kotlinx.coroutines.flow.buffer",
                "kotlinx.coroutines.flow.channelFlow",
                "kotlinx.coroutines.flow.MutableSharedFlow",
                "kotlinx.coroutines.flow.SharedFlow",
                "kotlinx.coroutines.flow.flow",
                "kotlinx.serialization.ExperimentalSerializationApi",
                "kotlinx.serialization.KSerializer",
                "kotlinx.serialization.SerializationException",
                "kotlinx.serialization.Serializable",
                "kotlinx.serialization.descriptors.PrimitiveKind",
                "kotlinx.serialization.descriptors.PrimitiveSerialDescriptor",
                "kotlinx.serialization.descriptors.SerialDescriptor",
                "kotlinx.serialization.encoding.Decoder",
                "kotlinx.serialization.encoding.Encoder",
                "kotlinx.serialization.encodeToString",
                "kotlinx.datetime.LocalDate",
                "kotlinx.datetime.LocalTime",
                "kotlinx.serialization.json.Json",
                "kotlinx.serialization.json.JsonDecoder",
                "kotlinx.serialization.json.JsonEncoder"
            ],
            body: runtimeDeclaration,
        )
    }

    private var runtimeDeclaration: String {
        """
        sealed interface ApiRequestPath {
            data class Relative(
                val path: String,
            ) : ApiRequestPath

            data class Absolute(
                val url: String,
            ) : ApiRequestPath

            data class Runtime(
                val requestUrl: String,
            ) : ApiRequestPath
        }

        data class ApiFileContent(
            val bytes: ByteArray,
            val fileName: String? = null,
            val contentType: String = "application/octet-stream",
        ) {
            override fun equals(other: Any?): Boolean {
                if (this === other) return true
                if (other !is ApiFileContent) return false
                if (!bytes.contentEquals(other.bytes)) return false
                if (fileName != other.fileName) return false
                if (contentType != other.contentType) return false
                return true
            }

            override fun hashCode(): Int {
                var result = bytes.contentHashCode()
                result = 31 * result + (fileName?.hashCode() ?: 0)
                result = 31 * result + contentType.hashCode()
                return result
            }
        }

        data class ApiRequest(
            val method: String,
            val path: ApiRequestPath,
            val queryParameters: Map<String, String> = emptyMap(),
            val headers: Map<String, String> = emptyMap(),
            val body: Any? = null,
            val bodyType: TypeInfo? = null,
            val contentType: String? = null,
            val accept: String = "*/*",
        ) {
            override fun equals(other: Any?): Boolean {
                if (this === other) return true
                if (other !is ApiRequest) return false
                if (method != other.method) return false
                if (path != other.path) return false
                if (queryParameters != other.queryParameters) return false
                if (headers != other.headers) return false
                if (!bodyContentEquals(other.body)) return false
                if (bodyType != other.bodyType) return false
                if (contentType != other.contentType) return false
                if (accept != other.accept) return false
                return true
            }

            override fun hashCode(): Int {
                var result = method.hashCode()
                result = 31 * result + path.hashCode()
                result = 31 * result + queryParameters.hashCode()
                result = 31 * result + headers.hashCode()
                result = 31 * result + bodyContentHashCode()
                result = 31 * result + (bodyType?.hashCode() ?: 0)
                result = 31 * result + (contentType?.hashCode() ?: 0)
                result = 31 * result + accept.hashCode()
                return result
            }

            private fun bodyContentEquals(otherBody: Any?): Boolean {
                val currentBody = body
                return if (currentBody is ByteArray && otherBody is ByteArray) {
                    currentBody.contentEquals(otherBody)
                } else {
                    currentBody == otherBody
                }
            }

            private fun bodyContentHashCode(): Int {
                val currentBody = body
                return if (currentBody is ByteArray) {
                    currentBody.contentHashCode()
                } else {
                    currentBody?.hashCode() ?: 0
                }
            }
        }

        interface ApiRequestConvertible {
            fun toApiRequest(): ApiRequest
        }

        data class ApiResponse(
            val statusCode: Int,
            val headers: Map<String, List<String>> = emptyMap(),
            val body: ByteArray? = null,
            val mimeType: String? = null,
        ) {
            val is200: Boolean get() = statusCode == 200
            val is201: Boolean get() = statusCode == 201
            val is20x: Boolean get() = statusCode in 200..299
            val is304: Boolean get() = statusCode == 304
            val is400: Boolean get() = statusCode == 400
            val is401: Boolean get() = statusCode == 401
            val is403: Boolean get() = statusCode == 403
            val is404: Boolean get() = statusCode == 404
            val is50x: Boolean get() = statusCode in 500..599

            override fun equals(other: Any?): Boolean {
                if (this === other) return true
                if (other !is ApiResponse) return false
                if (statusCode != other.statusCode) return false
                if (headers != other.headers) return false
                if (mimeType != other.mimeType) return false
                val otherBody = other.body
                if (body == null) {
                    if (otherBody != null) return false
                } else if (otherBody == null || !body.contentEquals(otherBody)) return false
                return true
            }

            override fun hashCode(): Int {
                var result = statusCode
                result = 31 * result + headers.hashCode()
                result = 31 * result + (mimeType?.hashCode() ?: 0)
                result = 31 * result + (body?.contentHashCode() ?: 0)
                return result
            }
        }

        data class ApiOperationResult<T>(
            val value: T,
            val response: ApiResponse,
        ) {
            override fun equals(other: Any?): Boolean {
                if (this === other) return true
                if (other !is ApiOperationResult<*>) return false
                if (!valueContentEquals(other.value)) return false
                if (response != other.response) return false
                return true
            }

            override fun hashCode(): Int {
                var result = valueContentHashCode()
                result = 31 * result + response.hashCode()
                return result
            }

            private fun valueContentEquals(otherValue: Any?): Boolean {
                val currentValue = value
                return if (currentValue is ByteArray && otherValue is ByteArray) {
                    currentValue.contentEquals(otherValue)
                } else {
                    currentValue == otherValue
                }
            }

            private fun valueContentHashCode(): Int {
                val currentValue = value
                return if (currentValue is ByteArray) {
                    currentValue.contentHashCode()
                } else {
                    currentValue?.hashCode() ?: 0
                }
            }
        }

        @Serializable
        data class PagedResults<T>(
            val results: List<T>,
            val next: String? = null,
            val count: Int? = null,
        ) {
            val hasNext: Boolean get() = next != null && results.isNotEmpty()
        }

        @Serializable
        data class LocalizedData<T>(
            val values: Map<String, T>,
        )

        @Serializable
        data class DateInterval(
            val start: String,
            val end: String,
        )

        interface Identifiable<out ID> {
            val id: ID
        }

        @Serializable(with = PatchableValueSerializer::class)
        sealed class PatchableValue<out T> {
            data object Unmodified : PatchableValue<Nothing>()

            data class Modified<T>(
                val value: T?,
            ) : PatchableValue<T>()
        }

        @OptIn(ExperimentalSerializationApi::class)
        class PatchableValueSerializer<T>(
            private val valueSerializer: KSerializer<T>,
        ) : KSerializer<PatchableValue<T>> {
            override val descriptor: SerialDescriptor = valueSerializer.descriptor

            override fun deserialize(decoder: Decoder): PatchableValue<T> {
                val jsonDecoder =
                    decoder as? JsonDecoder
                        ?: throw SerializationException("PatchableValue can only be decoded from JSON")
                return if (jsonDecoder.decodeNotNullMark()) {
                    PatchableValue.Modified(jsonDecoder.decodeSerializableValue(valueSerializer))
                } else {
                    jsonDecoder.decodeNull()
                    PatchableValue.Modified(null)
                }
            }

            override fun serialize(encoder: Encoder, value: PatchableValue<T>) {
                val jsonEncoder =
                    encoder as? JsonEncoder
                        ?: throw SerializationException("PatchableValue can only be encoded to JSON")
                when (value) {
                    PatchableValue.Unmodified -> jsonEncoder.encodeNull()
                    is PatchableValue.Modified -> {
                        val modifiedValue = value.value
                        if (modifiedValue == null) {
                            jsonEncoder.encodeNull()
                        } else {
                            jsonEncoder.encodeSerializableValue(valueSerializer, modifiedValue)
                        }
                    }
                }
            }
        }

        data class ApiResponseType<T>(
            val typeName: String,
            val mimeType: String,
            val serializer: KSerializer<T>,
        )

        /** An event of a resumable event stream with the last event ID the server sent with or before it. */
        data class StreamMessage<out E>(
            val event: E,
            val id: String? = null,
        )

        /** A dispatched server-sent event, before its data is decoded. */
        data class ServerSentEvent(
            val event: String,
            val data: String,
            val id: String?,
        )

        /** Decodes a stream event's JSON data with the client's [BodyCodec]. */
        interface ServerSentEventDataDecoder {
            @NativeCoroutinesIgnore
            suspend fun <T> decode(
                data: String,
                responseType: ApiResponseType<T>,
            ): T
        }

        /**
         * Parses a `text/event-stream` body as defined by the WHATWG HTML specification.
         * The `retry` field is ignored because generated clients never reconnect on their own.
         */
        class ServerSentEventParser {
            private var line = ByteArray(256)
            private var lineLength = 0
            private var previousByteWasCarriageReturn = false
            private var isFirstLine = true
            private var eventType = ""
            private val data = StringBuilder()
            private var lastEventId = ""

            /** Parses the next [count] bytes of the body and returns the events they complete. */
            fun parse(
                bytes: ByteArray,
                count: Int = bytes.size,
            ): List<ServerSentEvent> {
                val events = mutableListOf<ServerSentEvent>()
                for (index in 0 until count) {
                    val byte = bytes[index]
                    when {
                        byte == LINE_FEED && previousByteWasCarriageReturn -> previousByteWasCarriageReturn = false
                        byte == LINE_FEED || byte == CARRIAGE_RETURN -> {
                            previousByteWasCarriageReturn = byte == CARRIAGE_RETURN
                            processLine(takeLine())?.let(events::add)
                        }
                        else -> {
                            previousByteWasCarriageReturn = false
                            appendToLine(byte)
                        }
                    }
                }
                return events
            }

            private fun appendToLine(byte: Byte) {
                if (lineLength == line.size) {
                    line = line.copyOf(line.size * 2)
                }
                line[lineLength++] = byte
            }

            private fun takeLine(): String {
                val text = line.decodeToString(0, lineLength)
                lineLength = 0
                if (isFirstLine) {
                    isFirstLine = false
                    return text.removePrefix("\\uFEFF")
                }
                return text
            }

            private fun processLine(text: String): ServerSentEvent? {
                if (text.isEmpty()) {
                    return dispatch()
                }
                if (text.startsWith(":")) {
                    return null
                }
                val colon = text.indexOf(':')
                val field = if (colon == -1) text else text.substring(0, colon)
                val value = if (colon == -1) "" else text.substring(colon + 1).removePrefix(" ")
                when (field) {
                    "event" -> eventType = value
                    "data" -> data.append(value).append('\\n')
                    "id" -> if ('\\u0000' !in value) lastEventId = value
                }
                return null
            }

            private fun dispatch(): ServerSentEvent? {
                if (data.isEmpty()) {
                    eventType = ""
                    return null
                }
                val event =
                    ServerSentEvent(
                        event = eventType.ifEmpty { "message" },
                        data = data.substring(0, data.length - 1),
                        id = lastEventId.ifEmpty { null },
                    )
                eventType = ""
                data.clear()
                return event
            }

            private companion object {
                const val LINE_FEED: Byte = 0x0A
                const val CARRIAGE_RETURN: Byte = 0x0D
            }
        }

        @OptIn(ExperimentalEncodingApi::class)
        object ByteArrayBase64Serializer : KSerializer<ByteArray> {
            override val descriptor: SerialDescriptor =
                PrimitiveSerialDescriptor("ByteArrayBase64", PrimitiveKind.STRING)

            override fun deserialize(decoder: Decoder): ByteArray =
                Base64.Default.decode(decoder.decodeString())

            override fun serialize(encoder: Encoder, value: ByteArray) {
                encoder.encodeString(Base64.Default.encode(value))
            }
        }

        fun interface ApiKeyProvider {
            @NativeCoroutinesIgnore
            suspend fun apiKey(): String?
        }

        /** Supplies the same API key, or none, to every request. */
        class StaticApiKeyProvider(
            private val apiKey: String?,
        ) : ApiKeyProvider {
            override suspend fun apiKey(): String? = apiKey
        }

        /**
         * Supplies the API key from a block, which Swift can write where it cannot implement [ApiKeyProvider]'s suspend function:
         * the block runs for each request that needs the key, and calls [ApiKeyCompletion.complete] once, from any thread.
         */
        class BlockApiKeyProvider(
            private val block: (completion: ApiKeyCompletion) -> Unit,
        ) : ApiKeyProvider {
            override suspend fun apiKey(): String? = suspendCancellableCoroutine { block(ApiKeyCompletion(it)) }
        }

        /** Completes a [BlockApiKeyProvider] call. Calls after the request completed or was cancelled are ignored. */
        class ApiKeyCompletion internal constructor(
            private val continuation: CancellableContinuation<String?>,
        ) {
            fun complete(apiKey: String?) {
                if (continuation.isActive) continuation.resume(apiKey)
            }
        }

        fun interface BaseUrlProvider {
            @NativeCoroutinesIgnore
            suspend fun baseUrl(): String
        }

        /** Supplies the same base URL to every request. */
        class StaticBaseUrlProvider(
            private val baseUrl: String,
        ) : BaseUrlProvider {
            override suspend fun baseUrl(): String = baseUrl
        }

        /**
         * Supplies the base URL from a block, which Swift can write where it cannot implement [BaseUrlProvider]'s suspend function:
         * the block runs for each request, and calls [BaseUrlCompletion.complete] once, from any thread.
         */
        class BlockBaseUrlProvider(
            private val block: (completion: BaseUrlCompletion) -> Unit,
        ) : BaseUrlProvider {
            override suspend fun baseUrl(): String = suspendCancellableCoroutine { block(BaseUrlCompletion(it)) }
        }

        /** Completes a [BlockBaseUrlProvider] call. Calls after the request completed or was cancelled are ignored. */
        class BaseUrlCompletion internal constructor(
            private val continuation: CancellableContinuation<String>,
        ) {
            fun complete(baseUrl: String) {
                if (continuation.isActive) continuation.resume(baseUrl)
            }
        }

        fun interface DefaultHttpHeaderProvider {
            @NativeCoroutinesIgnore
            suspend fun headers(): Map<String, String>
        }

        /** Supplies the same default headers to every request. */
        class StaticDefaultHttpHeaderProvider(
            private val headers: Map<String, String>,
        ) : DefaultHttpHeaderProvider {
            override suspend fun headers(): Map<String, String> = headers
        }

        /**
         * Supplies the default headers from a block, which Swift can write where it cannot implement [DefaultHttpHeaderProvider]'s suspend function:
         * the block runs for each request, and calls [DefaultHttpHeadersCompletion.complete] once, from any thread.
         */
        class BlockDefaultHttpHeaderProvider(
            private val block: (completion: DefaultHttpHeadersCompletion) -> Unit,
        ) : DefaultHttpHeaderProvider {
            override suspend fun headers(): Map<String, String> = suspendCancellableCoroutine { block(DefaultHttpHeadersCompletion(it)) }
        }

        /** Completes a [BlockDefaultHttpHeaderProvider] call. Calls after the request completed or was cancelled are ignored. */
        class DefaultHttpHeadersCompletion internal constructor(
            private val continuation: CancellableContinuation<Map<String, String>>,
        ) {
            fun complete(headers: Map<String, String>) {
                if (continuation.isActive) continuation.resume(headers)
            }
        }

        interface BodyCodec {
            @NativeCoroutinesIgnore
            suspend fun <T> decode(
                response: ApiResponse,
                responseType: ApiResponseType<T>,
            ): T
        }

        /** Decodes JSON bodies with the serializer of the operation's response type. */
        class JsonBodyCodec(
            private val json: Json = Json { ignoreUnknownKeys = true },
        ) : BodyCodec {
            override suspend fun <T> decode(
                response: ApiResponse,
                responseType: ApiResponseType<T>,
            ): T = json.decodeFromString(responseType.serializer, response.body?.decodeToString().orEmpty())
        }

        sealed class ApiError(message: String) : Exception(message) {
            data object ApiKeyRequired : ApiError("API key is required")
            data object InvalidUrl : ApiError("Invalid URL")
            data object RequestEncodingFailed : ApiError("Request encoding failed")
            data class UnexpectedStatusCode(val statusCode: Int) : ApiError("Unexpected HTTP status $statusCode")
        }

        fun interface ApiProgress {
            fun update(
                bytesSent: Long,
                totalBytes: Long?,
            )
        }

        data class MultipartBody(
            val parts: Map<String, Part> = emptyMap(),
            val additionalParts: List<Pair<String, Part>> = emptyList(),
        ) {
            data class Part(
                val fileName: String? = null,
                val contentType: String? = null,
                val bytes: ByteArray,
            ) {
                override fun equals(other: Any?): Boolean {
                    if (this === other) return true
                    if (other !is Part) return false
                    if (fileName != other.fileName) return false
                    if (contentType != other.contentType) return false
                    if (!bytes.contentEquals(other.bytes)) return false
                    return true
                }

                override fun hashCode(): Int {
                    var result = fileName?.hashCode() ?: 0
                    result = 31 * result + (contentType?.hashCode() ?: 0)
                    result = 31 * result + bytes.contentHashCode()
                    return result
                }

                companion object {
                    fun bytes(
                        bytes: ByteArray,
                        fileName: String? = null,
                        contentType: String? = null,
                    ): Part =
                        Part(
                            fileName = fileName,
                            contentType = contentType,
                            bytes = bytes,
                        )

                    fun text(
                        value: String,
                        fileName: String? = null,
                        contentType: String = "text/plain",
                    ): Part =
                        Part(
                            fileName = fileName,
                            contentType = contentType,
                            bytes = value.encodeToByteArray(),
                        )

                    fun <T> json(
                        value: T,
                        serializer: KSerializer<T>,
                        fileName: String? = null,
                        contentType: String = "application/json",
                        json: Json = Json,
                    ): Part =
                        Part(
                            fileName = fileName,
                            contentType = contentType,
                            bytes = json.encodeToString(serializer, value).encodeToByteArray(),
                        )
                }
            }
        }

        interface RestClient {
            @NativeCoroutines
            val errors: SharedFlow<ApiError>

            @NativeCoroutinesIgnore
            suspend fun apiKey(): String?

            @NativeCoroutinesIgnore
            suspend fun requireApiKey(): String

            @NativeCoroutinesIgnore
            suspend fun execute(
                request: ApiRequestConvertible,
                validStatusCodes: Set<Int>,
            ): ApiResponse

            @NativeCoroutinesIgnore
            suspend fun <T> execute(
                request: ApiRequestConvertible,
                responseType: ApiResponseType<T>,
                validStatusCodes: Set<Int>,
            ): ApiOperationResult<T>

            @NativeCoroutinesIgnore
            suspend fun <T> upload(
                request: ApiRequestConvertible,
                progress: ApiProgress?,
                responseType: ApiResponseType<T>,
                validStatusCodes: Set<Int>,
            ): ApiOperationResult<T>

            @NativeCoroutinesIgnore
            suspend fun upload(
                request: ApiRequestConvertible,
                progress: ApiProgress?,
                validStatusCodes: Set<Int>,
            ): ApiResponse

            @NativeCoroutinesIgnore
            suspend fun <T> postMultipart(
                request: ApiRequestConvertible,
                progress: ApiProgress?,
                responseType: ApiResponseType<T>,
                validStatusCodes: Set<Int>,
            ): ApiOperationResult<T>

            @NativeCoroutinesIgnore
            suspend fun postMultipart(
                request: ApiRequestConvertible,
                progress: ApiProgress?,
                validStatusCodes: Set<Int>,
            ): ApiResponse

            /**
             * Opens an event stream when the returned flow is collected, and closes it when the
             * collector stops. A non-success status throws before the first event.
             *
             * The default fails on collect, so clients written before event streams keep compiling.
             */
            @NativeCoroutinesIgnore
            fun <E : Any> eventStream(
                request: ApiRequestConvertible,
                validStatusCodes: Set<Int>,
                decodeEvent: suspend (event: ServerSentEvent, decoder: ServerSentEventDataDecoder) -> E?,
            ): Flow<StreamMessage<E>> =
                flow { throw UnsupportedOperationException("event streams need a RestClient that implements eventStream") }
        }

        class KtorRestClient(
            private val httpClient: HttpClient,
            private val baseUrlProvider: BaseUrlProvider,
            private val apiKeyProvider: ApiKeyProvider,
            private val bodyCodec: BodyCodec = JsonBodyCodec(),
            private val defaultHttpHeaderProvider: DefaultHttpHeaderProvider = DefaultHttpHeaderProvider { emptyMap() },
            private val errorFlow: MutableSharedFlow<ApiError> = MutableSharedFlow(extraBufferCapacity = 64),
            private val eventStreamIdleTimeout: Duration = 60.seconds,
        ) : RestClient {
            /**
             * Creates a client on the platform's default Ktor engine, such as Darwin on iOS, for Swift, which can neither
             * create an [HttpClient] nor omit arguments that have defaults. The client lives as long as the app.
             */
            constructor(
                baseUrlProvider: BaseUrlProvider,
                apiKeyProvider: ApiKeyProvider,
                defaultHttpHeaderProvider: DefaultHttpHeaderProvider,
            ) : this(HttpClient(), baseUrlProvider, apiKeyProvider, defaultHttpHeaderProvider = defaultHttpHeaderProvider)

            init {
                require(eventStreamIdleTimeout.inWholeMilliseconds >= 1) { "eventStreamIdleTimeout must be at least 1 millisecond" }
            }

            override val errors: SharedFlow<ApiError> = errorFlow

            override suspend fun apiKey(): String? = apiKeyProvider.apiKey()?.takeIf { it.isNotBlank() }

            override suspend fun requireApiKey(): String = apiKey() ?: throwError(ApiError.ApiKeyRequired)

            override suspend fun execute(
                request: ApiRequestConvertible,
                validStatusCodes: Set<Int>,
            ): ApiResponse = executeRaw(request.toApiRequest(), validStatusCodes)

            override suspend fun <T> execute(
                request: ApiRequestConvertible,
                responseType: ApiResponseType<T>,
                validStatusCodes: Set<Int>,
            ): ApiOperationResult<T> {
                val response = executeRaw(request.toApiRequest(), validStatusCodes)
                return ApiOperationResult(bodyCodec.decode(response, responseType), response)
            }

            override suspend fun upload(
                request: ApiRequestConvertible,
                progress: ApiProgress?,
                validStatusCodes: Set<Int>,
            ): ApiResponse = executeRaw(request.toApiRequest(), validStatusCodes, progress)

            override suspend fun <T> upload(
                request: ApiRequestConvertible,
                progress: ApiProgress?,
                responseType: ApiResponseType<T>,
                validStatusCodes: Set<Int>,
            ): ApiOperationResult<T> {
                val response = upload(request, progress, validStatusCodes)
                return ApiOperationResult(bodyCodec.decode(response, responseType), response)
            }

            override suspend fun postMultipart(
                request: ApiRequestConvertible,
                progress: ApiProgress?,
                validStatusCodes: Set<Int>,
            ): ApiResponse = executeRaw(request.toApiRequest(), validStatusCodes, progress)

            override suspend fun <T> postMultipart(
                request: ApiRequestConvertible,
                progress: ApiProgress?,
                responseType: ApiResponseType<T>,
                validStatusCodes: Set<Int>,
            ): ApiOperationResult<T> {
                val response = postMultipart(request, progress, validStatusCodes)
                return ApiOperationResult(bodyCodec.decode(response, responseType), response)
            }

            override fun <E : Any> eventStream(
                request: ApiRequestConvertible,
                validStatusCodes: Set<Int>,
                decodeEvent: suspend (event: ServerSentEvent, decoder: ServerSentEventDataDecoder) -> E?,
            ): Flow<StreamMessage<E>> =
                // Ktor runs the response block on the engine's dispatcher on native and JS, where a plain
                // flow must not emit, so events go through a channel without a buffer.
                channelFlow {
                    try {
                        val apiRequest = request.toApiRequest()
                        coroutineScope {
                            // The read loop times out idle reads, and this timer the wait for the response headers.
                            val headersTimeout =
                                launch {
                                    delay(eventStreamIdleTimeout)
                                    throw SocketTimeoutException("Event stream received no response headers for $eventStreamIdleTimeout")
                                }
                            httpClient
                                .prepareRequest {
                                    configure(apiRequest)
                                    // A stream is long-lived, and engines time out idle reads differently (OkHttp after
                                    // 10 seconds, some engines never), so this client enforces the idle timeout instead.
                                    timeout {
                                        requestTimeoutMillis = HttpTimeoutConfig.INFINITE_TIMEOUT_MS
                                        socketTimeoutMillis = HttpTimeoutConfig.INFINITE_TIMEOUT_MS
                                    }
                                }.execute { response ->
                                    headersTimeout.cancel()
                                    val statusCode = response.status.value
                                    if (statusCode !in validStatusCodes) {
                                        throwError(ApiError.UnexpectedStatusCode(statusCode))
                                    }
                                    val headers = response.headers.entries().associate { it.key to it.value }
                                    val dataDecoder =
                                        object : ServerSentEventDataDecoder {
                                            override suspend fun <T> decode(
                                                data: String,
                                                responseType: ApiResponseType<T>,
                                            ): T =
                                                bodyCodec.decode(
                                                    ApiResponse(
                                                        statusCode = statusCode,
                                                        headers = headers,
                                                        body = data.encodeToByteArray(),
                                                        mimeType = responseType.mimeType,
                                                    ),
                                                    responseType,
                                                )
                                        }
                                    val parser = ServerSentEventParser()
                                    val channel = response.bodyAsChannel()
                                    val buffer = ByteArray(8192)
                                    while (true) {
                                        val count =
                                            withTimeoutOrNull(eventStreamIdleTimeout) { channel.readAvailable(buffer, 0, buffer.size) }
                                                ?: throw SocketTimeoutException("Event stream received no data for $eventStreamIdleTimeout")
                                        if (count == -1) break
                                        for (event in parser.parse(buffer, count)) {
                                            decodeEvent(event, dataDecoder)?.let { send(StreamMessage(it, event.id)) }
                                        }
                                    }
                                }
                        }
                    } catch (failure: Throwable) {
                        // Closing instead of throwing delivers the events sent before the failure first.
                        close(failure)
                    }
                }.buffer(Channel.RENDEZVOUS)

            private suspend fun executeRaw(
                apiRequest: ApiRequest,
                validStatusCodes: Set<Int>,
                progress: ApiProgress? = null,
            ): ApiResponse {
                val ktorResponse = httpClient.request { configure(apiRequest, progress) }
                val statusCode = ktorResponse.status.value
                if (statusCode !in validStatusCodes) {
                    throwError(ApiError.UnexpectedStatusCode(statusCode))
                }
                return ApiResponse(
                    statusCode = statusCode,
                    headers = ktorResponse.headers.entries().associate { it.key to it.value },
                    mimeType = ktorResponse.headers["Content-Type"],
                    body = ktorResponse.bodyAsBytes(),
                )
            }

            private suspend fun HttpRequestBuilder.configure(
                apiRequest: ApiRequest,
                progress: ApiProgress? = null,
            ) {
                val effectiveHeaders = defaultHttpHeaderProvider.headers() + apiRequest.headers
                expectSuccess = false
                method = HttpMethod(apiRequest.method)
                url.takeFrom(resolveUrl(apiRequest.path))
                for ((name, value) in apiRequest.queryParameters) {
                    url.parameters.append(name, value)
                }
                for ((name, value) in effectiveHeaders) {
                    header(name, value)
                }
                if (effectiveHeaders.keys.none { it.equals("Accept", ignoreCase = true) }) {
                    header("Accept", apiRequest.accept)
                }
                progress?.let { uploadProgress ->
                    onUpload { bytesSent, totalBytes ->
                        uploadProgress.update(bytesSent, totalBytes)
                    }
                }
                applyBody(apiRequest)
            }

            private suspend fun throwError(error: ApiError): Nothing {
                errorFlow.emit(error)
                throw error
            }

            private suspend fun resolveUrl(path: ApiRequestPath): String =
                when (path) {
                    is ApiRequestPath.Absolute -> path.url
                    is ApiRequestPath.Runtime -> path.requestUrl
                    is ApiRequestPath.Relative -> baseUrlProvider.baseUrl().trimEnd('/') + "/" + path.path.trimStart('/')
                }

            @OptIn(ExperimentalEncodingApi::class)
            private fun HttpRequestBuilder.applyBody(request: ApiRequest) {
                request.contentType?.let { contentType(ContentType.parse(it)) }
                when (val body = request.body) {
                    null -> Unit
                    is ByteArray ->
                        if (request.bodyType != null) {
                            setBody(
                                ByteArrayContent(
                                    ("\\\"" + Base64.Default.encode(body) + "\\\"").encodeToByteArray(),
                                    ContentType.parse(request.contentType ?: "application/json"),
                                ),
                            )
                        } else {
                            setBody(
                                ByteArrayContent(
                                    body,
                                    ContentType.parse(request.contentType ?: "application/octet-stream"),
                                ),
                            )
                        }
                    is ApiFileContent -> setBody(ByteArrayContent(body.bytes, ContentType.parse(body.contentType)))
                    is MultipartBody ->
                        setBody(
                            MultiPartFormDataContent(
                                formData {
                                    (body.parts.toList() + body.additionalParts).forEach { (name, value) ->
                                        val partHeaders =
                                            Headers.build {
                                                append(
                                                    "Content-Disposition",
                                                    buildString {
                                                        append("form-data; name=\\"")
                                                        append(name.toMultipartHeaderValue())
                                                        append("\\"")
                                                        value.fileName?.let {
                                                            append("; filename=\\"")
                                                            append(it.toMultipartHeaderValue())
                                                            append("\\"")
                                                        }
                                                    },
                                                )
                                                value.contentType?.let { append("Content-Type", it) }
                                            }
                                        append(
                                            key = name,
                                            value = value.bytes,
                                            headers = partHeaders,
                                        )
                                    }
                                },
                            ),
                        )
                    else -> request.bodyType?.let { setBody(body, it) } ?: setBody(body)
                }
            }
        }

        fun Any?.toApiFormValue(): String =
            when (this) {
                null -> ""
                is Iterable<*> -> joinToString(",") { it.toApiFormValue() }
                is Array<*> -> joinToString(",") { it.toApiFormValue() }
                is Instant -> toApiDateTimeValue()
                is LocalDate -> toString()
                is LocalTime -> toString()
                is Boolean -> toString()
                else -> toString()
            }

        private fun Instant.toApiDateTimeValue(): String =
            toString()

        fun Any?.toApiPathSegment(): String = encodeURLPathPart(toApiFormValue())

        private fun encodeURLPathPart(value: String): String =
            buildString {
                for (byte in value.encodeToByteArray()) {
                    val code = byte.toInt().and(0xff)
                    val char = code.toChar()
                    when {
                        char in 'A'..'Z' || char in 'a'..'z' || char in '0'..'9' || char in "-._~" -> append(char)
                        else -> {
                            append('%')
                            append(code.toString(16).uppercase().padStart(2, '0'))
                        }
                    }
                }
            }

        fun Map<String, String>.toCookieHeader(): String? =
            entries
                .sortedBy { it.key }
                .joinToString("; ") { (name, value) ->
                    "${name.toApiPathSegment()}=${value.toApiPathSegment()}"
                }.takeIf { it.isNotBlank() }

        private fun String.toMultipartHeaderValue(): String =
            replace("\\\\", "\\\\\\\\")
                .replace("\\"", "\\\\\\"")
                .replace("\\r", "%0D")
                .replace("\\n", "%0A")
        """
    }
}
