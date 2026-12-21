import Foundation
@testable import OpenApiYamlGenerator
import Testing

struct OpenApiYamlStatusDescriptionTests {
    @Test func `describes known statuses and falls back to the status class`() {
        #expect(OpenApiYamlStatusDescription.description(forStatus: 101) == "Switching Protocols")
        #expect(OpenApiYamlStatusDescription.description(forStatus: 200) == "No Error")
        #expect(OpenApiYamlStatusDescription.description(forStatus: 422) == "Client Error")
        #expect(OpenApiYamlStatusDescription.description(forStatus: 599) == "Server Error")
    }

    #if canImport(Darwin)
        @Test func `matches Foundation's capitalized status strings on Apple platforms`() {
            for status in 100 ..< 600 {
                #expect(
                    OpenApiYamlStatusDescription.description(forStatus: status) == HTTPURLResponse.localizedString(forStatusCode: status).capitalized,
                    "status \(status)",
                )
            }
        }
    #endif
}
