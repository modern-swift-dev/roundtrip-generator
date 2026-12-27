import Api
import Foundation
import RoundTrip
import Testing
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

struct RequestContentTypeTests {
    @Test func `a wildcard upload sends the type of the request`() throws {
        let upload = ShowcaseTransportApi.UploadImageOperation.Request(contentType: "image/png", body: Data([1, 2]))

        let request = try upload.buildRequest(baseUrl: URL(string: "https://example.com"), encoder: JSONEncoder())

        #expect(request.value(forHTTPHeaderField: "Content-Type") == "image/png")
        #expect(request.httpBody == Data([1, 2]))
    }
}
