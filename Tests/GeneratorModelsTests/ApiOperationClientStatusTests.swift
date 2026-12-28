import GeneratorModels
import Testing

struct ApiOperationClientStatusTests {
    @Test func `operation copies preserve client only statuses`() {
        let operation = ApiOperation.get(name: "image", path: .relative("/images"), security: .unsecured, acceptableStatuses: [302])
            .withClientOnlyAcceptableStatuses([200])
        let copies = [
            operation.adding([]),
            operation.adaptingRequest { $0 },
            operation.adaptingResponse { $0 },
            operation.renaming(to: "photo"),
            operation.withExtraImports([]),
            operation.withSuccessResponse(status: 302, response: .none),
            operation.withRepeatedMultipartParts([]),
            operation.withOptionalMultipartParts([]),
            operation.withTextMultipartParts([])
        ]

        #expect(copies.allSatisfy { $0.acceptableStatuses == [302] && $0.clientOnlyAcceptableStatuses == [200] })
    }

    @Test func `operation copies preserve multipart maximums`() {
        let operation = ApiOperation.postMultipart(
            name: "feedback",
            path: .relative("/feedback"),
            security: .unsecured,
            multiParts: ["answers", "files"],
        )
        .withRepeatedMultipartParts(["files"])
        .withMaxMultipartParts(["files": 5])
        let copies = [
            operation.adding([]),
            operation.adaptingRequest { $0 },
            operation.adaptingResponse { $0 },
            operation.renaming(to: "other"),
            operation.withExtraImports([]),
            operation.withSuccessResponse(status: 200, response: .none),
            operation.withRepeatedMultipartParts(["files"]),
            operation.withOptionalMultipartParts(["files"]),
            operation.withTextMultipartParts(["answers"]),
            operation.withClientOnlyAcceptableStatuses([201])
        ]

        #expect(copies.allSatisfy { $0.maxMultipartParts == ["files": 5] })
    }

    @Test func `default statuses leave out those without a body for a typed response`() {
        let typed: [ApiOperation] = [
            .post(name: "a", path: .relative("/a"), request: nil, response: .string()),
            .post(name: "b", path: .relative("/b"), responseType: .json(.string())),
            .postMultipart(name: "c", path: .relative("/c"), multiParts: ["file"], response: .string()),
            .delete(name: "d", path: .relative("/d"), response: .string())
        ]
        #expect(typed.map(\.acceptableStatuses) == [[200, 201], [200, 201], [200, 201], [200]])

        let untyped: [ApiOperation] = [
            .post(name: "a", path: .relative("/a"), request: nil),
            .post(name: "b", path: .relative("/b"), responseType: .binary(mimeType: "image/png")),
            .postMultipart(name: "c", path: .relative("/c"), multiParts: ["file"]),
            .delete(name: "d", path: .relative("/d"))
        ]
        #expect(untyped.map(\.acceptableStatuses) == [[200, 201, 204], [200, 201, 204], [200, 201, 204], [200, 204, 205]])

        #expect(ApiOperation.post(name: "a", path: .relative("/a"), request: nil, response: .string(), acceptableStatuses: [200, 204]).acceptableStatuses == [200, 204])
    }
}
