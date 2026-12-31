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

    @Test(arguments: [ApiRequestBody.json(.string()), .binary(mimeType: "image/png"), .file, .multiPart(["file"])])
    func `a GET with a request body is rejected`(request: ApiRequestBody) {
        let operation = ApiOperation(
            name: "Search",
            method: .get,
            path: .relative("/search"),
            security: .unsecured,
            parameters: [],
            request: request,
            response: .none,
            acceptableStatuses: [200],
            extraImports: [],
        )
        #expect(throws: ApiValidationError.failed(
            "Operation Search sends a request body with GET, which most HTTP clients refuse; use another method, such as POST",
        )) {
            try package(operation).validateContract()
        }
    }

    private static func reading(_ statuses: [Int], publicErrors: [ApiPublicError] = []) -> ApiOperation {
        .get(name: "get", path: .relative("/item"), response: .string(), acceptableStatuses: statuses, publicErrors: publicErrors)
    }

    @Test(arguments: [
        (reading([200, 200]), "declares status 200 more than once"),
        (reading([200]).withClientOnlyAcceptableStatuses([200]), "declares status 200 more than once"),
        (reading([200]).withClientOnlyAcceptableStatuses([404, 404]), "declares status 404 more than once"),
        (reading([200, 409], publicErrors: [.init(status: 409, response: .none)]), "declares status 409 as both an acceptable status and a public error"),
        (
            reading([200], publicErrors: [.init(status: 409, response: .none), .init(status: 409, response: .json(.string()))]),
            "declares public error status 409 more than once",
        ),
        (reading([200], publicErrors: [.init(status: 202, response: .none)]), "has public error status 202, which is not between 400 and 599"),
        (reading([200], publicErrors: [.init(status: 600, response: .none)]), "has public error status 600, which is not between 400 and 599"),
        (reading([99]), "has invalid acceptable status 99"),
        (reading([200, 600]), "has invalid acceptable status 600"),
        (reading([200]).withClientOnlyAcceptableStatuses([600]), "has invalid acceptable status 600"),
        (reading([200]).withSuccessResponse(status: 202, response: .none), "overrides the response of status 202, which it does not accept"),
        (
            reading([200]).withClientOnlyAcceptableStatuses([202]).withSuccessResponse(status: 202, response: .none),
            "overrides the response of status 202, which it does not accept",
        ),
        (
            reading([200, 202]).withSuccessResponse(status: 202, response: .none).withSuccessResponse(status: 202, response: .json(.string())),
            "overrides the response of status 202 more than once",
        ),
        (
            reading([200, 202]).withSuccessResponse(status: 202, response: .none, requiredHeaders: ["Location", "location"]),
            "requires response header location of status 202 more than once",
        ),
        (
            reading([200, 202]).withSuccessResponse(status: 202, response: .none, requiredHeaders: [""]),
            "requires response header \"\" for status 202, which is not a valid HTTP header name",
        ),
        (
            reading([200, 202]).withSuccessResponse(status: 202, response: .none, requiredHeaders: ["Retry After"]),
            "requires response header \"Retry After\" for status 202, which is not a valid HTTP header name",
        )
    ])
    func `response statuses that cannot work are rejected`(operation: ApiOperation, reason: String) {
        #expect(throws: ApiValidationError.failed("Operation Get \(reason)")) {
            try package(operation).validateContract()
        }
    }

    @Test func `a JSON response needs a data type`() {
        #expect(throws: ApiValidationError.failed("Operation Get has a typed response without a data type")) {
            try package(Self.reading([200]).adaptingResponse { _ in nil }).validateContract()
        }
    }

    @Test func `different statuses for responses, public errors and clients are valid`() throws {
        try package(
            Self.reading([200, 202], publicErrors: [.init(status: 400, response: .none), .init(status: 599, response: .json(.string()))])
                .withSuccessResponse(status: 202, response: .none, requiredHeaders: ["Location", "Retry-After"])
                .withClientOnlyAcceptableStatuses([302, 404]),
        ).validateContract()
    }

    @Test func `data types that only an operation uses are validated`() {
        let item = ApiTypeSchema.object(typeName: "Item", properties: [.string("id"), .string("id", propertyName: "other")])

        #expect(throws: ApiValidationError.failed("Model Item declares JSON property id more than once")) {
            try package(.get(name: "get", path: .relative("/item"), response: item)).validateContract()
        }
    }

    @Test(arguments: [
        (ApiTypeSchema.reference(typeName: "Missing"), "Operation Store.Items.Get: missing reference Missing."),
        (.array(.reference(typeName: "Missing", uuid: UUID())), "Operation Store.Items.Get: missing reference Missing."),
        (ApiTypeSchema.object(typeName: "Missing", properties: []).asRef, "Operation Store.Items.Get: missing reference Missing."),
        (
            .object(typeName: "Order", properties: [.object("buyer", of: .reference(typeName: "Missing"))]),
            "Model Order, property buyer: missing reference Missing.",
        ),
        (
            .dynamicObject(typeName: "Event", objectTypes: [(objectTypeName: "sale", objectTypeRawName: "sale", objectType: .reference(typeName: "Missing"))]),
            "Dynamic object Event, object type sale: missing reference Missing.",
        )
    ])
    func `a reference to a model that nothing declares is rejected`(response: ApiTypeSchema, message: String) throws {
        let operation = ApiOperation.get(name: "get", path: .relative("/item"), response: response)
        let error = #expect(throws: ApiValidationError.self) {
            try package(operation).validateContract()
        }
        #expect(try #require(error).localizedDescription.hasPrefix(message))
        try package(operation).validateContract(mappedTypeNames: ["Missing"])
    }

    /// `Catalog` and the service `Blog.Posts` each declare a `Category`. An operation of `Blog.Posts` responds with `response`.
    private func packageWithTwoCategories(ids: (UUID, UUID) = (UUID(), UUID()), response: ApiTypeSchema) -> ApiPackage {
        func category(_ id: UUID) -> ApiTypeSchema {
            .object(typeName: "Category", properties: [.string("name")], uuid: id)
        }
        return ApiPackage(name: "Test", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Catalog", definitions: [], references: [category(ids.0)]),
            ApiModule(name: "Blog", definitions: [
                ApiService(name: "Posts", operations: [.get(name: "get", path: .relative("/post"), response: response)], references: [category(ids.1)])
            ])
        ])
    }

    @Test(arguments: [
        (ApiTypeSchema.reference(typeName: "Category"), "Operation Blog.Posts.Get"),
        (.array(.reference(typeName: "Category", uuid: UUID())), "Operation Blog.Posts.Get"),
        (.object(typeName: "Post", properties: [.object("category", of: .reference(typeName: "Category"))]), "Model Post, property category")
    ])
    func `a reference that several models have the name of is rejected`(response: ApiTypeSchema, user: String) throws {
        let package = packageWithTwoCategories(response: response)
        #expect(throws: ApiValidationError.failed(
            "\(user): the reference Category is ambiguous, because several models have this name: Module Catalog and ApiService Blog.Posts declare one. Refer to the one you mean with .asRef, or with its uuid.",
        )) {
            try package.validateContract()
        }
        try package.validateContract(mappedTypeNames: ["Category"])
    }

    @Test func `an inline type makes a reference to its name ambiguous`() {
        let status = ApiTypeSchema.stringEnum(typeName: "Status", values: [(name: "open", rawName: "open")])
        let order = ApiTypeSchema.object(typeName: "Order", properties: [.stringEnum("status", typeName: "Status", values: [(name: "paid", rawName: "paid")])])
        let get = ApiOperation.get(name: "get", path: .relative("/status"), response: .reference(typeName: "Status"))
        #expect(throws: ApiValidationError.failed(
            "Operation Store.Items.Get: the reference Status is ambiguous, because several models have this name: Package Test and Package Test (in Order) declare one. Refer to the one you mean with .asRef, or with its uuid.",
        )) {
            try package(get, references: [status, order]).validateContract()
        }
    }

    @Test func `a name that several places declare the same model with is not ambiguous`() throws {
        let id = UUID()
        try packageWithTwoCategories(ids: (id, id), response: .reference(typeName: "Category")).validateContract()
        try packageWithTwoCategories(ids: (UUID(), id), response: .reference(typeName: "Category", uuid: id)).validateContract()
    }

    @Test func `types of the application need no declaration`() throws {
        try package(.get(name: "get", path: .relative("/item"), response: .reference(typeName: "External", strict: false))).validateContract()
    }

    @Test func `a default is checked against the enum with the identifier of the reference`() throws {
        let id = UUID()
        let first = ApiTypeSchema.stringEnum(typeName: "Status", values: [(name: "open", rawName: "open")])
        let second = ApiTypeSchema.stringEnum(typeName: "Status", values: [(name: "active", rawName: "active")], uuid: id)
        func list(_ value: String) -> ApiPackage {
            package(
                .get(name: "list", path: .relative("/items"), parameters: [.query("status", .stringEnumValue(type: .reference(typeName: "Status", uuid: id), defaultValue: value))]),
                references: [first, second],
            )
        }
        try list("active").validateContract()
        #expect(throws: ApiValidationError.failed("Operation List has query parameter status whose default open is not a value of its enum")) {
            try list("open").validateContract()
        }
    }

    @Test(arguments: [
        ("/items/{id}", "/items/{name}"),
        ("/items/{id}/parts/{part}", "/items/{part}/parts/{id}"),
        ("/items", "/items"),
        ("/items", "items/")
    ])
    func `two operations with the same method and path are rejected`(first: String, second: String) {
        func get(_ name: String, _ path: String) -> ApiOperation {
            let placeholders = path.split(separator: "/").filter { $0.hasPrefix("{") }.map { String($0.dropFirst().dropLast()) }
            return .get(name: name, path: .relative(path), parameters: placeholders.map { .path($0, .string()) })
        }
        #expect(throws: ApiValidationError.failed(
            "Operations Store.Items.Get and Store.Items.Find have the same route: GET \(first) and GET \(second)",
        )) {
            try package(get("get", first), get("find", second)).validateContract()
        }
    }

    @Test func `two spellings of the same path are the same route`() {
        #expect(throws: ApiValidationError.self) {
            try package(.get(name: "get", path: .relative("/caf%c3%a9")), .get(name: "find", path: .relative("/café"))).validateContract()
        }
    }

    @Test(arguments: [
        ("/items?kind=a", "has a ? in its relative path /items?kind=a; declare a query parameter instead"),
        ("/items#top", "has a # in its relative path /items#top; declare a query parameter instead"),
        ("/items?id={id}", "has a ? in its relative path /items?id={id}; declare a query parameter instead"),
        ("/items//parts", "has an empty segment in its path /items//parts"),
        ("/items/%2E%2e/parts", "has a segment .. in its path /items/%2E%2e/parts, which a URL resolves to another path"),
        ("/items/%FF", "has text in its path /items/%FF that is not valid UTF-8, or a control character"),
        ("/items/%0A", "has text in its path /items/%0A that is not valid UTF-8, or a control character")
    ])
    func `a relative path that targets cannot agree on is rejected`(path: String, reason: String) {
        #expect(throws: ApiValidationError.failed("Operation Get \(reason)")) {
            try package(.get(name: "get", path: .relative(path))).validateContract()
        }
    }

    @Test func `placeholders need text between them`() {
        let parameters: [ApiParameter] = [.path("a", .string()), .path("b", .string())]
        #expect(throws: ApiValidationError.failed("Operation Get has two placeholders without text between them in its path /{a}{b}")) {
            try package(.get(name: "get", path: .relative("/{a}{b}"), parameters: parameters)).validateContract()
        }
    }

    @Test(arguments: ["", "/", "/items/", "items", "/a b/é/%2F/100%/*", "/items/...", "/items:batch"])
    func `other relative paths are valid`(path: String) throws {
        try package(
            .get(name: "get", path: .relative(path)),
            .get(name: "query", path: .absolute("https://example.com/items?kind=a#top")),
        ).validateContract()
    }

    @Test func `operations that differ in method or path are valid`() throws {
        try package(
            .get(name: "get", path: .relative("/items/{id}"), parameters: [.path("id", .string())]),
            .delete(name: "delete", path: .relative("/items/{item_id}"), parameters: [.path("item_id", .string())]),
            .get(name: "mine", path: .relative("/items/mine")),
            .get(name: "parts", path: .relative("/items/{item_id}/parts"), parameters: [.path("item_id", .string())]),
            .get(name: "elsewhere", path: .absolute("https://example.com/items/mine")),
            .get(name: "again", path: .absolute("https://example.com/items/mine")),
        ).validateContract()
    }

    @Test func `a message channel may share the path of another operation but not of another channel`() throws {
        func channel(_ name: String) -> ApiOperation {
            .webSocket(name: name, path: .relative("/items/live"), clientMessages: [ApiChannelMessage("ping")], serverMessages: [ApiChannelMessage("pong")])
        }
        try package(.get(name: "list", path: .relative("/items/live")), channel("watch")).validateContract()

        #expect(throws: ApiValidationError.failed(
            "Operations Store.Items.Watch and Store.Items.Follow have the same route: GET /items/live and GET /items/live",
        )) {
            try package(channel("watch"), channel("follow")).validateContract()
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

    @Test(arguments: ["/items", "/items/{id}/{id}", "/items/{id", "/items/{}", "/items/{other}"])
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
        #expect(throws: ApiValidationError.failed("Operation Upload configures multipart part metdata, which it does not declare")) {
            try package(upload(["file", "metadata"]).withTextMultipartParts(["metdata"])).validateContract()
        }
        for limit in [0, -1] {
            #expect(throws: ApiValidationError.failed("Operation Upload limits the number of file multipart parts to \(limit), which allows none")) {
                try package(upload(["file"]).withRepeatedMultipartParts(["file"]).withMaxMultipartParts(["file": limit])).validateContract()
            }
        }
    }

    @Test(arguments: ["X Trace:Id", "X-Trace ", "X-Trâce", "X-Trace\r\nX-Other", ""])
    func `a header name that HTTP does not allow is rejected`(name: String) {
        #expect(throws: ApiValidationError.failed("Operation Get has header parameter \"\(name)\", which is not a valid HTTP header name")) {
            try package(.get(name: "get", path: .relative("/item"), parameters: [.header(name, .string(), propertyName: "trace")])).validateContract()
        }
    }

    @Test func `every character that HTTP allows in a header name is valid`() throws {
        try package(
            .get(name: "get", path: .relative("/item"), parameters: [.header("azAZ09!#$%&'*+-.^_`|~", .string(), propertyName: "trace")]),
        ).validateContract()
    }

    @Test func `only a boolean property can have a fixed boolean value`() throws {
        func property(_ dataType: ApiTypeSchema) -> ApiModelProperty {
            ApiModelProperty(rawName: "accepted", propertyName: "accepted", dataType: dataType, constraint: .booleanLiteral(true))
        }
        let mismatches: [(ApiTypeSchema, String)] = [
            (.object(typeName: "Terms", properties: [property(.string())]), "Model Terms"),
            (.object(typeName: "Terms", properties: [property(.array(.bool()))]), "Model Terms"),
            (
                .dynamicObject(typeName: "Drawing", objectTypes: [("name", "name", .string())], extraProperties: [property(.string())]),
                "Dynamic object Drawing",
            )
        ]
        for (dataType, subject) in mismatches {
            #expect(throws: ApiValidationError.failed("\(subject) fixes property accepted to a boolean, but it is not one")) {
                try package(references: [dataType]).validateContract()
            }
        }
        // A patch model keeps the fixed value of a property.
        let patched = ApiModelProperty(rawName: "patched", propertyName: "patched", dataType: ApiTypeSchema.bool().asPatchable, constraint: .booleanLiteral(true))
        let terms = ApiTypeSchema.object(typeName: "Terms", properties: [.boolLiteral("accepted", value: true), patched])
        try package(references: [terms]).validateContract()
    }

    @Test(arguments: [("extra", "extra"), ("data", "data"), ("data", "extra")])
    func `a dynamic object can have one name for its data`(dataName: String, alternateName: String) throws {
        let note = ApiTypeSchema.dynamicObject(
            typeName: "Note",
            objectTypePropertyName: "kind",
            objectDataPropertyName: dataName,
            alternateObjectDataPropertyName: alternateName,
            objectTypes: [("text", "text", .string())],
        )
        try package(references: [note]).validateContract()
    }

    @Test(arguments: [("extra", "extra"), ("data", "extra")])
    func `another property of a dynamic object cannot have the name of its data`(dataName: String, alternateName: String) {
        let note = ApiTypeSchema.dynamicObject(
            typeName: "Note",
            objectTypePropertyName: "kind",
            objectDataPropertyName: dataName,
            alternateObjectDataPropertyName: alternateName,
            objectTypes: [("text", "text", .string())],
            extraProperties: [.string("extra")],
        )
        #expect(throws: ApiValidationError.failed("Dynamic object Note declares JSON property extra more than once")) {
            try package(references: [note]).validateContract()
        }
    }
}
