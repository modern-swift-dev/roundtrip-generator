import Foundation
import GeneratorBuilder
import GeneratorModels
import SwiftSyntax
import SwiftSyntaxBuilder

/// Generates how every `getNextPage` method loads the `next` URL of a page.
///
/// The URL comes from a server, so only one on the base URL's origin gets the operation's headers and the
/// client's default headers.
struct NextPageSupportGenerator {
    let imports: [ApiImport]

    static let fileName = "NextPage.generated.swift"

    func write(to url: URL) throws {
        try swiftCode().write(to: url.appendingPathComponent(Self.fileName))
    }

    private func swiftCode() -> any Node {
        let source = SourceFileSyntax {
            for value in imports.swiftUniqueImports {
                SwiftImport(name: value.name, annotation: value.annotation).declaration
            }

            SwiftGeneratedSyntax.parse("next page client extension") {
                try ExtensionDeclSyntax(
                    """
                    extension RestClientProtocol {
                        /// Loads the page at `next`, resolved against the base URL.
                        ///
                        /// Only a URL with the base URL's scheme, host and port gets `httpHeaders` and the client's default
                        /// headers. Any other URL is called without them.
                        func nextPage<Page: Decodable & Sendable>(
                            _ next: URL,
                            httpHeaders: [String: String],
                            validStatusCode: [Int]
                        ) async throws -> ApiOperationResult<Page> {
                            guard let baseURL = baseURLProvider.baseURL, let url = next.resolved(against: baseURL) else {
                                return try await execute(request: NextPageRequest(request: .failure(ApiError.invalidURL)), validStatusCode: validStatusCode)
                            }
                            let isSameOrigin = url.hasOrigin(of: baseURL)
                            let headers = isSameOrigin ? httpHeaders : [:]
                            var request = URLRequest(url: url)
                            request.httpMethod = "GET"
                            let hasExplicitAccept = headers.keys.contains { $0.lowercased() == "accept" }
                            if !hasExplicitAccept {
                                request.accept(mimeType: "application/json")
                            }
                            do {
                                try request.addHeaders(headers)
                            } catch {
                                return try await execute(request: NextPageRequest(request: .failure(error)), validStatusCode: validStatusCode)
                            }
                            if isSameOrigin {
                                return try await execute(request: NextPageRequest(request: .success(request)), validStatusCode: validStatusCode)
                            }

                            do {
                                // `execute` adds the client's default headers to every request, so it can't send this one.
                                let response = try await networkService.execute(request: request)
                                try response.checkForStatusCodeValidity(validStatusCode: validStatusCode)
                                guard let data = response.data else {
                                    throw ApiError.emptyResponseBody
                                }
                                do {
                                    return try ApiOperationResult(response: response, value: decoder.decode(Page.self, from: data))
                                } catch {
                                    throw ApiError.responseDecodingFailed(data, error)
                                }
                            } catch {
                                // Rethrows through the client, so that it reports the error like that of any other request.
                                return try await execute(request: NextPageRequest(request: .failure(error)), validStatusCode: validStatusCode)
                            }
                        }
                    }
                    """,
                )
            }

            SwiftGeneratedSyntax.parse("next page request") {
                try StructDeclSyntax(
                    """
                    /// A request that is already built, or the reason why there is none.
                    private struct NextPageRequest: URLRequestConvertible, Sendable {
                        let request: Result<URLRequest, any Error>

                        func buildRequest(baseUrl _: URL?, encoder _: JSONEncoder) throws -> URLRequest {
                            try request.get()
                        }
                    }
                    """,
                )
            }

            SwiftGeneratedSyntax.parse("next page URL extension") {
                try ExtensionDeclSyntax(
                    """
                    private extension URL {
                        /// Resolves the URL against `baseURL` as a directory, with or without its trailing slash.
                        func resolved(against baseURL: URL) -> URL? {
                            guard var directory = URLComponents(url: baseURL, resolvingAgainstBaseURL: true) else {
                                return nil
                            }
                            while directory.percentEncodedPath.hasSuffix("/") {
                                directory.percentEncodedPath.removeLast()
                            }
                            directory.percentEncodedPath += "/"
                            directory.query = nil
                            directory.fragment = nil
                            guard let url = URL(string: absoluteString, relativeTo: directory.url)?.absoluteURL,
                                  var resolved = URLComponents(url: url, resolvingAgainstBaseURL: true) else {
                                return nil
                            }
                            // On Linux, `URLSession` supports a scheme in lower case only.
                            resolved.scheme = resolved.scheme?.lowercased()
                            return resolved.url
                        }

                        func hasOrigin(of other: URL) -> Bool {
                            scheme?.lowercased() == other.scheme?.lowercased()
                                && host?.lowercased() == other.host?.lowercased()
                                && portOrDefault == other.portOrDefault
                        }

                        var portOrDefault: Int? {
                            switch scheme?.lowercased() {
                                case "http": port ?? 80
                                case "https": port ?? 443
                                default: port
                            }
                        }
                    }
                    """,
                )
            }
        }
        return SwiftSyntaxNode(source)
    }
}
