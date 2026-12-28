import Foundation
import GeneratorModels

extension EdgeCase {
    /// Two services whose names, joined with those of their operations, read the same: `Admin` `User` `GroupsList`.
    static let clashingOperationNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Admin") {
                ApiService(name: "User") {
                    ApiOperation.get(name: "groupsList", path: .relative("/user/groups"))
                }
                ApiService(name: "UserGroups") {
                    ApiOperation.get(name: "list", path: .relative("/groups"))
                }
            }
        },
        refusals: [
            .typescript: "Operations Admin.User.GroupsList and Admin.UserGroups.List generate the same TypeScript names",
            .express: "operations Admin.User.GroupsList and Admin.UserGroups.List have the same handler name adminUserGroupsList",
            .vapor: "Duplicate generated Swift Vapor file paths",
            .kotlin: "com.example.api.admin.user.GroupsListOperation and com.example.api.admin.usergroups.ListOperation would both have the Swift name AdminUserGroupsListOperation"
        ],
    )
}
