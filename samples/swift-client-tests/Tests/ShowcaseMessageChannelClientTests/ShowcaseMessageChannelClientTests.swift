import Api
#if canImport(Combine)
    import Combine
#endif
import Foundation
import RoundTrip
import RoundTripREST
import Testing

/// Exercises the generated message channel client of the Swift client sample over a real WebSocket.
@Suite(.timeLimit(.minutes(1))) struct ShowcaseMessageChannelClientTests {
    typealias ServerMessage = ShowcaseWebSocketsApi.ChatOperation.ServerMessage

    @Test func `a said message is accepted, then broadcast with the nickname as its author`() async throws {
        try await withMessageChannelTestServer { server in
            let api = ShowcaseWebSocketsApi(client: makeClient(server))

            let channel = try await api.chat(request: .init(roomId: Room.lobby.rawValue, nickname: "ada", clientVersion: "2.1.0"))
            try await channel.send(.say(.init(requestId: "r1", text: "hello")))
            var messages = channel.makeAsyncIterator()
            let first = try await messages.next()
            let second = try await messages.next()

            guard case let .accepted(receipt) = first else {
                Issue.record("Expected accepted, got \(String(describing: first))")
                return
            }
            #expect(receipt.requestId == "r1")
            guard case let .message(message) = second else {
                Issue.record("Expected message, got \(String(describing: second))")
                return
            }
            #expect(message.messageId == receipt.messageId)
            #expect(message.author == "ada")
            #expect(message.text == "hello")
            #expect(message.sentAt == Date(timeIntervalSince1970: 0))
            #expect(try server.observations.frames.map(jsonObject) == [
                jsonObject(#"{"type":"say","data":{"request_id":"r1","text":"hello"}}"#)
            ])
            #expect(server.observations.handshakes == [.init(authorization: "sample", clientVersion: "2.1.0", nickname: "ada")])
        }
    }

    @Test func `blank text is rejected`() async throws {
        try await withMessageChannelTestServer { server in
            let api = ShowcaseWebSocketsApi(client: makeClient(server))

            let channel = try await api.chat(request: .init(roomId: Room.lobby.rawValue))
            try await channel.send(.say(.init(requestId: "r1", text: "  ")))
            var messages = channel.makeAsyncIterator()
            let first = try await messages.next()

            guard case let .rejected(rejection) = first else {
                Issue.record("Expected rejected, got \(String(describing: first))")
                return
            }
            #expect(rejection.requestId == "r1")
            #expect(rejection.reason == "Text is blank")
        }
    }

    @Test func `typing is sent without data and answered for the anonymous author`() async throws {
        try await withMessageChannelTestServer { server in
            let api = ShowcaseWebSocketsApi(client: makeClient(server))

            let channel = try await api.chat(request: .init(roomId: Room.lobby.rawValue))
            try await channel.send(.typing)
            var messages = channel.makeAsyncIterator()
            let first = try await messages.next()

            guard case let .memberTyping(member) = first else {
                Issue.record("Expected memberTyping, got \(String(describing: first))")
                return
            }
            #expect(member.nickname == "anonymous")
            #expect(try server.observations.frames.map(jsonObject) == [jsonObject(#"{"type":"typing"}"#)])
            #expect(server.observations.handshakes == [.init(authorization: "sample", clientVersion: nil, nickname: nil)])
        }
    }

    @Test func `iteration ends normally after the server closes with 1000`() async throws {
        try await withMessageChannelTestServer { server in
            let api = ShowcaseWebSocketsApi(client: makeClient(server))

            let channel = try await api.chat(request: .init(roomId: Room.lobby.rawValue))
            try await channel.send(.say(.init(requestId: "r1", text: "/close")))
            let received = try await collect(channel)

            try #require(received.count == 1)
            guard case .roomClosing = received[0] else {
                Issue.record("Expected roomClosing, got \(received[0])")
                return
            }
        }
    }

    @Test func `message types the operation does not declare are skipped`() async throws {
        try await withMessageChannelTestServer { server in
            let api = ShowcaseWebSocketsApi(client: makeClient(server))

            let channel = try await api.chat(request: .init(roomId: Room.unknownMessage.rawValue))
            let received = try await collect(channel)

            try #require(received.count == 1)
            guard case .roomClosing = received[0] else {
                Issue.record("Expected roomClosing, got \(received[0])")
                return
            }
        }
    }

    @Test func `a declared message whose data does not decode closes the channel with 1007`() async throws {
        try await withMessageChannelTestServer { server in
            let api = ShowcaseWebSocketsApi(client: makeClient(server))

            let channel = try await api.chat(request: .init(roomId: Room.undecodable.rawValue))
            let (received, error) = await collectUntilError(channel)

            #expect(error?.closeCode == 1007)
            #expect(error?.underlyingError is DecodingError)
            try #require(received.count == 1)
            guard case let .memberTyping(member) = received[0] else {
                Issue.record("Expected memberTyping, got \(received[0])")
                return
            }
            #expect(member.nickname == "ada")
            #expect(await eventually { server.observations.closedConnections == 1 })
        }
    }

    @Test func `a binary message closes the channel with 1003`() async throws {
        try await withMessageChannelTestServer { server in
            let api = ShowcaseWebSocketsApi(client: makeClient(server))

            let channel = try await api.chat(request: .init(roomId: Room.binary.rawValue))
            let (received, error) = await collectUntilError(channel)

            #expect(received.isEmpty)
            #expect(error?.closeCode == 1003)
            #expect(await eventually { server.observations.closedConnections == 1 })
        }
    }

    @Test func `a message larger than 1 MiB closes the channel with 1009`() async throws {
        try await withMessageChannelTestServer { server in
            let api = ShowcaseWebSocketsApi(client: makeClient(server))

            let channel = try await api.chat(request: .init(roomId: Room.oversized.rawValue))
            let (received, error) = await collectUntilError(channel)

            #expect(received.isEmpty)
            #expect(error?.closeCode == 1009)
            #expect((error?.underlyingError as? POSIXError)?.code == .EMSGSIZE)
        }
    }

    @Test func `more server messages than the incoming buffer holds close the channel with 1008`() async throws {
        try await withMessageChannelTestServer { server in
            let api = ShowcaseWebSocketsApi(client: makeClient(server), incomingMessageBufferSize: 2)

            let channel = try await api.chat(request: .init(roomId: Room.flood.rawValue))
            #expect(await eventually { server.observations.floodsSent == 1 })
            // Give the channel time to receive every message before iterating.
            try await Task.sleep(for: .milliseconds(300))
            let (received, error) = await collectUntilError(channel)

            #expect(received.count == 2)
            #expect(error?.closeCode == 1008)
            #expect(await eventually { server.observations.closedConnections == 1 })
        }
    }

    @Test func `a server close other than 1000 ends iteration with its code`() async throws {
        try await withMessageChannelTestServer { server in
            let api = ShowcaseWebSocketsApi(client: makeClient(server))

            let channel = try await api.chat(request: .init(roomId: Room.failing.rawValue))
            let (received, error) = await collectUntilError(channel)

            #expect(received.isEmpty)
            #expect(error?.closeCode == 1011)
        }
    }

    @Test func `a refused handshake throws its status before the channel opens`() async throws {
        try await withMessageChannelTestServer { server in
            let api = ShowcaseWebSocketsApi(client: makeClient(server, apiKey: "wrong"))

            let error = await #expect(throws: ApiError.self) {
                _ = try await api.chat(request: .init(roomId: Room.lobby.rawValue))
            }

            guard case let .invalidStatusCode(status, _) = error else {
                Issue.record("Expected invalidStatusCode, got \(String(describing: error))")
                return
            }
            #expect(status == 401)
            #expect(server.observations.handshakes.isEmpty)
        }
    }

    @Test func `closing the channel ends iteration normally, closes the connection and refuses later sends`() async throws {
        try await withMessageChannelTestServer { server in
            let api = ShowcaseWebSocketsApi(client: makeClient(server))

            let channel = try await api.chat(request: .init(roomId: Room.lobby.rawValue))
            channel.close()
            let received = try await collect(channel)

            #expect(received.isEmpty)
            #expect(await eventually { server.observations.closedConnections == 1 })
            let error = await #expect(throws: MessageChannelError.self) {
                try await channel.send(.typing)
            }
            #expect(error?.closeCode == 1000)
            #expect(server.observations.frames.isEmpty)
        }
    }

    @Test func `cancelling the iterating task closes the connection`() async throws {
        try await withMessageChannelTestServer { server in
            let api = ShowcaseWebSocketsApi(client: makeClient(server))

            let channel = try await api.chat(request: .init(roomId: Room.lobby.rawValue))
            let iteration = Task {
                try await collect(channel)
            }
            try await Task.sleep(for: .milliseconds(100))
            iteration.cancel()

            #expect(await eventually { server.observations.closedConnections == 1 })
            #expect(try await iteration.value.isEmpty)
        }
    }

    @Test func `messages sent from concurrent tasks each arrive whole`() async throws {
        try await withMessageChannelTestServer { server in
            let api = ShowcaseWebSocketsApi(client: makeClient(server))

            let channel = try await api.chat(request: .init(roomId: Room.lobby.rawValue))
            try await withThrowingTaskGroup(of: Void.self) { group in
                for index in 0 ..< 20 {
                    group.addTask {
                        try await channel.send(.say(.init(requestId: "r\(index)", text: "hello")))
                    }
                }
                try await group.waitForAll()
            }

            #expect(await eventually { server.observations.frames.count == 20 })
            let requestIds = try server.observations.frames.map { frame in
                try #require((jsonObject(frame)["data"] as? NSDictionary)?["request_id"] as? String)
            }
            #expect(Set(requestIds) == Set((0 ..< 20).map { "r\($0)" }))
        }
    }
}

/// Every server message until iteration ends.
private func collect<Server>(_ channel: MessageChannel<some MessageChannelClientMessage, Server>) async throws -> [Server] {
    var received: [Server] = []
    for try await message in channel {
        received.append(message)
    }
    return received
}

/// The server messages until iteration throws, and the error it threw.
private func collectUntilError<Server>(
    _ channel: MessageChannel<some MessageChannelClientMessage, Server>
) async -> (received: [Server], error: MessageChannelError?) {
    var received: [Server] = []
    do {
        for try await message in channel {
            received.append(message)
        }
        Issue.record("Expected iteration to throw")
        return (received, nil)
    } catch let error as MessageChannelError {
        return (received, error)
    } catch {
        Issue.record("Expected MessageChannelError, got \(error)")
        return (received, nil)
    }
}

/// Whether a condition holds within 5 seconds.
private func eventually(_ condition: () -> Bool) async -> Bool {
    let deadline = ContinuousClock.now + .seconds(5)
    while !condition() {
        guard ContinuousClock.now < deadline else {
            return false
        }
        try? await Task.sleep(for: .milliseconds(10))
    }
    return true
}

/// A JSON object, to compare frames without depending on key order.
private func jsonObject(_ text: String) throws -> NSDictionary {
    try #require(JSONSerialization.jsonObject(with: Data(text.utf8)) as? NSDictionary)
}

private func makeClient(_ server: MessageChannelTestServer, apiKey: String = "sample") -> RestClient {
    #if canImport(Combine)
        return RestClient(
            baseURLProvider: FixedBaseURL(baseURL: server.baseURL),
            apiKeyProvider: FixedApiKey(apiKey: apiKey),
            service: NetworkService(configuration: .ephemeral),
            headerProvider: nil,
            errorSubject: PassthroughSubject(),
        )
    #else
        return RestClient(
            baseURLProvider: FixedBaseURL(baseURL: server.baseURL),
            apiKeyProvider: FixedApiKey(apiKey: apiKey),
            service: NetworkService(configuration: .ephemeral),
            headerProvider: nil,
        )
    #endif
}

private struct FixedBaseURL: BaseURLProvider {
    let baseURL: URL?
}

private struct FixedApiKey: ApiKeyProvider {
    let apiKey: String?
}
