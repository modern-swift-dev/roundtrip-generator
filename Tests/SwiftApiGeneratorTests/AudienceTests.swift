import Foundation
import GeneratorModels
import SwiftApiGenerator
import Testing

struct AudienceTests {
    @Test func `excludes backend operation and exclusive models`() throws {
        let secret = ApiTypeSchema.object(typeName: "SecretPayload", properties: [.string("secret")])
        let publicType = ApiTypeSchema.object(typeName: "VisiblePayload", properties: [.string("value")])
        let operations = [
            ApiOperation.get(name: "visible", path: .relative("/visible"), security: .unsecured, response: publicType.asRef),
            ApiOperation.get(name: "hidden", path: .relative("/hidden"), security: .unsecured, response: secret.asRef).backendOnly()
        ]
        let package = ApiPackage(name: "Audience", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Records", definitions: [ApiService(name: "Records", operations: operations, references: [secret, publicType])])
        ])
        let files = try ApiPackageGenerator(package: package).generatedFiles()
        let output = files.map(\.contents).joined(separator: "\n")
        #expect(output.contains("VisiblePayload"))
        #expect(!output.contains("SecretPayload"))
        #expect(!output.contains("/hidden"))
    }

    @Test func `generates internal operations and modules`() throws {
        let probe = ApiTypeSchema.object(typeName: "ProbeResult", properties: [.string("value")])
        let fixture = ApiTypeSchema.object(typeName: "TestFixture", properties: [.string("seed")])
        let package = ApiPackage(name: "Audience", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Records", definitions: [ApiService(name: "Records", operations: [
                ApiOperation.get(name: "clientOnly", path: .relative("/client-only"), security: .unsecured, response: probe.asRef).internal()
            ], references: [probe])]),
            ApiModule(name: "Probes", definitions: [ApiService(name: "Health", operations: [
                .get(name: "probe", path: .relative("/probe"), security: .unsecured)
            ])], references: [fixture]).internal()
        ])
        let files = try ApiPackageGenerator(package: package).generatedFiles()
        let output = files.map(\.contents).joined(separator: "\n")
        #expect(output.contains("/client-only"))
        #expect(output.contains("ProbeResult"))
        #expect(output.contains("/probe"))
        #expect(output.contains("TestFixture"))
    }
}
