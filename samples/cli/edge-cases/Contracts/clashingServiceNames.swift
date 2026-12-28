import Foundation
import GeneratorModels

private let error = "services User.GroupItems and UserGroup.Items both generate the type UserGroupItems"

extension EdgeCase {
    /// Two services whose names read the same when joined with those of their modules: `User` `GroupItems`.
    static let clashingServiceNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "User") {
                ApiService(name: "GroupItems") {
                    ApiOperation.get(name: "list", path: .relative("/user/group-items"))
                }
            }
            ApiModule(name: "UserGroup") {
                ApiService(name: "Items") {
                    ApiOperation.get(name: "find", path: .relative("/user-group/items"))
                }
            }
        },
        refusals: [
            .swift: "The generated Swift code would declare the type UserGroupItemsApiAsyncAwaitProtocol twice",
            .kotlin: error,
            .android: error,
            .spring: error,
            .typescript: "Services User.GroupItems and UserGroup.Items generate the same TypeScript names",
            .vapor: "Duplicate generated Swift Vapor file paths"
        ],
        kotlinFeatures: [.koinModule, .mocks],
    )
}
