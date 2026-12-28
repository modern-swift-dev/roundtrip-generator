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
                "io.ktor.client.call.body",
                "io.ktor.client.plugins.websocket.DefaultClientWebSocketSession",
                "io.ktor.client.plugins.websocket.WebSockets",
                "io.ktor.http.URLBuilder",
                "io.ktor.http.URLProtocol",
                "io.ktor.http.Url",
                "io.ktor.http.isSecure",
                "io.ktor.websocket.CloseReason",
                "io.ktor.websocket.Frame",
                "io.ktor.websocket.close",
                "io.ktor.websocket.readText",
                "io.ktor.client.network.sockets.SocketTimeoutException",
                "io.ktor.client.plugins.HttpResponseRedirectEvent",
                "io.ktor.client.plugins.HttpTimeoutConfig",
                "io.ktor.client.plugins.expectSuccess",
                "io.ktor.client.plugins.onUpload",
                "io.ktor.client.plugins.timeout",
                "io.ktor.client.request.forms.MultiPartFormDataContent",
                "io.ktor.client.request.forms.formData",
                "io.ktor.client.request.HttpRequestBuilder",
                "io.ktor.client.request.HttpSendPipeline",
                "io.ktor.client.request.header",
                "io.ktor.client.request.prepareRequest",
                "io.ktor.client.request.request",
                "io.ktor.client.request.setBody",
                "io.ktor.client.statement.HttpResponse",
                "io.ktor.client.statement.bodyAsBytes",
                "io.ktor.client.statement.bodyAsChannel",
                "io.ktor.http.ContentType",
                "io.ktor.http.Headers",
                "io.ktor.http.HttpMethod",
                "io.ktor.http.content.ByteArrayContent",
                "io.ktor.http.contentType",
                "io.ktor.http.takeFrom",
                "io.ktor.util.AttributeKey",
                "io.ktor.utils.io.readAvailable",
                "kotlin.io.encoding.Base64",
                "kotlin.io.encoding.ExperimentalEncodingApi",
                "kotlin.time.Duration",
                "kotlin.time.Duration.Companion.seconds",
                "kotlin.time.Instant",
                "kotlin.coroutines.resume",
                "kotlinx.coroutines.CancellableContinuation",
                "kotlinx.coroutines.CancellationException",
                "kotlinx.coroutines.CompletableDeferred",
                "kotlinx.coroutines.cancel",
                "kotlinx.coroutines.currentCoroutineContext",
                "kotlinx.coroutines.ensureActive",
                "kotlinx.coroutines.flow.receiveAsFlow",
                "kotlinx.coroutines.job",
                "kotlinx.coroutines.sync.Mutex",
                "kotlinx.coroutines.sync.withLock",
                "kotlinx.coroutines.coroutineScope",
                "kotlinx.coroutines.suspendCancellableCoroutine",
                "kotlinx.coroutines.delay",
                "kotlinx.coroutines.launch",
                "kotlinx.coroutines.withTimeoutOrNull",
                "kotlinx.coroutines.channels.BufferOverflow",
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
                "kotlinx.serialization.descriptors.elementNames",
                "kotlinx.serialization.encoding.Decoder",
                "kotlinx.serialization.encoding.Encoder",
                "kotlinx.serialization.encodeToString",
                "kotlinx.datetime.LocalDate",
                "kotlinx.datetime.LocalTime",
                "kotlinx.serialization.json.Json",
                "kotlinx.serialization.json.JsonDecoder",
                "kotlinx.serialization.json.JsonEncoder",
                "kotlinx.serialization.json.JsonObject",
                "kotlinx.serialization.json.JsonPrimitive",
                "kotlinx.serialization.serializer"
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

            /**
             * The `next` value of a page, resolved against the base URL. When it leaves the base URL's origin, the
             * request carries neither the default headers nor the operation's, so no credentials go to another server.
             */
            data class NextPage(
                val next: String,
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
            /** Encodes [body] as JSON. A body without one is sent as it is. */
            val bodyType: KSerializer<Any?>? = null,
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
                if (!body.apiContentEquals(other.body)) return false
                if (bodyType?.descriptor != other.bodyType?.descriptor) return false
                if (contentType != other.contentType) return false
                if (accept != other.accept) return false
                return true
            }

            override fun hashCode(): Int {
                var result = method.hashCode()
                result = 31 * result + path.hashCode()
                result = 31 * result + queryParameters.hashCode()
                result = 31 * result + headers.hashCode()
                result = 31 * result + body.apiContentHashCode()
                result = 31 * result + (bodyType?.descriptor?.hashCode() ?: 0)
                result = 31 * result + (contentType?.hashCode() ?: 0)
                result = 31 * result + accept.hashCode()
                return result
            }
        }

        \(kotlinContentEqualityRuntime)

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
                if (!value.apiContentEquals(other.value)) return false
                if (response != other.response) return false
                return true
            }

            override fun hashCode(): Int {
                var result = value.apiContentHashCode()
                result = 31 * result + response.hashCode()
                return result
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

        inline fun <reified T> apiBodySerializer(): KSerializer<Any?> = apiBodySerializer(serializer<T>())

        @Suppress("UNCHECKED_CAST")
        fun apiBodySerializer(serializer: KSerializer<*>): KSerializer<Any?> = serializer as KSerializer<Any?>

        /** A time in a serializable class, which is `HH:mm:ss` in JSON. */
        typealias ApiLocalTime =
            @Serializable(with = LocalTimeSerializer::class)
            LocalTime

        object LocalTimeSerializer : KSerializer<LocalTime> {
            override val descriptor: SerialDescriptor =
                PrimitiveSerialDescriptor("ApiLocalTime", PrimitiveKind.STRING)

            override fun deserialize(decoder: Decoder): LocalTime = LocalTime.parse(decoder.decodeString())

            override fun serialize(encoder: Encoder, value: LocalTime) {
                encoder.encodeString(value.toApiTimeValue())
            }
        }

        /** Always has the seconds, which `toString()` leaves out of a whole minute. */
        private fun LocalTime.toApiTimeValue(): String =
            listOf(hour, minute, second).joinToString(":") { it.toString().padStart(2, '0') }

        /** Binary data in a serializable class, which is base64 in JSON. */
        typealias Base64ByteArray =
            @Serializable(with = ByteArrayBase64Serializer::class)
            ByteArray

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

            /** The value of the header [name] is not printable ASCII, which servers would not all read as it was sent. */
            data class InvalidHeaderValue(val name: String) : ApiError("The value of the header $name is not printable ASCII")

            /** The multipart body has no part [name], which the operation requires. */
            data class MissingRequiredPart(val name: String) : ApiError("The required multipart part $name is missing")

            /** The server answered with a status the operation does not accept. [response] carries its headers and, when it could be read, its body. */
            data class UnexpectedStatusCode(val statusCode: Int, val response: ApiResponse? = null) : ApiError("Unexpected HTTP status $statusCode")
        }

        /**
         * A message channel opened by an accepted WebSocket handshake: it sends client messages, delivers server
         * messages through [incoming] and closes. Clients never reconnect on their own.
         */
        interface MessageChannel<C : Any, S : Any> {
            /**
             * The server messages, in the order they arrived; collect it once. It completes when either side closes
             * the channel with `1000`, and fails with [MessageChannelClosedException] on any other close code or a
             * connection failure. Messages wait in a bounded buffer until collected; a full buffer closes with `1008`.
             */
            @NativeCoroutines
            val incoming: Flow<S>

            /**
             * Sends a client message. Concurrent sends go out in the order they were made.
             * Throws [MessageChannelClosedException] once the channel is closed.
             */
            @NativeCoroutines
            suspend fun send(message: C)

            /** Closes the channel with `1000`, which completes [incoming]. */
            fun close()
        }

        /** Ends a message channel with its close [code] and [reason]; a connection failure carries `1006`. */
        class MessageChannelClosedException(
            val code: Int,
            val reason: String,
            cause: Throwable? = null,
        ) : Exception(if (reason.isEmpty()) "Message channel closed with code $code" else "Message channel closed with code $code: $reason", cause)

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
            /** Returns this body, or throws [ApiError.MissingRequiredPart] for the first of [names] it has no part for. */
            fun requireParts(vararg names: String): MultipartBody {
                val missing = names.firstOrNull { name -> name !in parts && additionalParts.none { it.first == name } }
                if (missing != null) throw ApiError.MissingRequiredPart(missing)
                return this
            }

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

            /**
             * Opens a message channel and returns it once the server accepts the WebSocket handshake. A refused
             * handshake throws [ApiError.UnexpectedStatusCode] when the engine reports its status.
             *
             * The default throws, so clients written before message channels keep compiling.
             */
            @NativeCoroutinesIgnore
            suspend fun <C : Any, S : Any> messageChannel(
                request: ApiRequestConvertible,
                validStatusCodes: Set<Int>,
                clientMessageSerializer: KSerializer<C>,
                serverMessageSerializer: KSerializer<S>,
            ): MessageChannel<C, S> = throw UnsupportedOperationException("message channels need a RestClient that implements messageChannel")
        }

        class KtorRestClient(
            private val httpClient: HttpClient,
            private val baseUrlProvider: BaseUrlProvider,
            private val apiKeyProvider: ApiKeyProvider,
            private val bodyCodec: BodyCodec = JsonBodyCodec(),
            private val defaultHttpHeaderProvider: DefaultHttpHeaderProvider = DefaultHttpHeaderProvider { emptyMap() },
            private val errorFlow: MutableSharedFlow<ApiError> = MutableSharedFlow(extraBufferCapacity = 64, onBufferOverflow = BufferOverflow.DROP_OLDEST),
            private val eventStreamIdleTimeout: Duration = 60.seconds,
            private val maxChannelMessageSize: Int = 1_048_576,
            private val channelMessageBufferSize: Int = 64,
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
                require(maxChannelMessageSize >= 1) { "maxChannelMessageSize must be at least 1 byte" }
                require(channelMessageBufferSize >= 1) { "channelMessageBufferSize must be at least 1 message" }
                RequestRedirects.watch(httpClient)
            }

            // A copy of the client that shares its engine and adds WebSockets, so callers need not install the plugin.
            // Closing the original does not close the copy, so the copy ends with it.
            private val webSocketClient: HttpClient by lazy {
                val client = httpClient.config { install(WebSockets) }
                RequestRedirects.watch(client)
                httpClient.coroutineContext.job.invokeOnCompletion { client.cancel() }
                client
            }

            override val errors: SharedFlow<ApiError> = errorFlow

            override suspend fun apiKey(): String? = apiKeyProvider.apiKey()?.takeIf { it.isNotBlank() }

            override suspend fun requireApiKey(): String = apiKey() ?: publishingErrors { throw ApiError.ApiKeyRequired }

            override suspend fun execute(
                request: ApiRequestConvertible,
                validStatusCodes: Set<Int>,
            ): ApiResponse = executeRaw(request, validStatusCodes)

            override suspend fun <T> execute(
                request: ApiRequestConvertible,
                responseType: ApiResponseType<T>,
                validStatusCodes: Set<Int>,
            ): ApiOperationResult<T> {
                val response = executeRaw(request, validStatusCodes)
                return ApiOperationResult(bodyCodec.decode(response, responseType), response)
            }

            override suspend fun upload(
                request: ApiRequestConvertible,
                progress: ApiProgress?,
                validStatusCodes: Set<Int>,
            ): ApiResponse = executeRaw(request, validStatusCodes, progress)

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
            ): ApiResponse = executeRaw(request, validStatusCodes, progress)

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
                                        val body = withTimeoutOrNull(eventStreamIdleTimeout) { response.bodyAsBytes() }
                                        throw ApiError.UnexpectedStatusCode(statusCode, response.toApiResponse(body))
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
                                        if (count == -1) {
                                            // A connection that failed between two reads also reads as -1, with its cause set.
                                            channel.closedCause?.let { throw it }
                                            break
                                        }
                                        for (event in parser.parse(buffer, count)) {
                                            decodeEvent(event, dataDecoder)?.let { send(StreamMessage(it, event.id)) }
                                        }
                                    }
                                }
                        }
                    } catch (failure: Throwable) {
                        if (failure is ApiError) errorFlow.emit(failure)
                        // Closing instead of throwing delivers the events sent before the failure first.
                        close(failure)
                    }
                }.buffer(Channel.RENDEZVOUS)

            override suspend fun <C : Any, S : Any> messageChannel(
                request: ApiRequestConvertible,
                validStatusCodes: Set<Int>,
                clientMessageSerializer: KSerializer<C>,
                serverMessageSerializer: KSerializer<S>,
            ): MessageChannel<C, S> =
                publishingErrors {
                    val apiRequest = request.toApiRequest()
                    val opened = CompletableDeferred<MessageChannel<C, S>>()
                    // The connection outlives this call, so it runs in the client's scope until the channel ends.
                    val connection =
                        webSocketClient.launch {
                            try {
                                webSocketClient
                                    .prepareRequest {
                                        configure(apiRequest)
                                        url.protocol = if (url.protocol.isSecure()) URLProtocol.WSS else URLProtocol.WS
                                        // An open channel has no idle timeout: servers ping it and engines answer.
                                        timeout {
                                            requestTimeoutMillis = HttpTimeoutConfig.INFINITE_TIMEOUT_MS
                                            socketTimeoutMillis = HttpTimeoutConfig.INFINITE_TIMEOUT_MS
                                        }
                                    }.execute { response ->
                                        val statusCode = response.status.value
                                        if (statusCode !in validStatusCodes) {
                                            // Darwin keeps a refused handshake open until its response is cancelled.
                                            response.cancel()
                                            opened.completeExceptionally(ApiError.UnexpectedStatusCode(statusCode, response.toApiResponse(body = null)))
                                            return@execute
                                        }
                                        val channel =
                                            KtorMessageChannel(
                                                session = response.body<DefaultClientWebSocketSession>(),
                                                clientMessageSerializer = clientMessageSerializer,
                                                serverMessageSerializer = serverMessageSerializer,
                                                maxMessageSize = maxChannelMessageSize,
                                                bufferSize = channelMessageBufferSize,
                                            )
                                        opened.complete(channel)
                                        channel.receiveUntilClosed()
                                    }
                            } catch (failure: CancellationException) {
                                throw failure
                            } catch (failure: Throwable) {
                                opened.completeExceptionally(failure)
                            }
                        }
                    // The connection never starts when the HttpClient is closed.
                    connection.invokeOnCompletion { cause ->
                        opened.completeExceptionally(MessageChannelClosedException(1006, "The connection was cancelled", cause))
                    }
                    try {
                        opened.await()
                    } catch (failure: Throwable) {
                        connection.cancel()
                        throw failure
                    }
                }

            private suspend fun executeRaw(
                request: ApiRequestConvertible,
                validStatusCodes: Set<Int>,
                progress: ApiProgress? = null,
            ): ApiResponse =
                publishingErrors {
                    val apiRequest = request.toApiRequest()
                    val ktorResponse = httpClient.request { configure(apiRequest, progress) }
                    val response = ktorResponse.toApiResponse(ktorResponse.bodyAsBytes())
                    if (response.statusCode !in validStatusCodes) throw ApiError.UnexpectedStatusCode(response.statusCode, response)
                    response
                }

            private fun HttpResponse.toApiResponse(body: ByteArray?): ApiResponse =
                ApiResponse(
                    statusCode = status.value,
                    headers = headers.entries().associate { it.key to it.value },
                    mimeType = headers["Content-Type"],
                    body = body,
                )

            private suspend fun HttpRequestBuilder.configure(
                apiRequest: ApiRequest,
                progress: ApiProgress? = null,
            ) {
                expectSuccess = false
                attributes.put(RequestRedirects.key, RequestRedirects())
                method = HttpMethod(apiRequest.method)
                val resolvedUrl = resolveUrl(apiRequest.path)
                url.takeFrom(resolvedUrl)
                val effectiveHeaders =
                    if (apiRequest.path !is ApiRequestPath.NextPage || resolvedUrl.hasOriginOf(baseUrl())) {
                        defaultHttpHeaderProvider.headers().filterKeys { name ->
                            apiRequest.headers.keys.none { it.equals(name, ignoreCase = true) }
                        } + apiRequest.headers
                    } else {
                        emptyMap()
                    }
                for ((name, value) in apiRequest.queryParameters) {
                    url.parameters.append(name, value)
                }
                for ((name, value) in effectiveHeaders) {
                    if (!value.isHeaderValue()) throw ApiError.InvalidHeaderValue(name)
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

            /** Runs a call and publishes the [ApiError] it fails with. */
            private suspend fun <T> publishingErrors(call: suspend () -> T): T =
                try {
                    call()
                } catch (error: ApiError) {
                    errorFlow.emit(error)
                    throw error
                }

            private suspend fun resolveUrl(path: ApiRequestPath): Url =
                when (path) {
                    is ApiRequestPath.Absolute -> Url(path.url)
                    is ApiRequestPath.Runtime -> Url(path.requestUrl)
                    is ApiRequestPath.Relative -> Url(baseUrlProvider.baseUrl().trimEnd('/') + "/" + path.path.trimStart('/'))
                    is ApiRequestPath.NextPage -> URLBuilder(baseUrl()).takeFrom(path.next).build()
                }

            private suspend fun baseUrl(): Url = resolveUrl(ApiRequestPath.Relative(""))

            @OptIn(ExperimentalEncodingApi::class)
            private fun HttpRequestBuilder.applyBody(request: ApiRequest) {
                request.contentType?.let { contentType(ContentType.parse(it)) }
                request.bodyType?.let { serializer ->
                    // Encoded here, because the app's HttpClient may have no JSON plugin, and one sends a bare string without quotes.
                    val json = requestBodyJson.encodeToString(serializer, request.body).encodeToByteArray()
                    return setBody(ByteArrayContent(json, ContentType.parse(request.contentType ?: "application/json")))
                }
                when (val body = request.body) {
                    null -> Unit
                    is ByteArray -> setBody(ByteArrayContent(body, ContentType.parse(request.contentType ?: "application/octet-stream")))
                    is ApiFileContent -> setBody(ByteArrayContent(body.bytes, ContentType.parse(body.contentType)))
                    is MultipartBody ->
                        setBody(
                            MultiPartFormDataContent(
                                formData {
                                    (body.parts.toList() + body.additionalParts).forEach { (name, value) ->
                                        val partHeaders =
                                            Headers.build {
                                                // Ktor writes `form-data` and the part's name, and appends this value to them.
                                                value.fileName?.let {
                                                    append("Content-Disposition", "filename=\\"${it.toMultipartHeaderValue()}\\"")
                                                }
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
                    else -> setBody(body)
                }
            }
        }

        /** Compares scheme, host and port. The handshake of a WebSocket is HTTP, so `wss` is the same scheme as `https`. */
        private fun Url.hasOriginOf(other: Url): Boolean =
            protocol.isSecure() == other.protocol.isSecure() && host.equals(other.host, ignoreCase = true) && port == other.port

        /**
         * Drops the app's headers once a redirect takes a request to another origin, so no credentials go to another
         * server. Ktor itself only drops some of them. The copies of a request that Ktor sends for redirects and
         * retries share this object, so the headers stay dropped when a redirect returns to the first origin.
         */
        private class RequestRedirects {
            private var redirectedFrom: Url? = null
            private var hasLeftOrigin = false

            private fun willSend(request: HttpRequestBuilder) {
                val previous = redirectedFrom
                redirectedFrom = null
                if (previous != null && !request.url.build().hasOriginOf(previous)) hasLeftOrigin = true
                if (hasLeftOrigin) {
                    request.headers.names().filter { it.lowercase() !in crossOriginHeaders }.forEach { request.headers.remove(it) }
                }
            }

            companion object {
                val key = AttributeKey<RequestRedirects>("RequestRedirects")
                private val watchKey = AttributeKey<Companion>("RequestRedirectsWatch")

                /** Content negotiation, the description of the body, and what Ktor adds to a WebSocket handshake. */
                private val crossOriginHeaders =
                    setOf(
                        "accept",
                        "accept-language",
                        "accept-encoding",
                        "content-type",
                        "content-length",
                        "content-encoding",
                        "content-language",
                        "user-agent",
                        "sec-websocket-extensions",
                    )

                /**
                 * Watches the redirects [client] follows. Only requests of this runtime have a [key], so the app's own
                 * requests do not change. A copy of the client would lose the interceptors the app added to it.
                 */
                fun watch(client: HttpClient) {
                    client.attributes.computeIfAbsent(watchKey) {
                        client.monitor.subscribe(HttpResponseRedirectEvent) { response ->
                            response.call.attributes.getOrNull(key)?.redirectedFrom = response.call.request.url
                        }
                        client.sendPipeline.intercept(HttpSendPipeline.Before) {
                            context.attributes.getOrNull(key)?.willSend(context)
                        }
                        this
                    }
                }
            }
        }

        /** Encodes request bodies. A nullable property that is `null` is sent as `null`. */
        private val requestBodyJson = Json { encodeDefaults = true }

        /** Codes channel messages as `{"type": "<wire name>", "data": <data>}`, the wire name being the class discriminator. */
        private val channelMessageJson =
            Json {
                ignoreUnknownKeys = true
                encodeDefaults = true
                classDiscriminator = "type"
            }

        private class KtorMessageChannel<C : Any, S : Any>(
            private val session: DefaultClientWebSocketSession,
            private val clientMessageSerializer: KSerializer<C>,
            private val serverMessageSerializer: KSerializer<S>,
            private val maxMessageSize: Int,
            private val bufferSize: Int,
        ) : MessageChannel<C, S> {
            private val messages = Channel<S>(bufferSize)
            private val ending = CompletableDeferred<MessageChannelClosedException>()
            private val sendLock = Mutex()

            // A sealed type's descriptor lists its subclasses' serial names: the declared wire names.
            private val serverMessageTypes = serverMessageSerializer.descriptor.getElementDescriptor(1).elementNames.toSet()

            override val incoming: Flow<S> = messages.receiveAsFlow()

            override suspend fun send(message: C) {
                sendLock.withLock {
                    if (ending.isCompleted) throw ending.await()
                    val frame = Frame.Text(channelMessageJson.encodeToString(clientMessageSerializer, message))
                    try {
                        session.outgoing.send(frame)
                    } catch (failure: Throwable) {
                        currentCoroutineContext().ensureActive()
                        throw if (ending.isCompleted) ending.await() else MessageChannelClosedException(CONNECTION_FAILED, "The connection closed", failure)
                    }
                }
            }

            override fun close() = closeWith(NORMAL_CLOSURE, "")

            /** Delivers server messages until the connection ends, then ends [incoming] with the close code. */
            suspend fun receiveUntilClosed() {
                try {
                    for (frame in session.incoming) {
                        if (ending.isCompleted) continue
                        when (frame) {
                            is Frame.Text -> receive(frame)
                            is Frame.Binary -> closeWith(UNSUPPORTED_DATA, "Binary messages are not supported")
                            else -> Unit
                        }
                    }
                    val reason = session.closeReason.await()
                    end(
                        MessageChannelClosedException(
                            reason?.code?.toInt() ?: CONNECTION_FAILED,
                            reason?.message ?: "The connection closed without a close frame",
                        ),
                    )
                } catch (failure: CancellationException) {
                    end(MessageChannelClosedException(CONNECTION_FAILED, "The connection was cancelled", failure))
                    throw failure
                } catch (failure: Throwable) {
                    end(MessageChannelClosedException(CONNECTION_FAILED, failure.message ?: "The connection failed", failure))
                }
            }

            private fun receive(frame: Frame.Text) {
                if (frame.data.size > maxMessageSize) {
                    return closeWith(MESSAGE_TOO_BIG, "A server message is larger than $maxMessageSize bytes")
                }
                val message =
                    try {
                        decode(frame.readText())
                    } catch (failure: IllegalArgumentException) {
                        // kotlinx.serialization's exceptions are IllegalArgumentExceptions.
                        return closeWith(INVALID_DATA, "A server message could not be decoded", failure)
                    } ?: return
                if (!messages.trySend(message).isSuccess) {
                    closeWith(POLICY_VIOLATION, "More than $bufferSize server messages are waiting")
                }
            }

            /** Decodes a server message, or returns `null` for a wire name the channel does not declare. */
            private fun decode(text: String): S? {
                val element = channelMessageJson.parseToJsonElement(text)
                val type =
                    ((element as? JsonObject)?.get("type") as? JsonPrimitive)?.takeIf { it.isString }?.content
                        ?: throw SerializationException("A channel message must be a JSON object with a string type")
                return if (type in serverMessageTypes) channelMessageJson.decodeFromJsonElement(serverMessageSerializer, element) else null
            }

            /** Ends the channel and closes the connection with [code]. */
            private fun closeWith(
                code: Int,
                reason: String,
                cause: Throwable? = null,
            ) {
                if (end(MessageChannelClosedException(code, reason, cause))) {
                    session.launch { session.close(CloseReason(code.toShort(), reason)) }
                }
            }

            /** Ends [incoming] once: normally on `1000`, otherwise with the exception. */
            private fun end(ending: MessageChannelClosedException): Boolean {
                if (!this.ending.complete(ending)) return false
                messages.close(ending.takeIf { it.code != NORMAL_CLOSURE })
                return true
            }

            private companion object {
                const val NORMAL_CLOSURE = 1000
                const val UNSUPPORTED_DATA = 1003
                const val CONNECTION_FAILED = 1006
                const val INVALID_DATA = 1007
                const val POLICY_VIOLATION = 1008
                const val MESSAGE_TOO_BIG = 1009
            }
        }

        fun Any?.toApiFormValue(): String =
            when (this) {
                null -> ""
                is Iterable<*> -> joinToString(",") { it.toApiFormValue() }
                is Array<*> -> joinToString(",") { it.toApiFormValue() }
                is Instant -> toApiDateTimeValue()
                is LocalDate -> toString()
                is LocalTime -> toApiTimeValue()
                is Boolean -> toString()
                else -> toString()
            }

        private fun Instant.toApiDateTimeValue(): String =
            toString()

        /**
         * Encodes a path parameter. Throws [ApiError.InvalidUrl] for an empty value, `.` and `..`: a URL resolves
         * dot segments even when they are percent-encoded, so the request would reach another endpoint.
         */
        fun Any?.toApiPathSegment(): String {
            val value = toApiFormValue()
            if (value in setOf("", ".", "..")) throw ApiError.InvalidUrl
            return encodeURLPathPart(value)
        }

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
                    "${encodeURLPathPart(name)}=${encodeURLPathPart(value)}"
                }.takeIf { it.isNotBlank() }

        /** Printable ASCII and tabs, which every server reads as they were sent. */
        private fun String.isHeaderValue(): Boolean = all { it == '\\t' || it in ' '..'~' }

        private fun String.toMultipartHeaderValue(): String =
            replace("\\\\", "\\\\\\\\")
                .replace("\\"", "\\\\\\"")
                .replace("\\r", "%0D")
                .replace("\\n", "%0A")
        """
    }
}
