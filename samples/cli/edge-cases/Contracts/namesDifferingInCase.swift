import Foundation
import GeneratorModels

private let userId = ApiTypeSchema.object("UserId") {
    ApiModelProperty.string("value")
}

private let userID = ApiTypeSchema.object("UserID") {
    ApiModelProperty.string("value")
}

extension EdgeCase {
    /// Two types whose names differ only in case, which would share a file on macOS and Windows.
    static let namesDifferingInCase = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Admin") {
                ApiService(name: "Users", references: [userId, userID]) {
                    ApiOperation.get(name: "getId", path: .relative("/id"), response: userId.asRef)
                    ApiOperation.get(name: "getOther", path: .relative("/other"), response: userID.asRef)
                }
            }
        },
        refusals: [
            .swift: "Duplicate generated Swift file paths, ignoring case",
            .vapor: "Duplicate generated Swift Vapor file paths, ignoring case",
            .kotlin: "has duplicate generated file paths, ignoring case",
            .android: "has duplicate generated file paths, ignoring case",
            .spring: "has duplicate generated file paths, ignoring case"
        ],
    )
}
