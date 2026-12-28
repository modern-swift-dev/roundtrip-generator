import Foundation
import GeneratorModels

private let names = ["buildRequest", "requestPath", "queryParameters", "httpHeaders", "httpCookies", "toApiRequest", "withAvatar"]

extension EdgeCase {
    /// Parameters named like the functions and properties of the generated request types.
    static let requestMemberNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Library") {
                ApiService(name: "Requests") {
                    ApiOperation.get(
                        name: "search",
                        path: .relative("/search"),
                        parameters: names.map { .query($0, .string()).optional } + [.header("X-Trace", .string(), propertyName: "trace")],
                        response: .string(),
                    )
                    ApiOperation.postMultipart(
                        name: "upload",
                        path: .relative("/upload"),
                        parameters: names.map { .cookie($0, .string()) },
                        multiParts: ["avatar"],
                    )
                }
            }
        },
        // Vapor checks contracts with the rules of the Swift client, whose request types declare members with these names.
        refusals: [.swift: "collide with generated request members", .vapor: "collide with generated request members"],
    )
}
