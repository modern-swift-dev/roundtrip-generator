import Foundation
import GeneratorModels
@testable import SwiftApiGenerator
import Testing

struct ReferenceDiagnosticsTests {
    @Test func `missing reference explains scope and identity`() {
        let user = ApiTypeSchema.object(typeName: "User", properties: [.string("name")])
        let otherUser = ApiTypeSchema.object(typeName: "User", properties: [.string("email")])
        let definition = ApiService(name: "Users", operations: [
            .get(name: "getUser", path: .relative("/users"), response: otherUser.asRef)
        ], references: [user])
        do {
            try ApiServiceValidator(definition: definition).validate(moduleName: "Accounts")
            Issue.record("Expected unresolved reference")
        } catch {
            let message = String(describing: error)
            for expected in ["Accounts", "Users", "GetUser", "User", "different UUID", "ApiPackage.commonReferences", "same ApiTypeSchema"] {
                #expect(message.contains(expected))
            }
        }
    }

    @Test func `patch models use the inline types of the original model`() throws {
        let status = ApiTypeSchema.stringEnum(typeName: "Status", values: [(name: "open", rawName: "open")])
        let project = ApiTypeSchema.object("Project") { ApiModelProperty.object("status", of: status) }
        let package = ApiPackage(name: "Admin", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiRestResourceGroup(name: "Admin", resources: [ApiRestResource(dataType: project)]).module()
        ])
        let file = try #require(ApiPackageGenerator(package: package).generatedFiles().first { $0.relativePath.hasSuffix("PatchedProject.generated.swift") })
        #expect(file.contents.contains("PatchableValue<Project.Status>"))
        #expect(!file.contents.contains("enum Status"))
    }
}
