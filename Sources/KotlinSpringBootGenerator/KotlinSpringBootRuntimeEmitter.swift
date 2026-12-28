import Foundation

struct KotlinSpringBootRuntimeEmitter {
    func file(packageName: String) -> KotlinSpringBootGeneratedTextFile {
        KotlinSpringBootGeneratedTextFile(
            relativePath: "src/main/kotlin/\(packageName.kotlinSpringBootPackagePath)/ApiRuntime.kt",
            contents: KotlinSpringBootFileEmitter.render(
                packageName: packageName,
                imports: [
                    "jakarta.servlet.http.HttpServletRequest",
                    "jakarta.servlet.http.HttpServletResponse",
                    "java.nio.charset.StandardCharsets",
                    "java.time.Duration",
                    "java.util.concurrent.Executors",
                    "kotlinx.coroutines.CancellationException",
                    "kotlinx.coroutines.CoroutineExceptionHandler",
                    "kotlinx.coroutines.CoroutineScope",
                    "kotlinx.coroutines.CoroutineStart",
                    "kotlinx.coroutines.SupervisorJob",
                    "kotlinx.coroutines.asCoroutineDispatcher",
                    "kotlinx.coroutines.cancel",
                    "kotlinx.coroutines.delay",
                    "kotlinx.coroutines.ensureActive",
                    "kotlinx.coroutines.flow.Flow",
                    "kotlinx.coroutines.flow.map",
                    "kotlinx.coroutines.isActive",
                    "kotlinx.coroutines.launch",
                    "kotlinx.coroutines.runBlocking",
                    "kotlinx.datetime.LocalTime",
                    "org.springframework.beans.factory.ObjectProvider",
                    "org.springframework.beans.factory.annotation.Value",
                    "org.springframework.web.servlet.mvc.method.annotation.ResponseBodyEmitter",
                    "org.springframework.web.servlet.mvc.method.annotation.SseEmitter",
                    "jakarta.servlet.http.Part",
                    "kotlin.io.encoding.Base64",
                    "kotlin.io.encoding.ExperimentalEncodingApi",
                    "kotlinx.serialization.ExperimentalSerializationApi",
                    "kotlinx.serialization.KSerializer",
                    "kotlinx.serialization.SerializationException",
                    "kotlinx.serialization.Serializable",
                    "kotlinx.serialization.descriptors.PrimitiveKind",
                    "kotlinx.serialization.descriptors.PrimitiveSerialDescriptor",
                    "kotlinx.serialization.descriptors.SerialDescriptor",
                    "kotlinx.serialization.encoding.Decoder",
                    "kotlinx.serialization.encoding.Encoder",
                    "kotlinx.serialization.json.Json",
                    "kotlinx.serialization.json.JsonDecoder",
                    "kotlinx.serialization.json.JsonElement",
                    "kotlinx.serialization.json.JsonEncoder",
                    "org.springframework.context.SmartLifecycle",
                    "org.springframework.context.annotation.Configuration",
                    "org.springframework.http.HttpHeaders",
                    "org.springframework.http.HttpStatus",
                    "org.springframework.http.HttpStatusCode",
                    "org.springframework.http.MediaType",
                    "org.springframework.http.ResponseEntity",
                    "org.springframework.http.converter.HttpMessageConverters",
                    "org.springframework.http.converter.HttpMessageNotReadableException",
                    "org.springframework.http.converter.json.KotlinSerializationJsonHttpMessageConverter",
                    "org.springframework.http.server.ServerHttpResponse",
                    "org.springframework.http.server.ServletServerHttpRequest",
                    "org.springframework.stereotype.Component",
                    "org.springframework.web.context.request.RequestAttributes",
                    "org.springframework.web.context.request.RequestContextHolder",
                    "org.springframework.web.method.HandlerMethod",
                    "org.springframework.web.server.ResponseStatusException",
                    "org.springframework.web.servlet.AsyncHandlerInterceptor",
                    "org.springframework.web.servlet.HandlerInterceptor",
                    "org.springframework.web.servlet.config.annotation.InterceptorRegistry",
                    "org.springframework.web.servlet.config.annotation.WebMvcConfigurer"
                ],
                body: """
                object GeneratedJson {
                    val instance: Json =
                        Json {
                            ignoreUnknownKeys = true
                        }

                    /**
                     * Decodes the JSON body of an operation, answering `400 Bad Request` when it is malformed. Controllers do this
                     * instead of Spring's message converters, which do not treat text and binary data as JSON.
                     */
                    fun <T> decodeBody(
                        serializer: KSerializer<T>,
                        body: ByteArray,
                        request: HttpServletRequest,
                    ): T =
                        try {
                            instance.decodeFromString(serializer, body.decodeToString())
                        } catch (exception: Exception) {
                            throw HttpMessageNotReadableException(
                                "Invalid JSON body: ${exception.message}",
                                exception,
                                ServletServerHttpRequest(request),
                            )
                        }
                }

                object GeneratedFileBody {
                    /**
                     * The bytes of a file, which can have any media type except that of a form: Spring parses forms before a
                     * controller can read their bytes, so those get `415 Unsupported Media Type`.
                     */
                    fun bytes(
                        body: ByteArray,
                        request: HttpServletRequest,
                    ): ByteArray {
                        val contentType = request.contentType.orEmpty().trim().lowercase()
                        if (contentType.startsWith("application/x-www-form-urlencoded") || contentType.startsWith("multipart/")) {
                            throw ResponseStatusException(HttpStatus.UNSUPPORTED_MEDIA_TYPE, "A file cannot have the media type of a form")
                        }
                        return body
                    }
                }

                /** Lets the application's own controllers read and write generated models; generated controllers do not need it. */
                @Configuration
                class GeneratedSerializationConfiguration : WebMvcConfigurer {
                    override fun configureMessageConverters(builder: HttpMessageConverters.ServerBuilder) {
                        builder.configureMessageConvertersList { converters ->
                            converters.add(0, KotlinSerializationJsonHttpMessageConverter(GeneratedJson.instance))
                        }
                    }
                }

                data class GeneratedResponse<T>(
                    val body: T? = null,
                    val status: HttpStatusCode = HttpStatus.OK,
                    val headers: HttpHeaders = HttpHeaders(),
                )

                object GeneratedResponseEntityEncoder {
                    private fun headersWithContentType(
                        headers: HttpHeaders,
                        mediaType: MediaType,
                    ): HttpHeaders = HttpHeaders.copyOf(headers).apply { contentType = mediaType }

                    // The service chooses the concrete type of a wildcard media type.
                    private fun concreteMediaType(
                        headers: HttpHeaders,
                        mediaType: MediaType,
                    ): MediaType {
                        if (mediaType.isConcrete) {
                            return mediaType
                        }
                        val contentType = headers.contentType
                        require(contentType != null && contentType.isConcrete && mediaType.includes(contentType)) {
                            "Expected a response Content-Type covered by $mediaType, got $contentType"
                        }
                        return contentType
                    }

                    private fun validateStatus(
                        response: GeneratedResponse<*>,
                        validStatusCodes: Set<Int>,
                    ) {
                        require(response.status.value() in validStatusCodes) {
                            "Unexpected response status ${response.status.value()}; expected one of $validStatusCodes"
                        }
                    }

                    private fun isBodyAllowed(status: HttpStatusCode): Boolean {
                        val code = status.value()
                        return code !in 100..199 && code != 204 && code != 205 && code != 304
                    }

                    fun empty(
                        response: GeneratedResponse<Unit>,
                        validStatusCodes: Set<Int>,
                    ): ResponseEntity<Unit> {
                        validateStatus(response, validStatusCodes)
                        return ResponseEntity
                            .status(response.status)
                            .headers(response.headers)
                            .build()
                    }

                    fun <T : Any> json(
                        response: GeneratedResponse<T>,
                        serializer: KSerializer<T>,
                        validStatusCodes: Set<Int>,
                    ): ResponseEntity<ByteArray> {
                        validateStatus(response, validStatusCodes)
                        if (!isBodyAllowed(response.status)) {
                            return ResponseEntity
                                .status(response.status)
                                .headers(response.headers)
                                .build()
                        }
                        val body = requireNotNull(response.body) { "Missing response body for status ${response.status.value()}" }
                        return ResponseEntity
                            .status(response.status)
                            .headers(response.headers)
                            .body(GeneratedJson.instance.encodeToString(serializer, body).encodeToByteArray())
                    }

                    fun binary(
                        response: GeneratedResponse<ByteArray>,
                        mediaType: MediaType,
                        validStatusCodes: Set<Int>,
                    ): ResponseEntity<ByteArray> {
                        validateStatus(response, validStatusCodes)
                        if (!isBodyAllowed(response.status)) {
                            return ResponseEntity
                                .status(response.status)
                                .headers(response.headers)
                                .build()
                        }
                        return ResponseEntity
                            .status(response.status)
                            .headers(headersWithContentType(response.headers, concreteMediaType(response.headers, mediaType)))
                            .body(requireNotNull(response.body) { "Missing response body for status ${response.status.value()}" })
                    }
                }

                /** One event of a generated event stream as it is written to SSE: its wire name and JSON `data:` payload, if any. */
                data class GeneratedWireEvent(
                    val name: String,
                    val data: JsonElement? = null,
                )

                /** An event of a generated event stream; each generated event type maps its events to their wire form. */
                interface GeneratedStreamEvent {
                    fun toWireEvent(json: Json): GeneratedWireEvent
                }

                /** An event of a resumable event stream, with the optional SSE `id` that clients resume from. */
                data class StreamMessage<out E>(
                    val event: E,
                    val id: String? = null,
                )

                /**
                 * Runs event streams and message channels, whose sends block while a client does not read. Each one blocks only its own
                 * virtual thread, so a slow client takes no thread from other connections or from the application's `Dispatchers.IO`.
                 */
                internal val generatedConnectionDispatcher = Executors.newVirtualThreadPerTaskExecutor().asCoroutineDispatcher()

                /** Runs connections until the application stops. Once cancelled, it also ends those that open later. */
                internal fun generatedConnectionScope() =
                    CoroutineScope(SupervisorJob() + generatedConnectionDispatcher + CoroutineExceptionHandler { _, _ -> })

                /**
                 * Writes event streams to Spring MVC `SseEmitter`s.
                 *
                 * The emitter never times out (`SseEmitter(0L)`), so `spring.mvc.async.request-timeout` does not cut
                 * streams off. A `: keep-alive` comment is written every `generated.event-streams.keep-alive-interval`
                 * (15 s by default), which also detects disconnected clients: the next failed write cancels the
                 * collection of the service's `Flow`. An event that fails to encode, or an error thrown by the `Flow`,
                 * aborts the connection. So does a write that makes no progress within the web server's own limit, which is
                 * `server.tomcat.connection-timeout` on Tomcat (60 s by default). Open streams end when the application stops,
                 * before graceful shutdown waits for in-flight requests.
                 */
                @Component
                class GeneratedEventStreamEncoder(
                    @Value("\\${generated.event-streams.keep-alive-interval:15s}")
                    private val keepAliveInterval: Duration,
                ) : SmartLifecycle, AsyncHandlerInterceptor, WebMvcConfigurer {
                    @Volatile
                    private var running = false

                    @Volatile
                    private var scope = generatedConnectionScope()

                    fun <E : GeneratedStreamEvent> events(
                        response: GeneratedResponse<Flow<E>>,
                        validStatusCodes: Set<Int>,
                    ): ResponseEntity<SseEmitter> =
                        messages(
                            GeneratedResponse(response.body?.map { StreamMessage(it) }, response.status, response.headers),
                            validStatusCodes,
                        )

                    fun <E : GeneratedStreamEvent> messages(
                        response: GeneratedResponse<Flow<StreamMessage<E>>>,
                        validStatusCodes: Set<Int>,
                    ): ResponseEntity<SseEmitter> {
                        require(response.status.value() in validStatusCodes) {
                            "Unexpected response status ${response.status.value()}; expected one of $validStatusCodes"
                        }
                        val messages = requireNotNull(response.body) { "Missing response body for status ${response.status.value()}" }
                        val headers =
                            HttpHeaders.copyOf(response.headers).apply {
                                contentType = MediaType.TEXT_EVENT_STREAM
                                cacheControl = "no-cache"
                                set("X-Accel-Buffering", "no")
                            }
                        return ResponseEntity
                            .status(response.status)
                            .headers(headers)
                            .body(StreamEmitter(messages.map(::frame)))
                    }

                    override fun addInterceptors(registry: InterceptorRegistry) {
                        registry.addInterceptor(this)
                    }

                    override fun afterConcurrentHandlingStarted(
                        request: HttpServletRequest,
                        response: HttpServletResponse,
                        handler: Any,
                    ) {
                        (request.getAttribute(OPENED_STREAM) as? StreamEmitter)?.start()
                    }

                    override fun start() {
                        if (!scope.isActive) scope = generatedConnectionScope()
                        running = true
                    }

                    override fun stop() {
                        running = false
                        scope.cancel()
                    }

                    override fun isRunning(): Boolean = running

                    private fun <E : GeneratedStreamEvent> frame(message: StreamMessage<E>): String {
                        val event = message.event.toWireEvent(GeneratedJson.instance)
                        return buildString {
                            append("event: ").append(event.name).append('\\n')
                            message.id?.let { id ->
                                require(id.none { it == '\\n' || it == '\\r' || it == '\\u0000' }) { "Invalid event id: $id" }
                                append("id: ").append(id).append('\\n')
                            }
                            val data = event.data
                            if (data == null) {
                                append("data:\\n")
                            } else {
                                append("data: ").append(data.toString()).append('\\n')
                            }
                            append('\\n')
                        }
                    }

                    /**
                     * Collects its frames only once Spring has finished opening the response: Spring writes what an `SseEmitter` was
                     * sent before that on the request thread, which a client that does not read would then hold.
                     */
                    private inner class StreamEmitter(
                        private val frames: Flow<String>,
                    ) : SseEmitter(0L) {
                        override fun extendResponse(outputMessage: ServerHttpResponse) {
                            super.extendResponse(outputMessage)
                            RequestContextHolder
                                .currentRequestAttributes()
                                .setAttribute(OPENED_STREAM, this, RequestAttributes.SCOPE_REQUEST)
                        }

                        fun start() {
                            val job =
                                scope.launch(start = CoroutineStart.LAZY) {
                                    val keepAlive =
                                        launch {
                                            while (true) {
                                                delay(keepAliveInterval.toMillis())
                                                sendFrame(": keep-alive\\n\\n")
                                            }
                                        }
                                    try {
                                        frames.collect { sendFrame(it) }
                                    } catch (exception: CancellationException) {
                                        // The client left or the application stops, unless the `Flow` cancelled itself, such as with a timeout.
                                        ensureActive()
                                        throw IllegalStateException("The event stream was cancelled by its Flow", exception)
                                    }
                                    keepAlive.cancel()
                                }
                            job.invokeOnCompletion { cause ->
                                if (cause == null || cause is CancellationException) {
                                    complete()
                                } else {
                                    completeWithError(cause)
                                }
                            }
                            onError { job.cancel() }
                            onCompletion { job.cancel() }
                            job.start()
                        }

                        private fun sendFrame(frame: String) {
                            send(setOf(ResponseBodyEmitter.DataWithMediaType(frame, textUtf8)))
                        }
                    }

                    private companion object {
                        const val OPENED_STREAM = "generated.event-streams.opened-stream"
                        val textUtf8 = MediaType("text", "plain", StandardCharsets.UTF_8)
                    }
                }

                /** The comma-separated items of an array parameter, without the spaces and tabs around them. Empty items are ignored. */
                fun List<String>.parameterItems(): List<String> = flatMap { it.split(',') }.map { it.trim(' ', '\\t') }.filter { it.isNotEmpty() }

                data class GeneratedSecurityRequest(
                    val request: HttpServletRequest,
                    val operationId: String,
                )

                data class GeneratedMultipartPart(
                    val fileName: String? = null,
                    val contentType: String? = null,
                    val bytes: ByteArray,
                ) {
                    override fun equals(other: Any?): Boolean {
                        if (this === other) return true
                        if (other !is GeneratedMultipartPart) return false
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
                        fun from(part: Part): GeneratedMultipartPart =
                            GeneratedMultipartPart(
                                fileName = part.submittedFileName,
                                contentType = part.contentType,
                                bytes = part.inputStream.use { it.readBytes() },
                            )

                        fun fromAll(
                            name: String,
                            parts: List<Part>?,
                            maximum: Int = Int.MAX_VALUE,
                        ): List<GeneratedMultipartPart> {
                            if (parts.orEmpty().size > maximum) {
                                throw ResponseStatusException(HttpStatus.BAD_REQUEST, "Too many multipart parts: $name")
                            }
                            return parts.orEmpty().map(::from)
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

                /** Compares by content: binary data by its bytes, also inside lists, maps and the generic types of this file. */
                fun Any?.apiContentEquals(other: Any?): Boolean =
                    when {
                        this is ByteArray && other is ByteArray -> contentEquals(other)
                        this is List<*> && other is List<*> -> size == other.size && indices.all { this[it].apiContentEquals(other[it]) }
                        this is Map<*, *> && other is Map<*, *> -> size == other.size && all { (key, value) -> key in other && value.apiContentEquals(other[key]) }
                        this is PatchableValue.Modified<*> && other is PatchableValue.Modified<*> -> value.apiContentEquals(other.value)
                        this is LocalizedData<*> && other is LocalizedData<*> -> values.apiContentEquals(other.values)
                        this is PagedResults<*> && other is PagedResults<*> ->
                            results.apiContentEquals(other.results) && next == other.next && count == other.count
                        else -> this == other
                    }

                /** The hash code that goes with [apiContentEquals]. */
                fun Any?.apiContentHashCode(): Int =
                    when (this) {
                        is ByteArray -> contentHashCode()
                        is List<*> -> fold(1) { result, value -> 31 * result + value.apiContentHashCode() }
                        is Map<*, *> -> entries.sumOf { (key, value) -> key.hashCode() xor value.apiContentHashCode() }
                        is PatchableValue.Modified<*> -> value.apiContentHashCode()
                        is LocalizedData<*> -> values.apiContentHashCode()
                        is PagedResults<*> -> results.apiContentHashCode()
                        else -> hashCode()
                    }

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

                    override fun serialize(
                        encoder: Encoder,
                        value: PatchableValue<T>,
                    ) {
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

                interface GeneratedSecurityMiddleware {
                    suspend fun requireAuthorization(request: GeneratedSecurityRequest)

                    suspend fun authorizeOptional(request: GeneratedSecurityRequest)
                }

                /** Names the operation of a controller method that runs the security middleware. */
                @Target(AnnotationTarget.FUNCTION)
                annotation class GeneratedSecuredOperation(
                    val operationId: String,
                    val optional: Boolean = false,
                )

                /**
                 * Runs the security middleware before Spring binds the parameters and body of a request, so a request the
                 * middleware rejects gets its response even when it is malformed. Blocks the request thread until the
                 * middleware returns.
                 */
                @Component
                class GeneratedSecurityInterceptor(
                    private val security: ObjectProvider<GeneratedSecurityMiddleware>,
                ) : HandlerInterceptor, WebMvcConfigurer {
                    override fun addInterceptors(registry: InterceptorRegistry) {
                        registry.addInterceptor(this)
                    }

                    override fun preHandle(
                        request: HttpServletRequest,
                        response: HttpServletResponse,
                        handler: Any,
                    ): Boolean {
                        val operation = (handler as? HandlerMethod)?.getMethodAnnotation(GeneratedSecuredOperation::class.java)
                        if (operation != null) {
                            runBlocking { security.getObject().authorize(request, operation.operationId, operation.optional) }
                        }
                        return true
                    }
                }

                private const val AUTHORIZED_OPERATION = "generated.security.authorized-operation"

                /**
                 * Runs the middleware for an operation, once per request: the controller calls it again in case the application
                 * does not register [GeneratedSecurityInterceptor], and Spring dispatches an asynchronous request twice.
                 */
                suspend fun GeneratedSecurityMiddleware.authorize(
                    request: HttpServletRequest,
                    operationId: String,
                    optional: Boolean = false,
                ) {
                    if (request.getAttribute(AUTHORIZED_OPERATION) == operationId) return
                    val securityRequest = GeneratedSecurityRequest(request, operationId)
                    if (optional) authorizeOptional(securityRequest) else requireAuthorization(securityRequest)
                    request.setAttribute(AUTHORIZED_OPERATION, operationId)
                }

                /** Accepts every request. Never a bean by default: declare it as one to turn security off. */
                class AllowAllGeneratedSecurityMiddleware : GeneratedSecurityMiddleware {
                    override suspend fun requireAuthorization(request: GeneratedSecurityRequest) = Unit

                    override suspend fun authorizeOptional(request: GeneratedSecurityRequest) = Unit
                }
                """,
            ),
        )
    }
}
