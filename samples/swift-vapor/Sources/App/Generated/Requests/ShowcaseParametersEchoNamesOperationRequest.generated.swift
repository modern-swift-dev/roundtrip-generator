// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseParametersEchoNamesOperationRequest: Sendable {
    public var service: String
    public var values: [String]
    public var security: String
    public var request: String?
    public var eventStreams: String
    public var client: String?
    public var cookies: String
    public var headers: String?
    public var apiKey: String
    public init(service: String, values: [String], security: String, request: String?, eventStreams: String, client: String?, cookies: String, headers: String?, apiKey: String) {
        self.service = service
        self.values = values
        self.security = security
        self.request = request
        self.eventStreams = eventStreams
        self.client = client
        self.cookies = cookies
        self.headers = headers
        self.apiKey = apiKey
    }
}
