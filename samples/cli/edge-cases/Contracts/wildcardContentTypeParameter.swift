import Foundation
import GeneratorModels

extension EdgeCase {
    /// An upload of any image that declares the `Content-Type` clients add to such an operation themselves.
    static let wildcardContentTypeParameter = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Files") {
                ApiService(name: "Uploads") {
                    ApiOperation.post(
                        name: "image",
                        path: .relative("/image"),
                        security: .unsecured,
                        parameters: [.header("Content-Type", .string()).optional],
                        requestType: .binary(mimeType: "image/*"),
                        responseType: .none,
                        acceptableStatuses: [200],
                    )
                }
            }
        },
        refusals: [
            .typescript: "duplicate request property names",
            .kotlin: "collide with generated request members: [\"contentType\"]",
            .android: "collide with generated request members: [\"contentType\"]"
        ],
    )
}
