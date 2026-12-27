import Foundation
import GeneratorModels

private let receipt = ApiTypeSchema.object("FileReceipt") { ApiModelProperty.string("id") }

extension EdgeCase {
    /// Files and binary bodies, with fixed and wildcard media types.
    static let fileUploads = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Files") {
            ApiService(name: "Uploads", references: [receipt]) {
                for (name, body) in [
                    ("file", .file),
                    ("json", .binary(mimeType: "application/json")),
                    ("image", .binary(mimeType: "image/*")),
                    ("any", .binary(mimeType: "*/*"))
                ] as [(String, ApiRequestBody)] {
                    ApiOperation.post(
                        name: name,
                        path: .relative("/folders/{folder_id}/\(name)"),
                        security: .unsecured,
                        parameters: [.path("folder_id", .int64(), propertyName: "folderId"), .query("name", .string()).optional],
                        requestType: body,
                        responseType: .json(receipt.asRef),
                        acceptableStatuses: [200],
                    )
                }
            }
        }
    })
}
