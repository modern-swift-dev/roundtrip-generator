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
            let annotations = ["@Serializable", "@SerialName(\(message.rawName.kotlinStringLiteral))"]
            guard let dataType = message.dataType else {
                return (annotations + ["data object \(KotlinContractName.declaration(message.kotlinTypeName)) : \(name)"]).joined(separator: "\n")
            }
            return KotlinDataClass(
                name: KotlinContractName.declaration(message.kotlinTypeName),
                properties: [dataProperty(dataType)],
                annotations: annotations,
                interfaces: [name],
                includeGeneratedComment: false,
            )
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

    /// The `data` of an event or message.
    func dataProperty(_ dataType: ApiTypeSchema) -> KotlinProperty {
        KotlinProperty(name: "data", dataType: dataType, mappings: options.typeMappings, runtimePackage: options.runtimePackage)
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
                    "val adaptedRequest = \(adaptedRequestExpression())"
                }
                "return this.client.messageChannel("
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
