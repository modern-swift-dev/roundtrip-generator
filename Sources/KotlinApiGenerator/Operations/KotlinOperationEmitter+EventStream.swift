import Foundation
import GeneratorBuilder
import GeneratorModels

extension KotlinOperationEmitter {
    /// The sealed interface over the stream events, with one data class per event with data
    /// and one data object per data-less event.
    ///
    /// Event classes are nested, so a payload type whose simple name matches an event class
    /// would resolve to that class. Such payload types are written with their imported or
    /// built-in fully qualified name.
    func eventTypeDeclaration(stream: ApiEventStream, imports: [String]) -> String {
        let eventTypeName = operation.kotlinEventTypeName
        let shadowedNames = Set(stream.events.map(\.kotlinTypeName))
        let importedNames = Dictionary(
            imports.filter { !$0.contains(" as ") }.map { (String($0.split(separator: ".").last ?? ""), $0) },
            uniquingKeysWith: { first, _ in first },
        )
        let qualifiedNames = Self.kotlinBuiltInTypeNames
            .merging(importedNames) { _, imported in imported }
            .filter { shadowedNames.contains($0.key) }
        let members = stream.events.map { event in
            guard let dataType = event.dataType else {
                return "data object \(event.kotlinTypeName) : \(eventTypeName)"
            }
            let typeDeclaration = dataType.kotlinTypeDeclaration(options: options).qualifyingKotlinTypeNames(qualifiedNames)
            return Block {
                "data class \(event.kotlinTypeName)("
                Indentation {
                    "val data: \(typeDeclaration),"
                }
                ") : \(eventTypeName)"
            }
            .toString()
        }
        return Block {
            "sealed interface \(eventTypeName) {"
            Indentation {
                members.joined(separator: "\n\n")
            }
            "}"
        }
        .toString()
    }
}

private extension KotlinOperationEmitter {
    /// Built-in types that generated type declarations name without an import.
    static let kotlinBuiltInTypeNames: [String: String] = [
        "Any": "kotlin.Any",
        "Boolean": "kotlin.Boolean",
        "ByteArray": "kotlin.ByteArray",
        "Double": "kotlin.Double",
        "Float": "kotlin.Float",
        "Int": "kotlin.Int",
        "Long": "kotlin.Long",
        "String": "kotlin.String",
        "List": "kotlin.collections.List",
        "Map": "kotlin.collections.Map"
    ]
}

extension KotlinOperationEmitter {
    /// Maps a parsed server-sent event to the operation's event type, or `nil` for an undeclared event name.
    func decodeEventDeclaration(stream: ApiEventStream) -> any Node {
        let eventTypeName = operation.kotlinEventTypeName
        let branches = stream.events.map { event -> any Node in
            let eventName = event.rawName.kotlinStringLiteral
            guard let dataType = event.dataType else {
                return "\(eventName) -> \(eventTypeName).\(event.kotlinTypeName)"
            }
            let typeDeclaration = dataType.kotlinTypeDeclaration(options: options)
            let responseType = "ApiResponseType<\(typeDeclaration)>(typeName = \(typeDeclaration.kotlinStringLiteral), mimeType = \("application/json".kotlinStringLiteral))"
            return "\(eventName) -> \(eventTypeName).\(event.kotlinTypeName)(decoder.decode(event.data, \(responseType)))"
        }
        return Block {
            "suspend fun decodeEvent("
            Indentation {
                "event: ServerSentEvent,"
                "decoder: ServerSentEventDataDecoder,"
            }
            "): \(eventTypeName)? ="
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

private extension String {
    /// Replaces each unqualified identifier found in `qualifiedNames` with its fully qualified name.
    func qualifyingKotlinTypeNames(_ qualifiedNames: [String: String]) -> String {
        guard !qualifiedNames.isEmpty else {
            return self
        }
        var result = ""
        var identifier = ""
        func flushIdentifier() {
            let isQualified = result.last == "."
            result += isQualified ? identifier : qualifiedNames[identifier] ?? identifier
            identifier = ""
        }
        for character in self {
            if character.isLetter || character.isNumber || character == "_" {
                identifier.append(character)
            } else {
                flushIdentifier()
                result.append(character)
            }
        }
        flushIdentifier()
        return result
    }
}
