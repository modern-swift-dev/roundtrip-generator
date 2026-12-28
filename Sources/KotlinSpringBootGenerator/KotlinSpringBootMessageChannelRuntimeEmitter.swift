import Foundation
import GeneratorBuilder
import GeneratorModels

/// The runtime that serves message channels with spring-websocket, generated only for packages that declare one, so
/// packages without channels do not depend on spring-websocket.
struct KotlinSpringBootMessageChannelRuntimeEmitter {
    func file(packageName: String) -> KotlinSpringBootGeneratedTextFile {
        let reservedHeaders = ApiMessageChannel.reservedSubprotocolHeaders
            .map { "\($0.kotlinSpringBootStringLiteral),".prepad(4) }.joined(separator: "\n")
        let reservedPrefixes = ApiMessageChannel.reservedSubprotocolHeaderPrefixes.map(\.kotlinSpringBootStringLiteral).joined(separator: ", ")
        return KotlinSpringBootGeneratedTextFile(
            relativePath: "src/main/kotlin/\(packageName.kotlinSpringBootPackagePath)/ApiMessageChannels.kt",
            contents: KotlinSpringBootFileEmitter.render(
                packageName: packageName,
                imports: [
                    "jakarta.servlet.http.HttpServletRequest",
                    "jakarta.servlet.http.HttpServletRequestWrapper",
                    "jakarta.servlet.http.HttpServletResponse",
                    "jakarta.websocket.Session",
                    "kotlinx.coroutines.CancellationException",
                    "kotlinx.coroutines.CompletableDeferred",
                    "kotlinx.coroutines.CoroutineStart",
                    "kotlinx.coroutines.ExperimentalCoroutinesApi",
                    "kotlinx.coroutines.Job",
                    "kotlinx.coroutines.NonCancellable",
                    "kotlinx.coroutines.cancel",
                    "kotlinx.coroutines.channels.Channel",
                    "kotlinx.coroutines.delay",
                    "kotlinx.coroutines.ensureActive",
                    "kotlinx.coroutines.flow.Flow",
                    "kotlinx.coroutines.flow.consumeAsFlow",
                    "kotlinx.coroutines.isActive",
                    "kotlinx.coroutines.job",
                    "kotlinx.coroutines.launch",
                    "kotlinx.coroutines.runBlocking",
                    "kotlinx.coroutines.sync.Mutex",
                    "kotlinx.coroutines.sync.withLock",
                    "kotlinx.coroutines.withContext",
                    "kotlinx.coroutines.withTimeoutOrNull",
                    "kotlinx.serialization.SerializationException",
                    "kotlinx.serialization.json.Json",
                    "kotlinx.serialization.json.JsonElement",
                    "kotlinx.serialization.json.JsonObject",
                    "kotlinx.serialization.json.JsonPrimitive",
                    "kotlinx.serialization.json.buildJsonObject",
                    "org.springframework.beans.factory.SmartInitializingSingleton",
                    "org.springframework.beans.factory.annotation.Value",
                    "org.springframework.context.SmartLifecycle",
                    "org.springframework.core.Ordered",
                    "org.springframework.core.annotation.AnnotatedElementUtils",
                    "org.springframework.http.HttpStatus",
                    "org.springframework.http.server.ServletServerHttpRequest",
                    "org.springframework.http.server.ServletServerHttpResponse",
                    "org.springframework.stereotype.Component",
                    "org.springframework.stereotype.Controller",
                    "org.springframework.util.unit.DataSize",
                    "org.springframework.web.bind.annotation.RequestMethod",
                    "org.springframework.web.method.HandlerMethod",
                    "org.springframework.web.server.ResponseStatusException",
                    "org.springframework.web.servlet.HandlerMapping",
                    "org.springframework.web.servlet.mvc.method.RequestMappingInfo",
                    "org.springframework.web.servlet.mvc.method.RequestMappingInfoHandlerMapping",
                    "org.springframework.web.servlet.mvc.method.annotation.RequestMappingHandlerMapping",
                    "org.springframework.web.socket.BinaryMessage",
                    "org.springframework.web.socket.CloseStatus",
                    "org.springframework.web.socket.PingMessage",
                    "org.springframework.web.socket.PongMessage",
                    "org.springframework.web.socket.SubProtocolCapable",
                    "org.springframework.web.socket.TextMessage",
                    "org.springframework.web.socket.WebSocketHandler",
                    "org.springframework.web.socket.WebSocketMessage",
                    "org.springframework.web.socket.WebSocketSession",
                    "org.springframework.web.socket.adapter.NativeWebSocketSession",
                    "org.springframework.web.socket.server.support.DefaultHandshakeHandler",
                    "java.io.IOException",
                    "java.lang.reflect.Method",
                    "java.time.Duration",
                    "java.util.Base64",
                    "java.util.Collections",
                    "java.util.Enumeration",
                    "java.util.TreeMap"
                ],
                body: #"""
                /** One channel message as it travels in a text frame: `{"type": <wire name>, "data": <data>}`. */
                data class GeneratedWireMessage(
                    val type: String,
                    val data: JsonElement? = null,
                ) {
                    /** The message's data, for a message type that declares a schema. */
                    fun requireData(): JsonElement = data ?: throw SerializationException("Missing data for message '$type'")
                }

                /** A server message of a generated message channel; each generated server message type maps its messages to their wire form. */
                interface GeneratedServerMessage {
                    fun toWireMessage(json: Json): GeneratedWireMessage
                }

                /** Decodes the client messages of a generated message channel from their wire form. */
                interface GeneratedClientMessageDecoder<out M : Any> {
                    /** Returns null for a message type the channel does not declare, and throws when declared data does not decode. */
                    fun fromWireMessage(
                        message: GeneratedWireMessage,
                        json: Json,
                    ): M?
                }

                /** Ends the incoming client messages of a message channel that the client closed with a code other than `1000`, or that failed. */
                class GeneratedMessageChannelClosedException(
                    val status: CloseStatus,
                ) : IOException("Message channel closed: $status")

                /**
                 * The handshake request of a message channel. Header parameters and `Authorization` read through it fall back to the
                 * `roundtrip.header.<base64url(name)>.<base64url(value)>` entries of `Sec-WebSocket-Protocol`, which browsers use because
                 * they cannot set headers on a WebSocket. A header the request really carries wins.
                 */
                class GeneratedHandshakeRequest(
                    request: HttpServletRequest,
                ) : HttpServletRequestWrapper(request) {
                    private val subprotocolHeaders: Map<String, List<String>> =
                        TreeMap<String, List<String>>(String.CASE_INSENSITIVE_ORDER).apply {
                            request
                                .getHeaders("Sec-WebSocket-Protocol")
                                .toList()
                                .flatMap { it.split(',') }
                                .map { it.trim() }
                                .filter { it.startsWith(HEADER_PREFIX) }
                                .mapNotNull { decode(it.removePrefix(HEADER_PREFIX)) }
                                .filterNot { (name, _) -> isReserved(name.lowercase()) }
                                .forEach { (name, value) -> merge(name, listOf(value)) { values, added -> values + added } }
                        }

                    override fun getHeader(name: String): String? = super.getHeader(name) ?: subprotocolHeaders[name]?.first()

                    override fun getHeaders(name: String): Enumeration<String> {
                        val values = super.getHeaders(name)?.toList().orEmpty()
                        return Collections.enumeration(values.ifEmpty { subprotocolHeaders[name].orEmpty() })
                    }

                    override fun getHeaderNames(): Enumeration<String> {
                        val names = super.getHeaderNames()?.toList().orEmpty()
                        return Collections.enumeration(names + subprotocolHeaders.keys.filter { super.getHeader(it) == null })
                    }

                    /** The value of a path variable of the channel's route. */
                    fun pathVariable(name: String): String {
                        @Suppress("UNCHECKED_CAST")
                        val variables = getAttribute(HandlerMapping.URI_TEMPLATE_VARIABLES_ATTRIBUTE) as? Map<String, String>
                        return variables?.get(name) ?: throw ResponseStatusException(HttpStatus.BAD_REQUEST, "Missing path variable '$name'")
                    }

                    /** The values of a query parameter, or null when it is absent. */
                    fun parameterValues(name: String): List<String>? = getParameterValues(name)?.toList()

                    /** The values of a header, or null when it is absent. */
                    fun headerValues(name: String): List<String>? = getHeaders(name).toList().ifEmpty { null }

                    private fun decode(entry: String): Pair<String, String>? {
                        val parts = entry.split('.')
                        if (parts.size != 2) return null
                        return runCatching {
                            String(Base64.getUrlDecoder().decode(parts[0])) to String(Base64.getUrlDecoder().decode(parts[1]))
                        }.getOrNull()
                    }

                    companion object {
                        /** Requires a parameter, answering `400 Bad Request` when it is missing. */
                        fun <T : Any> required(
                            name: String,
                            value: T?,
                        ): T = value ?: throw ResponseStatusException(HttpStatus.BAD_REQUEST, "Missing parameter '$name'")

                        /** Parses a parameter, answering `400 Bad Request` when it does not parse. */
                        fun <T> parse(
                            name: String,
                            block: () -> T,
                        ): T =
                            try {
                                block()
                            } catch (exception: Exception) {
                                throw ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid parameter '$name'", exception)
                            }

                        private const val HEADER_PREFIX = "roundtrip.header."

                        // Headers that browsers and proxies set and servers trust, which a page must not choose through a
                        // subprotocol entry.
                        private val RESERVED_HEADERS =
                            setOf(
                \#(reservedHeaders)
                            )
                        private val RESERVED_HEADER_PREFIXES = listOf(\#(reservedPrefixes))

                        private fun isReserved(name: String): Boolean =
                            name in RESERVED_HEADERS || RESERVED_HEADER_PREFIXES.any { name.startsWith(it) }
                    }
                }

                /** Marks the controller method that opens the message channel of [path]. [GeneratedMessageChannels] routes handshakes to it. */
                @Target(AnnotationTarget.FUNCTION)
                annotation class GeneratedMessageChannelRoute(
                    val path: String,
                )

                /**
                 * Serves generated message channels with spring-websocket on Spring MVC.
                 *
                 * This is the first `HandlerMapping` that Spring asks, and it only knows WebSocket handshakes, so a channel is reachable
                 * whatever other operations match its path. Any other `GET` to a channel answers `426 Upgrade Required` without running
                 * security or the service method, unless an operation serves it. For a handshake, the controller method runs security,
                 * parameter parsing and the service method first, blocking the request thread on the runtime dispatcher, so their
                 * exceptions keep their HTTP error responses and reach the application's advice. The `Flow` the service returns is
                 * collected once the connection opens, and every send goes through one lock because a `WebSocketSession`
                 * does not allow concurrent sends. A received message is limited to `generated.message-channels.max-message-size`
                 * (1 MiB by default, closing with `1009`), and up to `generated.message-channels.incoming-buffer-size` received messages
                 * (64 by default) wait for the service to consume them, closing with `1008` beyond. The server pings every
                 * `generated.message-channels.ping-interval` (15 s by default) and closes with `1001` a connection that has not answered
                 * the previous ping. A message that Tomcat cannot send within `generated.message-channels.send-timeout` (20 s by
                 * default) ends the connection. Channels that are open or opening when the application stops close with `1001`, and later
                 * handshakes are refused with `503`.
                 */
                @Component
                class GeneratedMessageChannels(
                    @Value("\${generated.message-channels.ping-interval:15s}")
                    private val pingInterval: Duration,
                    @Value("\${generated.message-channels.max-message-size:1MB}")
                    private val maxMessageSize: DataSize,
                    @Value("\${generated.message-channels.incoming-buffer-size:64}")
                    private val incomingBufferSize: Int,
                    @Value("\${generated.message-channels.send-timeout:20s}")
                    private val sendTimeout: Duration,
                ) : RequestMappingInfoHandlerMapping(), SmartInitializingSingleton, SmartLifecycle {
                    private val handshakeHandler = DefaultHandshakeHandler()

                    @Volatile
                    private var running = false

                    @Volatile
                    private var scope = generatedConnectionScope()

                    init {
                        order = Ordered.HIGHEST_PRECEDENCE
                    }

                    override fun isHandler(beanType: Class<*>): Boolean = AnnotatedElementUtils.hasAnnotation(beanType, Controller::class.java)

                    override fun getMappingForMethod(
                        method: Method,
                        handlerType: Class<*>,
                    ): RequestMappingInfo? =
                        AnnotatedElementUtils.findMergedAnnotation(method, GeneratedMessageChannelRoute::class.java)?.let {
                            RequestMappingInfo.paths(it.path).methods(RequestMethod.GET).build()
                        }

                    override fun getHandlerInternal(request: HttpServletRequest): HandlerMethod? =
                        if (request.method == "GET" && request.getHeader("Upgrade").equals("websocket", ignoreCase = true)) {
                            super.getHandlerInternal(request)
                        } else {
                            null
                        }

                    /** Answers `426` on the path of every channel, next to the operations, unless a `GET` operation has the same path. */
                    override fun afterSingletonsInstantiated() {
                        val operations = obtainApplicationContext().getBean("requestMappingHandlerMapping", RequestMappingHandlerMapping::class.java)
                        val upgradeRequired = javaClass.getMethod("upgradeRequired", HttpServletResponse::class.java)
                        for (channel in handlerMethods.keys) {
                            val isServed =
                                operations.handlerMethods.keys.any { operation ->
                                    val methods = operation.methodsCondition.methods
                                    (methods.isEmpty() || RequestMethod.GET in methods) && operation.routes.any { it in channel.routes }
                                }
                            if (!isServed) operations.registerMapping(channel, this, upgradeRequired)
                        }
                    }

                    fun upgradeRequired(response: HttpServletResponse) {
                        response.status = HttpStatus.UPGRADE_REQUIRED.value()
                        response.setHeader("Upgrade", "websocket")
                    }

                    /** Runs [accept] and opens the channel with the `Flow` it returns. */
                    fun <C : Any> serve(
                        request: HttpServletRequest,
                        response: HttpServletResponse,
                        decoder: GeneratedClientMessageDecoder<C>,
                        accept: suspend (request: GeneratedHandshakeRequest, incoming: Flow<C>) -> Flow<GeneratedServerMessage>,
                    ) {
                        val incoming = Channel<C>(incomingBufferSize)
                        val outgoing =
                            runBlocking(generatedConnectionDispatcher) { accept(GeneratedHandshakeRequest(request), incoming.consumeAsFlow()) }
                        val connection = Connection(decoder, incoming, outgoing)
                        if (!connection.start()) {
                            response.status = HttpStatus.SERVICE_UNAVAILABLE.value()
                            return
                        }
                        ServletServerHttpResponse(response).use {
                            handshakeHandler.doHandshake(ServletServerHttpRequest(request), it, ChannelHandler, mapOf(CONNECTION to connection))
                        }
                    }

                    override fun start() {
                        if (!scope.isActive) scope = generatedConnectionScope()
                        running = true
                    }

                    /** Waits until the channels are closed, because the web server drops their connections when it stops next. */
                    override fun stop() {
                        running = false
                        scope.cancel()
                        runBlocking { withTimeoutOrNull(CLOSE_TIMEOUT_MILLIS) { scope.coroutineContext.job.join() } }
                    }

                    override fun isRunning(): Boolean = running

                    private object ChannelHandler : WebSocketHandler, SubProtocolCapable {
                        override fun getSubProtocols(): List<String> = listOf("roundtrip")

                        override fun supportsPartialMessages(): Boolean = true

                        override fun afterConnectionEstablished(session: WebSocketSession) = session.connection.open(session)

                        override fun handleMessage(
                            session: WebSocketSession,
                            message: WebSocketMessage<*>,
                        ) = session.connection.receive(message)

                        override fun handleTransportError(
                            session: WebSocketSession,
                            exception: Throwable,
                        ) = Unit

                        override fun afterConnectionClosed(
                            session: WebSocketSession,
                            closeStatus: CloseStatus,
                        ) = session.connection.closed(closeStatus)

                        private val WebSocketSession.connection: Connection<*>
                            get() = attributes[CONNECTION] as Connection<*>
                    }

                    private inner class Connection<C : Any>(
                        private val decoder: GeneratedClientMessageDecoder<C>,
                        private val incoming: Channel<C>,
                        private val outgoing: Flow<GeneratedServerMessage>,
                    ) {
                        private val sends = Mutex()
                        private val text = StringBuilder()
                        private var textSize = 0L

                        @Volatile
                        private var closing = false

                        @Volatile
                        private var awaitingPong = false

                        private val opened = CompletableDeferred<Unit>()
                        private lateinit var session: WebSocketSession
                        private lateinit var job: Job

                        /**
                         * Runs the channel once it is open. Called before the handshake is answered, so that a stop also waits for a channel
                         * whose client already has the answer. Returns whether the application still accepts channels.
                         */
                        @OptIn(ExperimentalCoroutinesApi::class)
                        fun start(): Boolean {
                            // Atomic, so that a channel cancelled before it starts still sends its close frame.
                            job =
                                scope.launch(start = CoroutineStart.ATOMIC) {
                                    val isOpen =
                                        withContext(NonCancellable) { withTimeoutOrNull(OPEN_TIMEOUT_MILLIS) { opened.await() } } != null
                                    if (!isOpen) {
                                        opened.cancel()
                                        return@launch
                                    }
                                    val pings = launch { ping() }
                                    val status =
                                        try {
                                            ensureActive()
                                            outgoing.collect { send(TextMessage(encode(it))) }
                                            CloseStatus.NORMAL
                                        } catch (exception: CancellationException) {
                                            // The channel or the application ends, unless the `Flow` cancelled itself, such as with a timeout.
                                            if (isActive) CloseStatus.SERVER_ERROR else CloseStatus.GOING_AWAY
                                        } catch (exception: Exception) {
                                            CloseStatus.SERVER_ERROR
                                        }
                                    pings.cancel()
                                    withContext(NonCancellable) { close(status) }
                                }
                            val accepted = scope.isActive
                            if (!accepted) opened.cancel()
                            return accepted
                        }

                        fun open(session: WebSocketSession) {
                            this.session = session
                            (session as? NativeWebSocketSession)
                                ?.getNativeSession(Session::class.java)
                                ?.userProperties
                                ?.put(TOMCAT_SEND_TIMEOUT, sendTimeout.toMillis())
                            if (!opened.complete(Unit)) session.close(CloseStatus.SERVER_ERROR)
                        }

                        fun receive(message: WebSocketMessage<*>) {
                            if (closing) return
                            when (message) {
                                is PongMessage -> {
                                    awaitingPong = false
                                }

                                is BinaryMessage -> {
                                    closeLater(CloseStatus.NOT_ACCEPTABLE)
                                }

                                is TextMessage -> {
                                    textSize += message.payload.utf8Size()
                                    if (textSize > maxMessageSize.toBytes()) {
                                        closeLater(CloseStatus.TOO_BIG_TO_PROCESS)
                                        return
                                    }
                                    text.append(message.payload)
                                    if (message.isLast) {
                                        val frame = text.toString()
                                        text.setLength(0)
                                        textSize = 0
                                        receive(frame)
                                    }
                                }
                            }
                        }

                        fun closed(status: CloseStatus) {
                            closing = true
                            if (status.code == CloseStatus.NORMAL.code) {
                                incoming.close()
                            } else {
                                incoming.close(GeneratedMessageChannelClosedException(status))
                            }
                            job.cancel()
                        }

                        private fun receive(frame: String) {
                            val message =
                                try {
                                    val json = GeneratedJson.instance.parseToJsonElement(frame) as JsonObject
                                    val type = (json["type"] as JsonPrimitive).also { require(it.isString) }.content
                                    decoder.fromWireMessage(GeneratedWireMessage(type, json["data"]), GeneratedJson.instance)
                                } catch (exception: Exception) {
                                    closeLater(CloseStatus.BAD_DATA)
                                    return
                                } ?: return
                            val result = incoming.trySend(message)
                            // A closed buffer means that the service stopped reading, so nobody misses the message.
                            if (result.isFailure && !result.isClosed) {
                                closeLater(CloseStatus.POLICY_VIOLATION)
                            }
                        }

                        private suspend fun ping() {
                            while (true) {
                                delay(pingInterval.toMillis())
                                if (awaitingPong) {
                                    close(CloseStatus.GOING_AWAY)
                                    return
                                }
                                awaitingPong = true
                                send(PingMessage())
                            }
                        }

                        private suspend fun send(message: WebSocketMessage<*>) {
                            sends.withLock { session.sendMessage(message) }
                        }

                        private fun closeLater(status: CloseStatus) {
                            closing = true
                            scope.launch { close(status) }
                        }

                        private suspend fun close(status: CloseStatus) {
                            closing = true
                            sends.withLock {
                                if (session.isOpen) {
                                    runCatching { session.close(status) }
                                }
                            }
                        }

                        private fun encode(message: GeneratedServerMessage): String {
                            val wire = message.toWireMessage(GeneratedJson.instance)
                            return buildJsonObject {
                                put("type", JsonPrimitive(wire.type))
                                wire.data?.let { put("data", it) }
                            }.toString()
                        }
                    }

                    private companion object {
                        const val CONNECTION = "generated.message-channels.connection"
                        val PLACEHOLDER = Regex("""\{[^*}/][^}/]*}""")

                        /** The paths of a mapping, without the names of their placeholders. */
                        val RequestMappingInfo.routes: List<String>
                            get() = patternValues.map { it.replace(PLACEHOLDER, "{}") }

                        const val TOMCAT_SEND_TIMEOUT = "org.apache.tomcat.websocket.BLOCKING_SEND_TIMEOUT"

                        /** How long a client that does not read can hold up the end of the application. */
                        const val CLOSE_TIMEOUT_MILLIS = 5_000L

                        /** How long an accepted handshake may take to open its channel. It never opens when the client is already gone. */
                        const val OPEN_TIMEOUT_MILLIS = 5_000L

                        /** The UTF-8 size of a string; each half of a surrogate pair counts 2 bytes, so a pair counts 4. */
                        fun String.utf8Size(): Long =
                            sumOf { char ->
                                when {
                                    char.code < 0x80 -> 1L
                                    char.code < 0x800 || char.isSurrogate() -> 2L
                                    else -> 3L
                                }
                            }
                    }
                }
                """#,
            ),
        )
    }
}
