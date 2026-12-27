// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseTransportUploadMultipartOperationMultipartBody: Sendable {
    public var file: GeneratedMultipartPart?
    public var metadata: GeneratedMultipartPart?
    public var attachments: [GeneratedMultipartPart]
    public init(file: GeneratedMultipartPart? = nil, metadata: GeneratedMultipartPart? = nil, attachments: [GeneratedMultipartPart] = []) {
        self.file = file
        self.metadata = metadata
        self.attachments = attachments
    }
}

public struct ShowcaseTransportUploadMultipartOperationRequest: Sendable {
    public var compress: Bool
    public var apiKey: String
    public var body: ShowcaseTransportUploadMultipartOperationMultipartBody
    public init(compress: Bool, apiKey: String, body: ShowcaseTransportUploadMultipartOperationMultipartBody) {
        self.compress = compress
        self.apiKey = apiKey
        self.body = body
    }
}
