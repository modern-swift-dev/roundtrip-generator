import Foundation
import GeneratorModels
import Testing

struct ApiIdempotencyKeyTests {
    private let archive = ApiOperation.post(name: "archive", path: .relative("/archive"), security: .unsecured, request: nil)

    @Test func `idempotent operation takes a required idempotency key header`() throws {
        let key = try #require(archive.idempotent().idempotencyKeyParameter)

        #expect(key.location == .header)
        #expect(key.propertyName == "idempotencyKey")
        #expect(key.isRequired)
        #expect(key.isString)
    }

    @Test func `idempotent operation can make the key optional`() throws {
        let key = try #require(archive.idempotent(.optional).idempotencyKeyParameter)

        #expect(!key.isRequired)
    }

    @Test func `marking an operation again replaces its idempotency key`() {
        let operation = archive.idempotent(.optional).idempotent(.required)

        #expect(operation.parameters.filter { $0.rawName == "Idempotency-Key" }.count == 1)
        #expect(operation.idempotencyKeyParameter?.isRequired == true)
    }

    @Test func `operations take no idempotency key unless marked`() {
        #expect(archive.idempotencyKeyParameter == nil)
    }
}

private extension ApiOperation {
    var idempotencyKeyParameter: ApiParameter? {
        parameters.first { $0.rawName == "Idempotency-Key" }
    }
}

private extension ApiParameter {
    var isString: Bool {
        if case .string(nil) = dataType {
            return true
        }
        return false
    }
}
