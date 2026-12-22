import Foundation
import GeneratorBuilder
import GeneratorModels
import KotlinSupport

extension KotlinAndroidOperationEmitter {
    /// The serializable `ClientMessage` and `ServerMessage` interfaces nested in the operation object, with one data
    /// class per message with data and one data object per data-less message. kotlinx.serialization codes a message
    /// as the wire format's `{"type": "<wire name>", "data": <data>}` object, with the wire name as the class discriminator.
    func messageTypeDeclarations(channel: ApiMessageChannel) -> String {
        [
            messageTypeDeclaration(name: "ClientMessage", messages: channel.clientMessages),
            messageTypeDeclaration(name: "ServerMessage", messages: channel.serverMessages)
        ]
        .joined(separator: "\n\n")
    }

    private func messageTypeDeclaration(name: String, messages: [ApiChannelMessage]) -> String {
        let members = messages.map { message in
            Block {
                "@Serializable"
                "@SerialName(\(message.rawName.kotlinStringLiteral))"
                if let dataType = message.dataType {
                    "data class \(message.kotlinTypeName)("
                    Indentation {
                        if dataType.usesDirectKotlinByteArraySerializer {
                            "@Serializable(with = ByteArrayBase64Serializer::class)"
                        }
                        "val data: \(dataType.kotlinTypeDeclaration(mappings: options.typeMappings)),"
                    }
                    ") : \(name)"
                } else {
                    "data object \(message.kotlinTypeName) : \(name)"
                }
            }
            .toString()
        }
        return Block {
            "@Serializable"
            "sealed interface \(name) {"
            Indentation {
                members.joined(separator: "\n\n")
            }
            "}"
        }
        .toString()
    }

    /// Suspends until the server accepts the handshake, then returns the open channel.
    func messageChannelMethodImplementation() -> any Node {
        let requestArgument = operation.security == .unsecured ? "request" : "adaptedRequest"
        let operationType = operation.kotlinOperationTypeName
        return Block {
            "override \(serviceMethodDeclaration(includeProgressDefault: false)) {"
            Indentation {
                requestConstruction()
                if operation.security != .unsecured {
                    "val adaptedRequest = \(adaptedRequestExpression)"
                }
                "return client.messageChannel("
                Indentation {
                    "request = \(requestArgument),"
                    "validStatusCodes = setOf(\(validStatusCodes.map(String.init).joined(separator: ", "))),"
                    "clientMessageSerializer = \(operationType).ClientMessage.serializer(),"
                    "serverMessageSerializer = \(operationType).ServerMessage.serializer(),"
                }
                ")"
            }
            "}"
        }
    }
}
