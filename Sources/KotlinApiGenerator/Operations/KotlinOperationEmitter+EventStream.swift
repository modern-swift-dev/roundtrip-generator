import Foundation
import GeneratorBuilder
import GeneratorModels

extension KotlinOperationEmitter {
    /// The sealed `Event` interface nested in the operation object, with one data class per event
    /// with data and one data object per data-less event.
    func eventTypeDeclaration(stream: ApiEventStream) -> String {
        let members = stream.events.map { event in
            guard let dataType = event.dataType else {
                return "data object \(event.kotlinTypeName) : Event"
            }
            return Block {
                "data class \(event.kotlinTypeName)("
                Indentation {
                    "val data: \(dataType.kotlinTypeDeclaration(options: options)),"
                }
                ") : Event"
            }
            .toString()
        }
        return Block {
            "sealed interface Event {"
            Indentation {
                members.joined(separator: "\n\n")
            }
            "}"
        }
        .toString()
    }
}

extension KotlinOperationEmitter {
    /// Maps a parsed server-sent event to the operation's event type, or `nil` for an undeclared event name.
    func decodeEventDeclaration(stream: ApiEventStream) -> any Node {
        let branches = stream.events.map { event -> any Node in
            let eventName = event.rawName.kotlinStringLiteral
            guard let dataType = event.dataType else {
                return "\(eventName) -> Event.\(event.kotlinTypeName)"
            }
            let typeDeclaration = dataType.kotlinTypeDeclaration(options: options)
            let responseType = "ApiResponseType<\(typeDeclaration)>(typeName = \(typeDeclaration.kotlinStringLiteral), mimeType = \("application/json".kotlinStringLiteral))"
            return "\(eventName) -> Event.\(event.kotlinTypeName)(decoder.decode(event.data, \(responseType)))"
        }
        return Block {
            "suspend fun decodeEvent("
            Indentation {
                "event: ServerSentEvent,"
                "decoder: ServerSentEventDataDecoder,"
            }
            "): Event? ="
            Indentation {
                "when (event.event) {"
                Indentation {
                    NodeList(branches)
                    "else -> null"
                }
                "}"
            }
        }
    }

    /// A cold flow: the request, including API key resolution, starts when the flow is collected.
    func eventStreamMethodImplementation(stream: ApiEventStream) -> any Node {
        let requestArgument = operation.security == .unsecured ? "request" : "adaptedRequest"
        let eventStream = Block {
            "client"
            Indentation {
                ".eventStream("
                Indentation {
                    "request = \(requestArgument),"
                    "validStatusCodes = setOf(\(operation.clientAcceptableStatuses.map(String.init).joined(separator: ", "))),"
                    "decodeEvent = \(operation.kotlinOperationTypeName)::decodeEvent,"
                }
                stream.resumable ? ")" : ").map { it.event }"
            }
        }
        return Block {
            "override \(serviceMethodDeclaration(includeProgressDefault: false)) ="
            Indentation {
                if operation.security == .unsecured {
                    eventStream
                } else {
                    "flow {"
                    Indentation {
                        "val adaptedRequest = \(adaptedRequestExpression)"
                        "emitAll("
                        Indentation {
                            "\(eventStream.toString()),"
                        }
                        ")"
                    }
                    "}"
                }
            }
        }
    }
}
