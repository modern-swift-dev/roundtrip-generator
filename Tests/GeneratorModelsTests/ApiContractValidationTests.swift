import Foundation
import GeneratorModels
import Testing

struct ApiContractValidationTests {
    private func package(_ operations: ApiOperation..., references: [ApiTypeSchema] = []) -> ApiPackage {
        ApiPackage(name: "Test", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Store", definitions: [ApiService(name: "Items", operations: operations)])
        ], references: references)
    }

    private func upload(_ parts: [String]) -> ApiOperation {
        .postMultipart(name: "upload", path: .relative("/upload"), security: .unsecured, multiParts: parts)
    }

    @Test func `a well formed contract is valid`() throws {
        let state = ApiTypeSchema.stringEnum(typeName: "State", values: [(name: "open", rawName: "OPEN")], initialValue: "open")
        let item = ApiTypeSchema.object(typeName: "Item", properties: [.string("name"), .array("states", of: state.asRef)])
        try package(
            .get(name: "list", path: .relative("/items"), parameters: [.query("state", .stringEnumValue(type: state.asRef, defaultValue: "OPEN"))]),
            .get(name: "get", path: .relative("/items/{id}"), parameters: [.path("id", .string())]),
            .get(name: "getElsewhere", path: .absolute("https://example.com/items/{id}?full=1"), parameters: [.path("id", .string())]),
            upload(["file", "note"]).withRepeatedMultipartParts(["file"]).withMaxMultipartParts(["file": 2]),
            references: [state, item],
        ).validateContract()
    }

    @Test(arguments: [
        (
            ApiTypeSchema.object(typeName: "Item", properties: [.string("a_b", propertyName: "same"), .string("c", propertyName: "same")]),
            "Model Item declares property same more than once",
        ),
        (.object(typeName: "Item", properties: [.string("id"), .int("id", propertyName: "other")]), "Model Item declares JSON property id more than once"),
        (.stringEnum(typeName: "State", values: []), "Enum State has no values"),
        (
            .stringEnum(typeName: "State", values: [(name: "a", rawName: "a")], initialValue: "b"),
            "Enum State has no case for its initial value b",
        ),
        (.intEnum(typeName: "Rank", values: [(name: "a", rawValue: 1), (name: "b", rawValue: 1)]), "Enum Rank declares value 1 more than once"),
        (.array(.double(.nan)), "Double initial value must be finite"),
        (.dynamicObject(typeName: "Event", objectTypes: []), "Dynamic object Event has no object types")
    ])
    func `an invalid data type is rejected`(dataType: ApiTypeSchema, message: String) {
        #expect(throws: ApiValidationError.failed(message)) {
            try package(references: [dataType]).validateContract()
        }
    }

    @Test func `data types that only an operation uses are validated`() {
        let item = ApiTypeSchema.object(typeName: "Item", properties: [.string("id"), .string("id", propertyName: "other")])

        #expect(throws: ApiValidationError.failed("Model Item declares JSON property id more than once")) {
            try package(.get(name: "get", path: .relative("/item"), response: item)).validateContract()
        }
    }

    @Test func `an operation is declared once per service`() {
        #expect(throws: ApiValidationError.failed("Operation Store.Items.Get is declared more than once")) {
            try package(.get(name: "get", path: .relative("/a")), .get(name: "get", path: .relative("/b"))).validateContract()
        }
    }

    @Test func `parameter names are unique per location and headers ignore case`() throws {
        #expect(throws: ApiValidationError.failed("Operation Get declares header parameter x-trace more than once")) {
            try package(.get(name: "get", path: .relative("/"), parameters: [
                .header("X-Trace", .string(), propertyName: "a"),
                .header("x-trace", .string(), propertyName: "b")
            ])).validateContract()
        }
        try package(.get(name: "get", path: .relative("/"), parameters: [
            .query("id", .string(), propertyName: "a"),
            .query("ID", .string(), propertyName: "b"),
            .header("id", .string(), propertyName: "c")
        ])).validateContract()
    }

    @Test func `a resumable stream reserves the last event id header`() {
        let watch = ApiOperation.get(
            name: "watch",
            path: .relative("/watch"),
            parameters: [.header("last-event-id", .string(), propertyName: "resumeFrom")],
            events: .eventStream(resumable: true, events: [ApiStreamEvent("done")]),
        )

        #expect(throws: ApiValidationError.failed("Operation Watch declares header parameter Last-Event-ID more than once")) {
            try package(watch).validateContract()
        }
    }

    @Test(arguments: ["/items", "/items/{id}/{id}", "/items/{id", "/items/{}", "/items/{other}", "/items?id={id}"])
    func `path placeholders match the path parameters`(path: String) {
        #expect(throws: ApiValidationError.failed("Operation Get has path parameters that do not match the placeholders of \(path)")) {
            try package(.get(name: "get", path: .relative(path), parameters: [.path("id", .string())])).validateContract()
        }
    }

    @Test func `multipart configuration names declared parts`() {
        #expect(throws: ApiValidationError.failed("Operation Upload configures multipart part typo, which it does not declare")) {
            try package(upload(["file"]).withRepeatedMultipartParts(["typo"])).validateContract()
        }
        #expect(throws: ApiValidationError.failed("Operation Upload limits the number of file multipart parts, which it does not repeat")) {
            try package(upload(["file"]).withMaxMultipartParts(["file": 2])).validateContract()
        }
    }
}
