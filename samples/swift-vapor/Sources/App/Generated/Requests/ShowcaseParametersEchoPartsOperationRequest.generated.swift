// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseParametersEchoPartsOperationMultipartBody: Sendable {
    public var service: GeneratedMultipartPart?
    public var security: GeneratedMultipartPart?
    public var eventStreams: GeneratedMultipartPart?
    public init(service: GeneratedMultipartPart? = nil, security: GeneratedMultipartPart? = nil, eventStreams: GeneratedMultipartPart? = nil) {
        self.service = service
        self.security = security
        self.eventStreams = eventStreams
    }
}

public struct ShowcaseParametersEchoPartsOperationRequest: Sendable {
    public var apiKey: String
    public var body: ShowcaseParametersEchoPartsOperationMultipartBody
    public init(apiKey: String, body: ShowcaseParametersEchoPartsOperationMultipartBody) {
        self.apiKey = apiKey
        self.body = body
    }
}
