import Foundation
import GeneratorModels

/// Names of members, parameters and local variables in the generated code.
private let names = [
    "values", "cookies", "service", "security", "eventStreams", "messageChannels", "request", "adaptedRequest", "client",
    "headers", "path", "url", "it", "other", "result", "next", "messages",
    "incoming", "registry", "req", "serviceRequest", "serviceResponse", "securityRequest", "requestHeaders", "requestQuery",
    "multipartForm", "messageChannel"
]

private let locations: [(name: String, parameters: [ApiParameter])] = [
    ("Query", names.map { .query($0, .string()) }),
    ("OptionalQuery", names.map { .query($0, .stringArray()).optional }),
    ("Header", names.map { .header($0, .int()) }),
    ("OptionalHeader", names.map { .header($0, .string()).optional }),
    ("Cookie", names.map { .cookie($0, .string()) }),
    ("OptionalCookie", names.map { .cookie($0, .uint()).optional })
]

private let securities: [(name: String, security: ApiAuthorizationHeaderPolicy)] = [("open", .unsecured), ("secured", .secured), ("either", .optional)]

extension EdgeCase {
    /// Parameters and multipart parts named like the members and local variables of the generated code.
    static let parameterNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Library") {
                ApiService(name: "Names") {
                    for name in names {
                        ApiOperation.get(
                            name: "by\(name.prefix(1).uppercased())\(name.dropFirst())",
                            path: .relative("/path/\(name)/{\(name)}"),
                            parameters: [.path(name, .string())],
                            response: .string()
                        )
                    }
                    for (location, parameters) in locations {
                        ApiOperation.get(name: "get\(location)", path: .relative("/\(location)"), parameters: parameters, response: .string())
                    }
                    for (name, security) in securities {
                        ApiOperation.get(
                            name: "\(name)Events",
                            path: .relative("/\(name)/events"),
                            security: security,
                            parameters: locations[0].parameters,
                            events: .eventStream(events: [ApiStreamEvent("name", .string())]),
                        )
                        ApiOperation.webSocket(
                            name: "\(name)Channel",
                            path: .relative("/\(name)/channel"),
                            security: security,
                            parameters: locations[1].parameters,
                            clientMessages: [ApiChannelMessage("leave")],
                            serverMessages: [ApiChannelMessage("name", .string())],
                        )
                        ApiOperation.postMultipart(name: "\(name)Upload", path: .relative("/\(name)/upload"), security: security, multiParts: names)
                        ApiOperation.post(
                            name: "\(name)Binary",
                            path: .relative("/\(name)/binary"),
                            security: security,
                            parameters: locations[2].parameters,
                            requestType: .binary(),
                        )
                    }
                }
            }
        },
        kotlinFeatures: [.mocks],
    )
}
