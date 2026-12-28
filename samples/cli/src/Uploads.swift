import Foundation
import GeneratorModels

extension ApiPackage {
    /// Uploads with every method and response, which only the tests of the Swift client call: they check the method and the
    /// headers that a server receives.
    static let uploads = ApiPackage(
        name: "Uploads",
        targetDirUrl: URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("swift-client/src-uploads/generated"),
        modules: [ApiModule(name: "Uploads", definitions: [.uploadBodies])],
    )
}

private extension ApiService {
    static let uploadBodies: ApiService = {
        let receipt = ApiTypeSchema.object(typeName: "Receipt", properties: [.string("id")])
        let responses: [(name: String, body: ApiResponseBody)] = [
            ("Nothing", .none),
            ("Archive", .binary(mimeType: "application/zip")),
            ("Receipt", .json(receipt.asRef))
        ]
        let bodies: [(name: String, body: ApiRequestBody)] = [
            ("file", .file),
            ("parts", .multiPart(["file"])),
            ("bytes", .binary(mimeType: "application/octet-stream"))
        ]
        let accept = ApiParameter.header("Accept", .string()).optional
        let contentType = ApiParameter.header("Content-Type", .string()).optional
        return ApiService(
            name: "Bodies",
            operations: bodies.flatMap { body in
                zip([HttpMethod.post, .put, .patch], responses).map { method, response in
                    ApiOperation(
                        name: "\(body.name)For\(response.name)",
                        method: method,
                        path: .relative("/\(body.name)/\(response.name.lowercased())"),
                        security: .unsecured,
                        // The Content-Type of a multipart body has its boundary, so callers cannot choose it.
                        parameters: body.name == "parts" ? [accept] : [accept, contentType],
                        request: body.body,
                        response: response.body,
                        acceptableStatuses: [200],
                        extraImports: [],
                    )
                }
            },
            references: [receipt],
        )
    }()
}
