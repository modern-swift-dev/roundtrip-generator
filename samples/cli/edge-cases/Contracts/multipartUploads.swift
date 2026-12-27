import Foundation
import GeneratorModels

private let receipt = ApiTypeSchema.object("UploadReceipt") { ApiModelProperty.string("id") }

extension EdgeCase {
    /// Multipart uploads with required, optional, text and repeated parts, next to other parameters.
    static let multipartUploads = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Files") {
                ApiService(name: "Uploads", references: [receipt]) {
                    ApiOperation.postMultipart(
                        name: "upload",
                        path: .relative("/folders/{folder_id}/files"),
                        security: .secured,
                        parameters: [
                            .path("folder_id", .int64(), propertyName: "folderId"),
                            .query("compress", .bool(false)).optional,
                            .header("X-Trace-Id", .string(), propertyName: "traceId").optional
                        ],
                        multiParts: ["file", "metadata", "attachments"],
                        response: receipt.asRef,
                        acceptableStatuses: [200, 201],
                    )
                    .withOptionalMultipartParts(["metadata"])
                    .withTextMultipartParts(["metadata"])
                    .withRepeatedMultipartParts(["attachments"])
                    .withMaxMultipartParts(["attachments": 5])
                    ApiOperation.postMultipart(name: "replaceAvatar", path: .relative("/avatar"), security: .unsecured, multiParts: ["image"])
                }
            }
        },
        kotlinFeatures: [.sharedRuntime, .mocks],
    )
}
