import Foundation
import GeneratorBuilder

struct KotlinAndroidRuntimeEmitter {
    func kotlinCode(packageName: String? = nil) -> any Node {
        KotlinAndroidFileEmitter.renderNode(
            packageName: packageName,
            imports: [
                "android.content.ContentResolver",
                "android.net.Uri",
                "java.io.File",
                "java.io.IOException",
                "java.io.InputStream",
                "java.net.ProtocolException",
                "java.util.concurrent.TimeUnit",
                "kotlinx.coroutines.CancellationException",
                "kotlinx.coroutines.CompletableDeferred",
                "kotlinx.coroutines.CopyableThrowable",
                "kotlinx.coroutines.ExperimentalCoroutinesApi",
                "kotlinx.coroutines.channels.BufferOverflow",
                "kotlinx.coroutines.channels.Channel",
                "kotlinx.coroutines.CoroutineStart",
                "kotlinx.coroutines.Dispatchers",
                "kotlinx.coroutines.awaitCancellation",
                "kotlinx.coroutines.coroutineScope",
                "kotlinx.coroutines.currentCoroutineContext",
                "kotlinx.coroutines.ensureActive",
                "kotlinx.coroutines.launch",
                "kotlinx.coroutines.runInterruptible",
                "kotlinx.coroutines.withContext",
                "kotlinx.serialization.serializer",
                "okhttp3.Headers.Companion.toHeaders",
                "okhttp3.OkHttpClient",
                "okhttp3.HttpUrl",
                "okhttp3.HttpUrl.Companion.toHttpUrlOrNull",
                "okhttp3.Interceptor",
                "okhttp3.MediaType.Companion.toMediaType",
                "okhttp3.RequestBody",
                "okhttp3.RequestBody.Companion.toRequestBody",
                "okhttp3.ResponseBody",
                "okio.BufferedSink",
                "okio.BufferedSource",
                "okio.ByteString.Companion.encodeUtf8",
                "okio.ForwardingSink",
                "okio.buffer",
                "okio.source",
                "retrofit2.Response",
                "retrofit2.Retrofit",
                "retrofit2.http.Body",
                "retrofit2.http.GET",
                "retrofit2.http.HEAD",
                "retrofit2.http.HTTP",
                "retrofit2.http.HeaderMap",
                "retrofit2.http.Url",
                "kotlin.io.encoding.Base64",
                "kotlin.io.encoding.ExperimentalEncodingApi",
                "kotlin.time.Duration",
                "kotlin.time.Duration.Companion.seconds",
                "kotlin.time.Instant",
                "kotlinx.coroutines.flow.Flow",
                "kotlinx.coroutines.flow.MutableSharedFlow",
                "kotlinx.coroutines.flow.SharedFlow",
                "kotlinx.coroutines.flow.flow",
                "kotlinx.serialization.descriptors.elementNames",
                "kotlinx.serialization.json.JsonObject",
                "okhttp3.WebSocket",
                "okhttp3.WebSocketListener",
                "okio.ByteString",
                "okio.utf8Size",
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
                "kotlinx.serialization.json.JsonEncoder",
                "kotlinx.serialization.json.JsonPrimitive",
                "kotlinx.serialization.json.int",
                "kotlinx.serialization.json.long"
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
            val bytes: ByteArray = byteArrayOf(),
            val source: ApiUploadSource = ApiUploadSource.Bytes(bytes),
            val fileName: String? = null,
            val contentType: String = "application/octet-stream",
        ) {
            override fun equals(other: Any?): Boolean {
                if (this === other) return true
                if (other !is ApiFileContent) return false
                if (!bytes.contentEquals(other.bytes)) return false
                if (source != other.source) return false
                if (fileName != other.fileName) return false
                if (contentType != other.contentType) return false
                return true
            }

            override fun hashCode(): Int {
                var result = bytes.contentHashCode()
                result = 31 * result + source.hashCode()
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
                result = 31 * result + body.apiContentHashCode()
                result = 31 * result + (bodyType?.hashCode() ?: 0)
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

        /** One event of a resumable event stream, with the last event ID the server sent so far. */
        data class StreamMessage<out T>(
            val event: T,
            val id: String? = null,
        )

        /** A declared stream event: its wire name and how its data decodes into the operation's event type. */
        sealed interface ApiStreamEventType<out E> {
            val name: String

            fun decode(data: String, json: Json): E

            class Data<T, out E>(
                override val name: String,
                private val serializer: KSerializer<T>,
                private val event: (T) -> E,
            ) : ApiStreamEventType<E> {
                override fun decode(data: String, json: Json): E = event(json.decodeFromString(serializer, data))
            }

            class Empty<out E>(
                override val name: String,
                private val event: E,
            ) : ApiStreamEventType<E> {
                override fun decode(data: String, json: Json): E = event
            }
        }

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

        object StrictIntSerializer : KSerializer<Int> {
            override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor("StrictInt", PrimitiveKind.INT)

            override fun deserialize(decoder: Decoder): Int {
                val jsonDecoder = decoder as? JsonDecoder ?: return decoder.decodeInt()
                val primitive = jsonDecoder.decodeJsonElement() as? JsonPrimitive
                    ?: throw SerializationException("Expected a JSON integer")
                if (primitive.isString) throw SerializationException("Expected a JSON integer")
                return primitive.int
            }

            override fun serialize(encoder: Encoder, value: Int) {
                encoder.encodeInt(value)
            }
        }

        object StrictLongSerializer : KSerializer<Long> {
            override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor("StrictLong", PrimitiveKind.LONG)

            override fun deserialize(decoder: Decoder): Long {
                val jsonDecoder = decoder as? JsonDecoder ?: return decoder.decodeLong()
                val primitive = jsonDecoder.decodeJsonElement() as? JsonPrimitive
                    ?: throw SerializationException("Expected a JSON integer")
                if (primitive.isString) throw SerializationException("Expected a JSON integer")
                return primitive.long
            }

            override fun serialize(encoder: Encoder, value: Long) {
                encoder.encodeLong(value)
            }
        }

        fun interface ApiKeyProvider {
            suspend fun apiKey(): String?
        }

        fun interface BaseUrlProvider {
            suspend fun baseUrl(): String
        }

        fun interface DefaultHttpHeaderProvider {
            suspend fun headers(): Map<String, String>
        }

        interface BodyCodec {
            suspend fun <T> decode(
                response: ApiResponse,
                responseType: ApiResponseType<T>,
            ): T
        }

        @OptIn(ExperimentalCoroutinesApi::class)
        sealed class ApiError(message: String, cause: Throwable? = null) :
            Exception(message, cause?.uncopied()),
            CopyableThrowable<ApiError> {
            /** Keeps coroutine debugging, which unit tests run with, from wrapping this error in a copy of itself. */
            final override fun createCopy(): ApiError? = null

            data object ApiKeyRequired : ApiError("API key is required")
            data object InvalidUrl : ApiError("Invalid URL")
            data object RequestEncodingFailed : ApiError("Request encoding failed")

            /** The value of the header [name] is not printable ASCII, which servers would not all read as it was sent. */
            data class InvalidHeaderValue(val name: String) : ApiError("The value of the header $name is not printable ASCII")

            /** The multipart body has no part [name], which the operation requires. */
            data class MissingRequiredPart(val name: String) : ApiError("The required multipart part $name is missing")

            class InvalidRequest(cause: Throwable) : ApiError("Invalid request", cause)
            class Transport(cause: Throwable) : ApiError("HTTP transport failed", cause)
            class Decoding(cause: Throwable) : ApiError("Response decoding failed", cause)
            data class UnexpectedStatusCode(val statusCode: Int, val response: ApiResponse? = null) : ApiError("Unexpected HTTP status $statusCode")
        }

        /**
         * The exception as it was thrown. Coroutine debugging, which unit tests run with, passes exceptions between
         * coroutines as a copy of the same class, with its own frames, that is caused by the original.
         */
        private fun Throwable.uncopied(): Throwable =
            cause?.takeIf { it.javaClass == javaClass && stackTrace.any { frame -> frame.className.startsWith("_COROUTINE.") } } ?: this

        /**
         * A message channel opened by an accepted WebSocket handshake: it sends client messages, delivers server
         * messages through [incoming] and closes. Clients never reconnect on their own.
         */
        interface MessageChannel<C : Any, S : Any> {
            /**
             * The server messages, in the order they arrived; collect it once. It completes when either side closes
             * the channel with `1000`, and fails with [ApiError.Transport] caused by a [MessageChannelClosedException]
             * on any other close code or a connection failure. Messages wait in a bounded buffer until collected; a
             * full buffer closes with `1008`.
             */
            val incoming: Flow<S>

            /**
             * Sends a client message. Concurrent sends go out in the order they were made. Throws [ApiError.Transport]
             * caused by a [MessageChannelClosedException] once the channel is closed, and when OkHttp's outgoing queue
             * is full, which closes the channel with `1001`.
             */
            suspend fun send(message: C)

            /** Closes the channel with `1000`, which completes [incoming]. */
            fun close()
        }

        /** Ends a message channel with its close [code] and [reason]; a connection failure carries `1006`. */
        class MessageChannelClosedException(
            val code: Int,
            val reason: String,
            cause: Throwable? = null,
        ) : IOException(if (reason.isEmpty()) "Message channel closed with code $code" else "Message channel closed with code $code: $reason", cause)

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
                val bytes: ByteArray = byteArrayOf(),
                val source: ApiUploadSource = ApiUploadSource.Bytes(bytes),
            ) {
                override fun equals(other: Any?): Boolean {
                    if (this === other) return true
                    if (other !is Part) return false
                    if (source != other.source) return false
                    if (fileName != other.fileName) return false
                    if (contentType != other.contentType) return false
                    if (!bytes.contentEquals(other.bytes)) return false
                    return true
                }

                override fun hashCode(): Int {
                    var result = source.hashCode()
                    result = 31 * result + (fileName?.hashCode() ?: 0)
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
            val errors: SharedFlow<ApiError>

            suspend fun apiKey(): String?

            suspend fun requireApiKey(): String

            suspend fun execute(
                request: ApiRequestConvertible,
                validStatusCodes: Set<Int>,
            ): ApiResponse

            suspend fun <T> execute(
                request: ApiRequestConvertible,
                responseType: ApiResponseType<T>,
                validStatusCodes: Set<Int>,
            ): ApiOperationResult<T>

            suspend fun <T> upload(
                request: ApiRequestConvertible,
                progress: ApiProgress?,
                responseType: ApiResponseType<T>,
                validStatusCodes: Set<Int>,
            ): ApiOperationResult<T>

            suspend fun upload(
                request: ApiRequestConvertible,
                progress: ApiProgress?,
                validStatusCodes: Set<Int>,
            ): ApiResponse

            suspend fun <T> postMultipart(
                request: ApiRequestConvertible,
                progress: ApiProgress?,
                responseType: ApiResponseType<T>,
                validStatusCodes: Set<Int>,
            ): ApiOperationResult<T>

            suspend fun postMultipart(
                request: ApiRequestConvertible,
                progress: ApiProgress?,
                validStatusCodes: Set<Int>,
            ): ApiResponse

            /**
             * Opens a server-sent event stream when collected. Errors before the first event throw [ApiError],
             * undeclared event names are skipped, and cancelling the collector cancels the HTTP call.
             * Implementations that predate streams inherit a default that throws [UnsupportedOperationException]
             * when collected, because a buffered [execute] cannot deliver an open-ended stream.
             */
            fun <E> stream(
                request: ApiRequestConvertible,
                events: List<ApiStreamEventType<E>>,
                validStatusCodes: Set<Int>,
                progress: ApiProgress? = null,
            ): Flow<StreamMessage<E>> =
                flow {
                    throw UnsupportedOperationException("event streams need a RestClient that implements stream")
                }

            /**
             * Opens a message channel and returns it once the server accepts the WebSocket handshake. A refused
             * handshake throws [ApiError.UnexpectedStatusCode]. Implementations that predate message channels
             * inherit a default that throws [UnsupportedOperationException].
             */
            suspend fun <C : Any, S : Any> messageChannel(
                request: ApiRequestConvertible,
                validStatusCodes: Set<Int>,
                clientMessageSerializer: KSerializer<C>,
                serverMessageSerializer: KSerializer<S>,
            ): MessageChannel<C, S> = throw UnsupportedOperationException("message channels need a RestClient that implements messageChannel")
        }

        inline fun <reified T> apiBodySerializer(): KSerializer<Any?> = apiBodySerializer(serializer<T>())

        @Suppress("UNCHECKED_CAST")
        fun apiBodySerializer(serializer: KSerializer<*>): KSerializer<Any?> = serializer as KSerializer<Any?>

        sealed interface ApiUploadSource {
            data class Bytes(val bytes: ByteArray) : ApiUploadSource {
                override fun equals(other: Any?): Boolean = other is Bytes && bytes.contentEquals(other.bytes)
                override fun hashCode(): Int = bytes.contentHashCode()
            }
            data class FileSource(val file: File) : ApiUploadSource
            data class ContentUri(val uri: Uri, val contentResolver: ContentResolver) : ApiUploadSource
        }

        internal interface RetrofitTransport {
            @GET
            suspend fun get(@Url url: String, @HeaderMap headers: Map<String, String>): Response<ResponseBody>

            @HEAD
            suspend fun head(@Url url: String, @HeaderMap headers: Map<String, String>): Response<ResponseBody>

            @HTTP(method = "POST", hasBody = true)
            suspend fun post(@Url url: String, @HeaderMap headers: Map<String, String>, @Body body: RequestBody): Response<ResponseBody>

            @HTTP(method = "PUT", hasBody = true)
            suspend fun put(@Url url: String, @HeaderMap headers: Map<String, String>, @Body body: RequestBody): Response<ResponseBody>

            @HTTP(method = "PATCH", hasBody = true)
            suspend fun patch(@Url url: String, @HeaderMap headers: Map<String, String>, @Body body: RequestBody): Response<ResponseBody>

            @HTTP(method = "DELETE", hasBody = true)
            suspend fun delete(@Url url: String, @HeaderMap headers: Map<String, String>, @Body body: RequestBody): Response<ResponseBody>

            @HTTP(method = "OPTIONS", hasBody = true)
            suspend fun options(@Url url: String, @HeaderMap headers: Map<String, String>, @Body body: RequestBody): Response<ResponseBody>
        }

        class JsonBodyCodec(private val json: Json = Json { ignoreUnknownKeys = true }) : BodyCodec {
            override suspend fun <T> decode(response: ApiResponse, responseType: ApiResponseType<T>): T =
                json.decodeFromString(responseType.serializer, response.body?.decodeToString() ?: "")
        }

        fun createRestClient(
            httpClient: OkHttpClient,
            baseUrlProvider: BaseUrlProvider,
            apiKeyProvider: ApiKeyProvider = ApiKeyProvider { null },
            defaultHttpHeaderProvider: DefaultHttpHeaderProvider = DefaultHttpHeaderProvider { emptyMap() },
            json: Json = Json { ignoreUnknownKeys = true },
            eventStreamIdleTimeout: Duration = 60.seconds,
            maxChannelMessageSize: Int = 1_048_576,
            channelMessageBufferSize: Int = 64,
        ): RestClient =
            RetrofitRestClient(
                httpClient,
                baseUrlProvider,
                apiKeyProvider,
                defaultHttpHeaderProvider = defaultHttpHeaderProvider,
                json = json,
                eventStreamIdleTimeout = eventStreamIdleTimeout,
                maxChannelMessageSize = maxChannelMessageSize,
                channelMessageBufferSize = channelMessageBufferSize,
            )

        class RetrofitRestClient(
            httpClient: OkHttpClient,
            private val baseUrlProvider: BaseUrlProvider,
            private val apiKeyProvider: ApiKeyProvider = ApiKeyProvider { null },
            bodyCodec: BodyCodec? = null,
            private val defaultHttpHeaderProvider: DefaultHttpHeaderProvider = DefaultHttpHeaderProvider { emptyMap() },
            private val errorFlow: MutableSharedFlow<ApiError> = MutableSharedFlow(extraBufferCapacity = 64, onBufferOverflow = BufferOverflow.DROP_OLDEST),
            private val json: Json = Json { ignoreUnknownKeys = true },
            eventStreamIdleTimeout: Duration = 60.seconds,
            private val maxChannelMessageSize: Int = 1_048_576,
            private val channelMessageBufferSize: Int = 64,
        ) : RestClient {
            private val bodyCodec: BodyCodec = bodyCodec ?: JsonBodyCodec(json)

            init {
                // OkHttp reads a zero timeout as no timeout and rejects one above Int.MAX_VALUE milliseconds,
                // so values that round down to zero or exceed it must fail here.
                require(eventStreamIdleTimeout.isInfinite() || eventStreamIdleTimeout.inWholeMilliseconds in 1L..Int.MAX_VALUE) {
                    "eventStreamIdleTimeout must be Duration.INFINITE or between 1 and ${Int.MAX_VALUE} milliseconds"
                }
                require(maxChannelMessageSize >= 1) { "maxChannelMessageSize must be at least 1 byte" }
                require(channelMessageBufferSize >= 1) { "channelMessageBufferSize must be at least 1 message" }
            }

            // Channel messages travel as {"type": "<wire name>", "data": <data>}: the client's JSON settings, with the
            // wire name as the class discriminator.
            private val channelMessageJson = Json(json) { classDiscriminator = "type" }

            // The app's client, with redirects that leave the app's headers behind when they change the origin.
            private val redirectHttpClient =
                httpClient.newBuilder()
                    .followRedirects(false)
                    .addInterceptor(RedirectInterceptor(httpClient.followRedirects, httpClient.followSslRedirects))
                    .build()

            // A stream read fails after eventStreamIdleTimeout without bytes; keep-alive comments reset it.
            // Duration.INFINITE disables the timeout.
            private val streamHttpClient =
                redirectHttpClient.newBuilder()
                    .readTimeout(
                        if (eventStreamIdleTimeout.isInfinite()) 0 else eventStreamIdleTimeout.inWholeMilliseconds,
                        TimeUnit.MILLISECONDS,
                    )
                    .callTimeout(0, TimeUnit.MILLISECONDS)
                    .build()
            private val transport = Retrofit.Builder()
                .baseUrl("https://localhost/")
                .client(redirectHttpClient)
                .build()
                .create(RetrofitTransport::class.java)

            override val errors: SharedFlow<ApiError> = errorFlow

            override suspend fun apiKey(): String? = guarded { apiKeyProvider.apiKey() }?.takeIf { it.isNotBlank() }

            override suspend fun requireApiKey(): String = apiKey() ?: throwError(ApiError.ApiKeyRequired)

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
                return ApiOperationResult(decode(response, responseType), response)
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
                return ApiOperationResult(decode(response, responseType), response)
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
                return ApiOperationResult(decode(response, responseType), response)
            }

            private suspend fun <T> decode(response: ApiResponse, responseType: ApiResponseType<T>): T =
                try {
                    bodyCodec.decode(response, responseType)
                } catch (error: CancellationException) {
                    throw error
                } catch (error: Exception) {
                    throwError(ApiError.Decoding(error))
                }

            override fun <E> stream(
                request: ApiRequestConvertible,
                events: List<ApiStreamEventType<E>>,
                validStatusCodes: Set<Int>,
                progress: ApiProgress?,
            ): Flow<StreamMessage<E>> =
                flow {
                    val uploads = UploadStreams()
                    try {
                        val call = guarded {
                            val prepared = prepare(request.toApiRequest(), uploads, progress)
                            streamHttpClient.newCall(
                                okhttp3.Request.Builder()
                                    .url(prepared.url)
                                    .headers(prepared.headers.toHeaders())
                                    .method(prepared.method, prepared.body)
                                    .build(),
                            )
                        }
                        var serverClosed = false
                        coroutineScope {
                            // Blocking reads ignore coroutine cancellation; cancelling the call unblocks them.
                            val cancelCallOnAbort = launch(start = CoroutineStart.UNDISPATCHED) {
                                try {
                                    awaitCancellation()
                                } finally {
                                    if (!serverClosed) call.cancel()
                                }
                            }
                            var response: okhttp3.Response? = null
                            try {
                                val streamResponse = blockingIo { call.execute() }.also { response = it }
                                val parser = blockingIo { openEventStream(streamResponse, validStatusCodes) }
                                while (true) {
                                    val event = blockingIo { parser.next() } ?: break
                                    val type = events.firstOrNull { it.name == event.event } ?: continue
                                    val value = try {
                                        type.decode(event.data, json)
                                    } catch (error: Exception) {
                                        throwError(ApiError.Decoding(error))
                                    }
                                    emit(StreamMessage(value, event.id))
                                }
                                serverClosed = true
                            } finally {
                                if (!serverClosed) call.cancel()
                                response?.close()
                                cancelCallOnAbort.cancel()
                            }
                        }
                    } finally {
                        uploads.close()
                    }
                }

            override suspend fun <C : Any, S : Any> messageChannel(
                request: ApiRequestConvertible,
                validStatusCodes: Set<Int>,
                clientMessageSerializer: KSerializer<C>,
                serverMessageSerializer: KSerializer<S>,
            ): MessageChannel<C, S> {
                val prepared = guarded { prepare(request.toApiRequest(), UploadStreams(), null) }
                val channel =
                    OkHttpMessageChannel(
                        json = channelMessageJson,
                        clientMessageSerializer = clientMessageSerializer,
                        serverMessageSerializer = serverMessageSerializer,
                        validStatusCodes = validStatusCodes,
                        maxMessageSize = maxChannelMessageSize,
                        bufferSize = channelMessageBufferSize,
                    )
                // OkHttp lifts the read and call timeouts once the handshake succeeds, so an open channel has no idle timeout.
                val webSocket =
                    redirectHttpClient.newWebSocket(
                        okhttp3.Request.Builder()
                            .url(prepared.url)
                            .headers(prepared.headers.toHeaders())
                            .build(),
                        channel,
                    )
                try {
                    channel.awaitOpen()
                } catch (error: CancellationException) {
                    webSocket.cancel()
                    throw error
                } catch (error: ApiError) {
                    throwError(error)
                }
                return channel
            }

            private fun openEventStream(response: okhttp3.Response, validStatusCodes: Set<Int>): ServerSentEventParser {
                val body = requireBody(response.body)
                if (response.code !in validStatusCodes) {
                    val failure = ApiResponse(
                        statusCode = response.code,
                        headers = response.headers.toMultimap(),
                        mimeType = response.header("Content-Type"),
                        body = body.bytes(),
                    )
                    throw ApiError.UnexpectedStatusCode(response.code, failure)
                }
                return ServerSentEventParser(body.source())
            }

            // OkHttp 4 declares a response body nullable and OkHttp 5 does not; a nullable parameter compiles against both.
            private fun requireBody(body: ResponseBody?): ResponseBody = body ?: throw IOException("Event stream response has no body")

            private suspend fun <T> blockingIo(block: () -> T): T = guarded { withContext(Dispatchers.IO) { block() } }

            private suspend fun <T> guarded(block: suspend () -> T): T =
                try {
                    block()
                } catch (error: CancellationException) {
                    throw error
                } catch (error: ApiError) {
                    throwError(error)
                } catch (error: IOException) {
                    currentCoroutineContext().ensureActive()
                    throwError(ApiError.Transport(error))
                } catch (error: Exception) {
                    throwError(ApiError.InvalidRequest(error))
                }

            private suspend fun executeRaw(
                request: ApiRequestConvertible,
                validStatusCodes: Set<Int>,
                progress: ApiProgress? = null,
            ): ApiResponse = withContext(Dispatchers.IO) {
                val uploads = UploadStreams()
                try {
                    guarded {
                        val prepared = prepare(request.toApiRequest(), uploads, progress)
                        val target = prepared.url
                        val headers = prepared.headers
                        val body = prepared.body
                        val raw = when (prepared.method) {
                            "GET" -> transport.get(target, headers)
                            "HEAD" -> transport.head(target, headers)
                            "POST" -> transport.post(target, headers, requireNotNull(body))
                            "PUT" -> transport.put(target, headers, requireNotNull(body))
                            "PATCH" -> transport.patch(target, headers, requireNotNull(body))
                            "DELETE" -> transport.delete(target, headers, requireNotNull(body))
                            "OPTIONS" -> transport.options(target, headers, requireNotNull(body))
                            else -> throw IllegalArgumentException("Unsupported HTTP method: ${prepared.method}")
                        }
                        val responseBody = raw.body() ?: raw.errorBody()
                        val response = responseBody.use {
                            ApiResponse(
                                statusCode = raw.code(),
                                headers = raw.headers().toMultimap(),
                                mimeType = raw.headers()["Content-Type"],
                                body = runInterruptible { it?.bytes() ?: byteArrayOf() },
                            )
                        }
                        if (response.statusCode !in validStatusCodes) throw ApiError.UnexpectedStatusCode(response.statusCode, response)
                        response
                    }
                } finally {
                    uploads.close()
                }
            }

            private class PreparedRequest(
                val method: String,
                val url: String,
                val headers: Map<String, String>,
                val body: RequestBody?,
            )

            private suspend fun prepare(
                apiRequest: ApiRequest,
                uploads: UploadStreams,
                progress: ApiProgress?,
            ): PreparedRequest {
                val resolvedUrl = resolveUrl(apiRequest.path)
                val url = resolvedUrl.newBuilder()
                apiRequest.queryParameters.forEach { (name, value) -> url.addQueryParameter(name, value) }
                val headers = linkedMapOf<String, String>()
                fun addHeader(name: String, value: String) {
                    if (!value.isHeaderValue()) throw ApiError.InvalidHeaderValue(name)
                    headers.keys.firstOrNull { it.equals(name, ignoreCase = true) }?.let { headers.remove(it) }
                    headers[name] = value
                }
                if (apiRequest.path !is ApiRequestPath.NextPage || resolvedUrl.hasOriginOf(baseUrl())) {
                    // Retrofit gives the body the type of this header, so a default one would replace the body's own.
                    defaultHttpHeaderProvider.headers()
                        .filterKeys { apiRequest.body == null || !it.equals("Content-Type", ignoreCase = true) }
                        .forEach { (name, value) -> addHeader(name, value) }
                    apiRequest.headers.forEach { (name, value) -> addHeader(name, value) }
                }
                if (headers.keys.none { it.equals("Accept", ignoreCase = true) }) addHeader("Accept", apiRequest.accept)
                val method = apiRequest.method.uppercase()
                val body = if (method in setOf("GET", "HEAD")) {
                    require(apiRequest.body == null) { "$method requests cannot have a body" }
                    null
                } else {
                    applyBody(apiRequest, uploads).let { if (progress == null) it else ProgressRequestBody(it, progress) }
                }
                return PreparedRequest(method, url.build().toString(), headers, body)
            }

            private suspend fun throwError(error: ApiError): Nothing {
                errorFlow.emit(error)
                throw error
            }

            private suspend fun resolveUrl(path: ApiRequestPath): HttpUrl =
                when (path) {
                    is ApiRequestPath.Absolute -> path.url.toHttpUrlOrNull()
                    is ApiRequestPath.Runtime -> path.requestUrl.toHttpUrlOrNull()
                    is ApiRequestPath.Relative -> (baseUrlProvider.baseUrl().trimEnd('/') + "/" + path.path.trimStart('/')).toHttpUrlOrNull()
                    is ApiRequestPath.NextPage -> baseUrl().resolve(path.next)
                } ?: throw ApiError.InvalidUrl

            private suspend fun baseUrl(): HttpUrl = resolveUrl(ApiRequestPath.Relative(""))

            private fun applyBody(request: ApiRequest, uploads: UploadStreams): RequestBody {
                val contentType = (request.contentType ?: "application/octet-stream").toMediaType()
                return when (val body = request.body) {
                    null -> byteArrayOf().toRequestBody(request.contentType?.toMediaType())
                    is ApiUploadSource -> UploadRequestBody(body, contentType, uploads)
                    is ApiFileContent -> UploadRequestBody(body.source, body.contentType.toMediaType(), uploads)
                    is MultipartBody -> okhttp3.MultipartBody.Builder().setType(okhttp3.MultipartBody.FORM).apply {
                        (body.parts.toList() + body.additionalParts).forEach { (name, part) ->
                            addFormDataPart(name, part.fileName, UploadRequestBody(part.source, part.contentType?.toMediaType(), uploads))
                        }
                    }.build()
                    is ByteArray -> if (request.bodyType == null) body.toRequestBody(contentType) else jsonBody(request)
                    else -> jsonBody(request)
                }
            }

            private fun jsonBody(request: ApiRequest): RequestBody =
                json.encodeToString(request.bodyType ?: throw ApiError.RequestEncodingFailed, request.body)
                    .toRequestBody((request.contentType ?: "application/json").toMediaType())
        }

        private fun HttpUrl.hasOriginOf(other: HttpUrl): Boolean =
            scheme == other.scheme && host == other.host && port == other.port

        /**
         * Follows redirects by OkHttp's rules, which send the app's headers to any origin, except `Authorization`. This
         * interceptor drops all of them when a redirect changes the origin, so no credentials go to another server. The
         * following hops do not have them either. It is not a network interceptor, because WebSockets skip those.
         */
        private class RedirectInterceptor(
            private val followRedirects: Boolean,
            private val followSslRedirects: Boolean,
        ) : Interceptor {
            override fun intercept(chain: Interceptor.Chain): okhttp3.Response {
                var response = chain.proceed(chain.request())
                var redirects = 0
                while (true) {
                    val redirected = redirectedRequest(response) ?: return response
                    response.close()
                    if (++redirects > MAX_REDIRECTS) throw ProtocolException("Too many redirects: $redirects")
                    response = chain.proceed(redirected)
                }
            }

            /** The request that follows [response], or `null` when it is the final response. */
            private fun redirectedRequest(response: okhttp3.Response): okhttp3.Request? {
                if (!followRedirects || response.code !in REDIRECT_STATUS_CODES) return null
                val request = response.request
                val url = response.header("Location")?.let { request.url.resolve(it) } ?: return null
                if (url.scheme != request.url.scheme && !followSslRedirects) return null

                val redirected = request.newBuilder().url(url)
                val becomesGet = request.method !in setOf("GET", "HEAD") && response.code !in setOf(307, 308)
                if (becomesGet) {
                    redirected.method("GET", null)
                    listOf("Content-Type", "Content-Length", "Transfer-Encoding").forEach { redirected.removeHeader(it) }
                } else if (request.body?.isOneShot() == true) {
                    return null
                }
                if (!url.hasOriginOf(request.url)) {
                    request.headers.names().filter { it.lowercase() !in CROSS_ORIGIN_HEADERS }.forEach { redirected.removeHeader(it) }
                }
                return redirected.build()
            }

            private companion object {
                const val MAX_REDIRECTS = 20
                val REDIRECT_STATUS_CODES = setOf(300, 301, 302, 303, 307, 308)

                /** Content negotiation, the description of the body, and what OkHttp adds to a WebSocket handshake. */
                val CROSS_ORIGIN_HEADERS =
                    setOf(
                        "accept",
                        "accept-language",
                        "accept-encoding",
                        "content-type",
                        "content-length",
                        "content-encoding",
                        "content-language",
                        "user-agent",
                        "connection",
                        "upgrade",
                        "sec-websocket-extensions",
                        "sec-websocket-key",
                        "sec-websocket-version",
                    )
            }
        }

        private class OkHttpMessageChannel<C : Any, S : Any>(
            private val json: Json,
            private val clientMessageSerializer: KSerializer<C>,
            private val serverMessageSerializer: KSerializer<S>,
            private val validStatusCodes: Set<Int>,
            private val maxMessageSize: Int,
            private val bufferSize: Int,
        ) : WebSocketListener(), MessageChannel<C, S> {
            private val opened = CompletableDeferred<Unit>()

            @Volatile private var webSocket: WebSocket? = null
            private val messages = Channel<S>(bufferSize)
            private val ending = CompletableDeferred<MessageChannelClosedException>()

            // A sealed type's descriptor lists its subclasses' serial names: the declared wire names.
            private val serverMessageTypes = serverMessageSerializer.descriptor.getElementDescriptor(1).elementNames.toSet()

            // The flow rethrows the ending itself rather than closing the buffer with it, so collectors see the very
            // ApiError.Transport and its MessageChannelClosedException cause.
            override val incoming: Flow<S> =
                flow {
                    for (message in messages) emit(message)
                    val ending = ending.await()
                    if (ending.code != NORMAL_CLOSURE) throw ApiError.Transport(ending)
                }

            /** Returns once the server accepted the handshake, or throws the [ApiError] that refused it. */
            suspend fun awaitOpen() {
                opened.await()
            }

            override suspend fun send(message: C) {
                if (ending.isCompleted) throw ApiError.Transport(ending.await())
                val text = json.encodeToString(clientMessageSerializer, message)
                // OkHttp queues sends in call order, and refuses them once the channel closes or its outgoing queue is
                // full, in which case it closes the channel with `1001` itself.
                if (webSocket?.send(text) != true) {
                    closeWith(GOING_AWAY, "The outgoing message queue is full")
                    throw ApiError.Transport(ending.await())
                }
            }

            override fun close() = closeWith(NORMAL_CLOSURE, "")

            override fun onOpen(
                webSocket: WebSocket,
                response: okhttp3.Response,
            ) {
                this.webSocket = webSocket
                opened.complete(Unit)
            }

            override fun onMessage(
                webSocket: WebSocket,
                text: String,
            ) {
                if (ending.isCompleted) return
                if (text.utf8Size() > maxMessageSize) {
                    return closeWith(MESSAGE_TOO_BIG, "A server message is larger than $maxMessageSize bytes")
                }
                val message =
                    try {
                        decode(text)
                    } catch (failure: IllegalArgumentException) {
                        // kotlinx.serialization's exceptions are IllegalArgumentExceptions.
                        return closeWith(INVALID_DATA, "A server message could not be decoded", failure)
                    } ?: return
                if (!messages.trySend(message).isSuccess) {
                    closeWith(POLICY_VIOLATION, "More than $bufferSize server messages are waiting")
                }
            }

            override fun onMessage(
                webSocket: WebSocket,
                bytes: ByteString,
            ) {
                closeWith(UNSUPPORTED_DATA, "Binary messages are not supported")
            }

            override fun onClosing(
                webSocket: WebSocket,
                code: Int,
                reason: String,
            ) {
                end(MessageChannelClosedException(code, reason))
                // Answer the server's close so the connection ends cleanly.
                webSocket.close(NORMAL_CLOSURE, null)
            }

            override fun onClosed(
                webSocket: WebSocket,
                code: Int,
                reason: String,
            ) {
                end(MessageChannelClosedException(code, reason))
            }

            override fun onFailure(
                webSocket: WebSocket,
                t: Throwable,
                response: okhttp3.Response?,
            ) {
                if (!opened.isCompleted) {
                    val refused = response?.takeIf { it.code !in validStatusCodes }
                    opened.completeExceptionally(
                        if (refused == null) {
                            ApiError.Transport(t)
                        } else {
                            ApiError.UnexpectedStatusCode(
                                refused.code,
                                ApiResponse(statusCode = refused.code, headers = refused.headers.toMultimap(), mimeType = refused.header("Content-Type")),
                            )
                        },
                    )
                }
                end(MessageChannelClosedException(CONNECTION_FAILED, t.message ?: "The connection failed", t))
            }

            /** Decodes a server message, or returns `null` for a wire name the channel does not declare. */
            private fun decode(text: String): S? {
                val element = json.parseToJsonElement(text)
                val type =
                    ((element as? JsonObject)?.get("type") as? JsonPrimitive)?.takeIf { it.isString }?.content
                        ?: throw SerializationException("A channel message must be a JSON object with a string type")
                return if (type in serverMessageTypes) json.decodeFromJsonElement(serverMessageSerializer, element) else null
            }

            /** Ends the channel and closes the connection with [code]. */
            private fun closeWith(
                code: Int,
                reason: String,
                cause: Throwable? = null,
            ) {
                if (end(MessageChannelClosedException(code, reason, cause))) {
                    webSocket?.close(code, reason)
                }
            }

            /** Ends [incoming] once, after the messages already buffered. */
            private fun end(ending: MessageChannelClosedException): Boolean {
                if (!this.ending.complete(ending)) return false
                messages.close()
                return true
            }

            private companion object {
                const val NORMAL_CLOSURE = 1000
                const val GOING_AWAY = 1001
                const val UNSUPPORTED_DATA = 1003
                const val CONNECTION_FAILED = 1006
                const val INVALID_DATA = 1007
                const val POLICY_VIOLATION = 1008
                const val MESSAGE_TOO_BIG = 1009
            }
        }

        internal data class ServerSentEvent(
            val event: String,
            val data: String,
            val id: String?,
        )

        /** Parses `text/event-stream` per the WHATWG rules. Blocking: call it off the main thread. */
        internal class ServerSentEventParser(
            private val source: BufferedSource,
        ) {
            private var lastEventId: String? = null
            private var skipLineFeed = false

            init {
                // WHATWG strips one leading byte order mark once, at the start of the stream.
                if (source.rangeEquals(0, BYTE_ORDER_MARK)) source.skip(BYTE_ORDER_MARK.size.toLong())
            }

            /** Returns the next dispatched event, or `null` when the stream ends. */
            fun next(): ServerSentEvent? {
                var event = ""
                val data = StringBuilder()
                while (true) {
                    val line = readLine() ?: return null
                    if (line.isEmpty()) {
                        if (data.isNotEmpty()) {
                            return ServerSentEvent(event.ifEmpty { "message" }, data.removeSuffix("\\n").toString(), lastEventId)
                        }
                        event = ""
                        continue
                    }
                    if (line.startsWith(":")) continue
                    val value = line.substringAfter(':', "").removePrefix(" ")
                    when (line.substringBefore(':')) {
                        "event" -> event = value
                        "data" -> data.append(value).append('\\n')
                        "id" -> if ('\\u0000' !in value) lastEventId = value.ifEmpty { null }
                    }
                }
            }

            private fun readLine(): String? {
                if (skipLineFeed) {
                    skipLineFeed = false
                    if (source.request(1) && source.buffer[0] == LINE_FEED) source.skip(1)
                }
                val end = source.indexOfElement(LINE_TERMINATORS)
                if (end == -1L) return null
                val line = source.readUtf8(end)
                skipLineFeed = source.readByte() == CARRIAGE_RETURN
                return line
            }

            private companion object {
                val BYTE_ORDER_MARK = "\\uFEFF".encodeUtf8()
                val LINE_TERMINATORS = "\\r\\n".encodeUtf8()
                const val CARRIAGE_RETURN: Byte = 13
                const val LINE_FEED: Byte = 10
            }
        }

        private class UploadStreams {
            private val streams = mutableSetOf<InputStream>()
            private var closed = false

            @Synchronized
            fun register(stream: InputStream) {
                if (closed) {
                    stream.close()
                    throw IOException("Upload was cancelled")
                }
                streams.add(stream)
            }

            @Synchronized
            fun remove(stream: InputStream) {
                streams.remove(stream)
            }

            fun close() {
                val active = synchronized(this) {
                    closed = true
                    streams.toList().also { streams.clear() }
                }
                for (stream in active) {
                    try {
                        stream.close()
                    } catch (_: Throwable) {
                        // Closing is best effort: the stream is being abandoned.
                    }
                }
            }
        }

        private class UploadRequestBody(
            private val source: ApiUploadSource,
            private val mediaType: okhttp3.MediaType?,
            private val uploads: UploadStreams,
        ) : RequestBody() {
            override fun contentType(): okhttp3.MediaType? = mediaType

            override fun contentLength(): Long = try {
                when (source) {
                    is ApiUploadSource.Bytes -> source.bytes.size.toLong()
                    is ApiUploadSource.FileSource -> source.file.length()
                    is ApiUploadSource.ContentUri -> -1L
                }
            } catch (error: Exception) {
                throw IOException("Upload length could not be read", error)
            }

            override fun writeTo(sink: BufferedSink) {
                try {
                    val stream: InputStream = when (source) {
                        is ApiUploadSource.Bytes -> source.bytes.inputStream()
                        is ApiUploadSource.FileSource -> source.file.inputStream()
                        is ApiUploadSource.ContentUri -> source.contentResolver.openInputStream(source.uri)
                            ?: throw IOException("Content URI could not be opened: ${source.uri}")
                    }
                    uploads.register(stream)
                    try {
                        stream.use { sink.writeAll(it.source()) }
                    } finally {
                        uploads.remove(stream)
                    }
                } catch (error: IOException) {
                    throw error
                } catch (error: Exception) {
                    throw IOException("Upload source failed", error)
                }
            }
        }

        private class ProgressRequestBody(
            private val delegate: RequestBody,
            private val progress: ApiProgress,
        ) : RequestBody() {
            override fun contentType(): okhttp3.MediaType? = delegate.contentType()
            override fun contentLength(): Long = delegate.contentLength()

            override fun writeTo(sink: BufferedSink) {
                try {
                    var sent = 0L
                    val total = contentLength().takeIf { it >= 0 }
                    val counting = object : ForwardingSink(sink) {
                        override fun write(source: okio.Buffer, byteCount: Long) {
                            super.write(source, byteCount)
                            sent += byteCount
                            progress.update(sent, total)
                        }
                    }.buffer()
                    progress.update(0, total)
                    delegate.writeTo(counting)
                    counting.flush()
                } catch (error: IOException) {
                    throw error
                } catch (error: Exception) {
                    throw IOException("Upload progress callback failed", error)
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
        """
    }
}
