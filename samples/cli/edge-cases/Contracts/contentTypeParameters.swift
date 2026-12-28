import Foundation
import GeneratorModels

private let note = ApiTypeSchema.object("Note") { ApiModelProperty.string("text") }

extension EdgeCase {
    /// Operations that declare the `Content-Type` of their body as a parameter.
    static let contentTypeParameters = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Files") {
            ApiService(name: "Uploads", references: [note]) {
                for (name, body) in [
                    ("bytes", .binary(mimeType: "application/octet-stream")),
                    ("file", .file),
                    ("note", .json(note.asRef))
                ] as [(String, ApiRequestBody)] {
                    for (suffix, parameter) in [
                        ("", ApiParameter.header("Content-Type", .string())),
                        ("Maybe", .header("content-type", .string(), propertyName: "mediaType").optional)
                    ] {
                        ApiOperation.post(
                            name: "\(name)\(suffix)",
                            path: .relative("/\(name)\(suffix)".lowercased()),
                            security: .unsecured,
                            parameters: [parameter],
                            requestType: body,
                            responseType: .none,
                            acceptableStatuses: [200],
                        )
                    }
                }
            }
        }
    })
}
