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
                    "jakarta.websocket.Session",
                    "kotlinx.coroutines.CancellationException",
                    "kotlinx.coroutines.CoroutineExceptionHandler",
                    "kotlinx.coroutines.CoroutineScope",
                    "kotlinx.coroutines.Job",
                    "kotlinx.coroutines.NonCancellable",
                    "kotlinx.coroutines.SupervisorJob",
                    "kotlinx.coroutines.cancelChildren",
                    "kotlinx.coroutines.channels.Channel",
                    "kotlinx.coroutines.delay",
                    "kotlinx.coroutines.flow.Flow",
                    "kotlinx.coroutines.flow.consumeAsFlow",
                    "kotlinx.coroutines.launch",
                    "kotlinx.coroutines.runBlocking",
                    "kotlinx.coroutines.sync.Mutex",
                    "kotlinx.coroutines.sync.withLock",
                    "kotlinx.coroutines.withContext",
                    "kotlinx.serialization.SerializationException",
                    "kotlinx.serialization.json.Json",
                    "kotlinx.serialization.json.JsonElement",
                    "kotlinx.serialization.json.JsonObject",
                    "kotlinx.serialization.json.JsonPrimitive",
                    "kotlinx.serialization.json.buildJsonObject",
                    "org.springframework.beans.factory.annotation.Value",
                    "org.springframework.context.SmartLifecycle",
                    "org.springframework.http.HttpStatus",
                    "org.springframework.http.server.ServerHttpRequest",
                    "org.springframework.http.server.ServerHttpResponse",
                    "org.springframework.http.server.ServletServerHttpRequest",
                    "org.springframework.stereotype.Component",
                    "org.springframework.util.unit.DataSize",
                    "org.springframework.web.server.ResponseStatusException",
                    "org.springframework.web.servlet.HandlerMapping",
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
                    "org.springframework.web.socket.config.annotation.EnableWebSocket",
                    "org.springframework.web.socket.config.annotation.WebSocketHandlerRegistry",
                    "org.springframework.web.socket.server.HandshakeInterceptor",
                    "java.io.IOException",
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

                    /** The comma-separated or repeated values of a query parameter, or null when it is absent. */
                    fun parameterValues(name: String): List<String>? = getParameterValues(name)?.flatMap { it.split(',') }

                    /** The comma-separated or repeated values of a header, or null when it is absent. */
                    fun headerValues(name: String): List<String>? =
                        getHeaders(name)
                            .toList()
                            .flatMap { it.split(',') }
                            .map { it.trim() }
                            .ifEmpty { null }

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

                /**
                 * Serves generated message channels with spring-websocket on Spring MVC.
                 *
                 * A request that is not a WebSocket upgrade answers `426 Upgrade Required` without running security or the service
                 * method. For an upgrade, a `HandshakeInterceptor` runs security, parameter parsing and the service method first,
                 * blocking the request thread on the runtime dispatcher, so their exceptions keep their HTTP error responses. The `Flow` the service
                 * returns is collected once the connection opens, and every send goes through one lock because a `WebSocketSession`
                 * does not allow concurrent sends. A received message is limited to `generated.message-channels.max-message-size`
                 * (1 MiB by default, closing with `1009`), and up to `generated.message-channels.incoming-buffer-size` received messages
                 * (64 by default) wait for the service to consume them, closing with `1008` beyond. The server pings every
                 * `generated.message-channels.ping-interval` (15 s by default) and closes with `1001` a connection that has not answered
                 * the previous ping. A message that Tomcat cannot send within `generated.message-channels.send-timeout` (20 s by
                 * default) ends the connection. Open channels close with `1001` when the application stops.
                 */
                @Component
                @EnableWebSocket
                class GeneratedMessageChannels(
                    @Value("\${generated.message-channels.ping-interval:15s}")
                    private val pingInterval: Duration,
                    @Value("\${generated.message-channels.max-message-size:1MB}")
                    private val maxMessageSize: DataSize,
                    @Value("\${generated.message-channels.incoming-buffer-size:64}")
                    private val incomingBufferSize: Int,
                    @Value("\${generated.message-channels.send-timeout:20s}")
                    private val sendTimeout: Duration,
                ) : SmartLifecycle {
                    @Volatile
                    private var running = false

                    private val scope = CoroutineScope(SupervisorJob() + generatedConnectionDispatcher + CoroutineExceptionHandler { _, _ -> })

                    fun <C : Any> register(
                        registry: WebSocketHandlerRegistry,
                        path: String,
                        decoder: GeneratedClientMessageDecoder<C>,
                        accept: suspend (request: GeneratedHandshakeRequest, incoming: Flow<C>) -> Flow<GeneratedServerMessage>,
                    ) {
                        registry
                            .addHandler(ChannelHandler, path)
                            .addInterceptors(Handshake(decoder, accept))
                            .setAllowedOriginPatterns("*")
                    }

                    override fun start() {
                        running = true
                    }

                    override fun stop() {
                        running = false
                        scope.coroutineContext.cancelChildren()
                    }

                    override fun isRunning(): Boolean = running

                    private inner class Handshake<C : Any>(
                        private val decoder: GeneratedClientMessageDecoder<C>,
                        private val accept: suspend (GeneratedHandshakeRequest, Flow<C>) -> Flow<GeneratedServerMessage>,
                    ) : HandshakeInterceptor {
                        override fun beforeHandshake(
                            request: ServerHttpRequest,
                            response: ServerHttpResponse,
                            wsHandler: WebSocketHandler,
                            attributes: MutableMap<String, Any>,
                        ): Boolean {
                            if (!request.headers.upgrade.equals("websocket", ignoreCase = true)) {
                                response.setStatusCode(HttpStatus.UPGRADE_REQUIRED)
                                response.headers.upgrade = "websocket"
                                return false
                            }
                            val handshakeRequest = GeneratedHandshakeRequest((request as ServletServerHttpRequest).servletRequest)
                            val incoming = Channel<C>(incomingBufferSize)
                            val outgoing = runBlocking(generatedConnectionDispatcher) { accept(handshakeRequest, incoming.consumeAsFlow()) }
                            attributes[CONNECTION] = Connection(decoder, incoming, outgoing)
                            return true
                        }

                        override fun afterHandshake(
                            request: ServerHttpRequest,
                            response: ServerHttpResponse,
                            wsHandler: WebSocketHandler,
                            exception: Exception?,
                        ) = Unit
                    }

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

                        private lateinit var session: WebSocketSession
                        private var job: Job? = null

                        fun open(session: WebSocketSession) {
                            this.session = session
                            (session as? NativeWebSocketSession)
                                ?.getNativeSession(Session::class.java)
                                ?.userProperties
                                ?.put(TOMCAT_SEND_TIMEOUT, sendTimeout.toMillis())
                            job =
                                scope.launch {
                                    val pings = launch { ping() }
                                    val status =
                                        try {
                                            outgoing.collect { send(TextMessage(encode(it))) }
                                            CloseStatus.NORMAL
                                        } catch (exception: CancellationException) {
                                            CloseStatus.GOING_AWAY
                                        } catch (exception: Exception) {
                                            CloseStatus.SERVER_ERROR
                                        }
                                    pings.cancel()
                                    withContext(NonCancellable) { close(status) }
                                }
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
                            job?.cancel()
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
                            if (incoming.trySend(message).isFailure) {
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
                        const val TOMCAT_SEND_TIMEOUT = "org.apache.tomcat.websocket.BLOCKING_SEND_TIMEOUT"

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
