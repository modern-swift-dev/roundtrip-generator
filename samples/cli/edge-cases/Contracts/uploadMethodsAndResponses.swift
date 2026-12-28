import Foundation
import GeneratorModels

private let receipt = ApiTypeSchema.object("UploadReceipt") { ApiModelProperty.string("id") }

extension EdgeCase {
    /// Uploads with every method and every kind of response.
    static let uploadMethodsAndResponses = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Files") {
            ApiService(name: "Uploads", references: [receipt]) {
                for (method, methodName) in [(HttpMethod.post, "post"), (.put, "put"), (.patch, "patch")] {
                    for (body, bodyName) in [(ApiRequestBody.file, "File"), (.multiPart(["file"]), "Parts"), (.binary(mimeType: "image/png"), "Bytes")] {
                        for (response, responseName) in [(ApiResponseBody.none, "Nothing"), (.binary(mimeType: "application/zip"), "Archive"), (.json(receipt.asRef), "Receipt")] {
                            ApiOperation(
                                name: "\(methodName)\(bodyName)For\(responseName)",
                                method: method,
                                path: .relative("/\(bodyName)/\(responseName)".lowercased()),
                                security: .unsecured,
                                parameters: [.header("Accept", .string()).optional],
                                request: body,
                                response: response,
                                acceptableStatuses: [200],
                                extraImports: [],
                            )
                        }
                    }
                }
            }
        }
    })
}
