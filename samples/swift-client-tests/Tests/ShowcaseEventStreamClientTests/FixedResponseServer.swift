import Foundation
import NIOCore
import NIOPosix
import Testing

/// Runs a server that answers every request with a chunked event stream made of exactly `chunks`, framing included, then
/// closes the connection. An HTTP server library would always finish the chunks it started.
func withFixedResponseServer(chunks: String, _ body: (URL) async throws -> Void) async throws {
    let server = try await ServerBootstrap(group: MultiThreadedEventLoopGroup.singleton)
        .childChannelInitializer { channel in
            channel.eventLoop.makeCompletedFuture {
                try channel.pipeline.syncOperations.addHandler(FixedResponseHandler(chunks: chunks))
            }
        }
        .bind(host: "127.0.0.1", port: 0)
        .get()
    do {
        let port = try #require(server.localAddress?.port)
        try await body(#require(URL(string: "http://127.0.0.1:\(port)")))
    } catch {
        try? await server.close()
        throw error
    }
    try await server.close()
}

private final class FixedResponseHandler: ChannelInboundHandler {
    typealias InboundIn = ByteBuffer
    typealias OutboundOut = ByteBuffer

    private let chunks: String
    private var request = ""

    init(chunks: String) {
        self.chunks = chunks
    }

    func channelRead(context: ChannelHandlerContext, data: NIOAny) {
        request += String(buffer: unwrapInboundIn(data))
        guard request.hasSuffix("\r\n\r\n") else {
            return
        }
        let headers = "HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nTransfer-Encoding: chunked\r\n\r\n"
        context.writeAndFlush(wrapOutboundOut(ByteBuffer(string: headers + chunks)), promise: nil)
        context.close(promise: nil)
    }
}
