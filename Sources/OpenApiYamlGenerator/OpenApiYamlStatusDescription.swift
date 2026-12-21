/// The `description` of an OpenAPI response for an HTTP status.
///
/// The table matches what Apple's `HTTPURLResponse.localizedString(forStatusCode:)`, capitalized, returns in English.
/// The generator keeps its own copy because that method does not exist in swift-corelibs-foundation, so generated
/// documents are the same on every platform.
enum OpenApiYamlStatusDescription {
    static func description(forStatus status: Int) -> String {
        if let description = descriptions[status] {
            return description
        }
        return switch status {
            case 100 ..< 200: "Informational"
            case 200 ..< 300: "Success"
            case 300 ..< 400: "Redirected"
            case 400 ..< 500: "Client Error"
            default: "Server Error"
        }
    }

    private static let descriptions: [Int: String] = [
        100: "Continue",
        101: "Switching Protocols",
        200: "No Error",
        201: "Created",
        202: "Accepted",
        203: "Non-Authoritative Information",
        204: "No Content",
        205: "Reset Content",
        206: "Partial Content",
        300: "Multiple Choices",
        301: "Moved Permanently",
        302: "Found",
        303: "See Other",
        304: "Not Modified",
        305: "Needs Proxy",
        307: "Temporarily Redirected",
        400: "Bad Request",
        401: "Unauthorized",
        402: "Payment Required",
        403: "Forbidden",
        404: "Not Found",
        405: "Method Not Allowed",
        406: "Unacceptable",
        407: "Proxy Authentication Required",
        408: "Request Timed Out",
        409: "Conflict",
        410: "No Longer Exists",
        411: "Length Required",
        412: "Precondition Failed",
        413: "Request Too Large",
        414: "Requested Url Too Long",
        415: "Unsupported Media Type",
        416: "Requested Range Not Satisfiable",
        417: "Expectation Failed",
        500: "Internal Server Error",
        501: "Unimplemented",
        502: "Bad Gateway",
        503: "Service Unavailable",
        504: "Gateway Timed Out",
        505: "Unsupported Version"
    ]
}
