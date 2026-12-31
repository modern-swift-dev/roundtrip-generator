---
title: "Migrate to a new release"
description: "What changes in your contract, your code, and on the wire when you update the generator."
group: Guides
order: 24
---

# Migrate to a new release

Before 1.0, a minor release can have breaking changes. After you update the generator, read the notes of every release since the one you had, and generate all your targets again. Releases without notes have no section.

## 0.11.0

### Swift clients need roundtrip-swift 4

Change the requirement of your client package to `from: "4.0.0"`. The generated code is the same, but the library reports some errors differently and sends dates in queries and forms with a time zone. Read its [release notes](https://github.com/modern-swift-dev/roundtrip-swift/releases/tag/4.0.0).

### Kotlin Multiplatform and Android projects use Kotlin 2.5

The generated Gradle projects use Kotlin 2.5.0, kotlinx-datetime 0.9.1 and, for Kotlin Multiplatform, KMP-NativeCoroutines 1.0.8. If you include the generated module in a Gradle build of your own, update Kotlin there too, or set `kotlinVersion` and `nativeCoroutinesVersion` in the generator's Gradle options to the versions that you use.

Spring Boot projects keep Kotlin 2.4.21, the version that the BOM of Spring Boot 4.2.1 manages. They also use kotlinx-datetime 0.9.1.

## 0.10.0

### A fixed path segment hides no other operation in Vapor

With `GET /users/me` and `GET /users/{id}/posts`, a Vapor server answered `404` to `/users/me/posts`. It now runs the second operation with `me` as the `id`, as Express and Spring Boot do. Generated controllers register [additional routes](/docs/roundtrip-generator/documentation/vapor-server/#routes-with-a-fixed-segment) for this.

### Spring Boot accepts brackets in a query

Tomcat answered `400` to a query with brackets that are not percent-encoded, such as `?filter[name]=a`, before the request reached the generated controller. The generated `main` now allows them, as Vapor and Express do. An application with a `main` of its own has to [set a property](/docs/roundtrip-generator/documentation/spring-boot-server/#brackets-in-queries).

### Vapor and Spring Boot check fixed boolean values in every body

A `.boolLiteral` property only takes its fixed value, but Vapor and Spring Boot checked this for `PATCH` bodies only. In other bodies the wrong value reached the service. They now answer `400`, as Express does, also when the model is in a list, in another model or in a dynamic object. An optional property may still be absent or `null`.

In Spring Boot, the constructor of the generated class makes the check, so your service can no longer create such a model with the wrong value either: it throws an `IllegalArgumentException`. In Vapor, the check is part of decoding.

### A `GET` with a request body is refused

Only the Android generator refused a `GET` operation with a request body. The Swift and TypeScript clients compiled, but `URLSession` and `fetch` failed every call. `validateContract()`, and with it every generator, now refuses the operation and names it. Use another method, such as `POST`, or send the values as query parameters. This also applies to backend-only operations.

### A `.uint` is a `ULong` in Kotlin

The Kotlin Multiplatform, Android and Spring Boot targets used to generate `UInt`, which has 32 bits, for `.uint` and `.uintArray`. Every other target uses 64 bits, so the clients could not read `5000000000`, and Spring Boot answered it with `400`. They now generate `ULong` in models, parameters, lists, maps, events, messages and defaults. The JSON does not change.

This changes the types in your Kotlin code. After regenerating, write `5uL` or `count.toULong()` where the compiler expects a `ULong`. To keep `UInt`, declare the value as `.uint32` in the contract; the servers then refuse larger values.

### Kotlin targets accept models named like a generic type of the runtime

A model can now have the name `PagedResults`, `LocalizedData`, `DateInterval` or `PatchableValue` in the Kotlin Multiplatform, Android and Spring Boot targets, also next to an operation that returns pages. The services used the runtime's type of that name instead, so most of these contracts did not compile. A model of the package still cannot have such a name, because it would share a package with the runtime; generation now fails and names it. An explicit [type mapping](/docs/roundtrip-generator/documentation/type-mappings/) to another type still replaces the model.

## 0.9.0

### Clients keep credentials on the origin of a request

When a redirect leads to [another origin](/docs/roundtrip-generator/documentation/redirects/), every generated client now drops every header of the app, `Cookie` included, except those for content negotiation and the body. Redirects on the same origin do not change. Regenerate each client, also the one whose runtime other clients use. If an endpoint of your API redirects to a server that needs one of these headers, call that server through an operation with a `.runtime` path.

In Deno and Bun, a redirect to another origin with a user name or password in its URL now fails, as in Node.js and browsers.

### Types with one name in servers

Express used to refuse two types with one name. It now puts the name of the module in front of both, and the name of the service when that is not enough: `V1CatalogProduct` and `V2CatalogProduct`, or `CatalogItemsSummary` and `CatalogStoresSummary`. A type of the package keeps its own name, and so do names that do not clash. A clash that remains, such as two inline types in one model, is still refused.

Vapor and Spring Boot refused types with one name that several API majors share, or that the package declares for each major. [API majors](/docs/roundtrip-generator/documentation/api-majors/) says where these types go. This does not rename types of contracts that were accepted before. An operation in Vapor can now use a type that another module declares, as in Spring Boot and Express.

A `pathPrefix` of `/` or `/api/` used to give paths such as `//v1/items`, except in Vapor. `validateContract()` checks a contract with API majors as the servers generate it, instead of reporting operations with one name in different majors as duplicates.

### References to models that nothing declares are refused

Every generator now refuses a reference to a model that is in no `references` or `commonReferences` list. The Swift client and Vapor already did for operations. Elsewhere the generated code did not compile, or, in the TypeScript client, Express and OpenAPI, the model was generated although it was not registered. Add the model to the `references` of the service, the module or the package. For a type of your application, such as one with an Express schema binding, write `.reference(typeName: "ExternalUser", strict: false)`.

Models that refer to themselves now generate for every target, see [Recursive models](/docs/roundtrip-generator/documentation/models/#models-that-refer-to-themselves). In Express, their data is validated, while references by identifier used to need a schema binding.

In Vapor, a model that others only referred to by identifier can get a longer name when one of them is registered first: `ShopOrdersOrderBuyer` instead of `ShopOrdersBuyer`, as with `.asRef`. Register it before the models that use it to keep the name.

### OpenAPI documents describe what the servers send

These parts of the [OpenAPI document](/docs/roundtrip-generator/documentation/openapi-document/) change, so code generated from it changes too. The servers and their JSON do not.

- `PagedResults` and `LocalizedData` have their properties. Their components were empty objects. A component whose content is not a model is named after it: `LocalizedData` of strings is `LocalizedDataString` instead of `LocalizedDataValue`.
- Unsigned integers have the formats `uint32` and `uint64` instead of `int32` and `int64`, and integers below 64 bits have a range.
- Defaults are on properties instead of on enum components, use the enum's value in JSON, and are gone from the bodies of `PATCH`.
- Each variant of a dynamic object is a component whose name ends in `Variant`. A model or another variant with the same name is refused; rename one of them.

### OpenAPI documents are valid for more contracts

These parts of the [OpenAPI document](/docs/roundtrip-generator/documentation/openapi-document/) change. The servers and their JSON do not.

- All names from the contract are quoted. Readers used to take names such as `1.0`, `Null` or `yes` for another value.
- Two operations with the same `operationId` get new ones, with `_` between the names of the module, service and operation. Every other `operationId` stays the same.
- Component names are ASCII. A type whose name has other characters gets another component name.
- The component of a channel message is named after the message's property name instead of its wire name. They only differ if you set `propertyName`.
- `Authorization` is no longer a header parameter of secured operations. It is only the `apiKey` security scheme.
- Generation now fails when two types would be the same component, including types made from a generic such as `PagedResults`, and when a public operation or model names a type of an internal module without its schema. Rename one of the types, or move the type out of the internal module.
- `OpenApiYamlPackageGeneratorError.duplicateSchemaName` also has the names of both types.

### Patch models only exist with a patch operation

An `ApiRestResource` whose `operationTypes` leave out `.patch` no longer generates its `Patched…` model, which nothing used. If one of your own operations takes the resource's `patchableDatatype`, register it in the resource's `references`.

### Kotlin Multiplatform refuses clashing Swift names

Generation now fails when two types of the Kotlin Multiplatform client would get the same [Swift name](/docs/roundtrip-generator/documentation/kotlin-multiplatform-client/#names-that-swift-sees). Kotlin/Native used to append an underscore to one of them. Rename the module, service, operation or model the error names.

The generated Gradle project now declares the libraries in its public API with `api(…)`, so an app can remove the dependencies it only declared for the client.

### Paths mean the same in every target

The text of a relative path is now [plain text in every target](/docs/roundtrip-generator/documentation/paths/#text-in-a-path):

- **Every target** refuses a relative path with `?` or `#`. Vapor and Spring Boot ignored what follows, and the others took it for a part of the path or lost it. Declare a query parameter instead, or use an absolute or runtime URL. Empty segments, `.`, `..`, and two placeholders without text between them are refused too.
- **Express** servers used to read path text as a pattern: `/items:batch` and `/users/{user-id}` were wrong or never matched, and `/fn(x)` or `/a+b` stopped the server at startup. Routes are also case-sensitive now, as in Vapor and Spring Boot. They are registered on a router of their own, which `registerGeneratedRoutes` adds to your application.
- **Vapor** servers now match paths with spaces and non-ASCII characters. The generator refuses a placeholder in a part of a segment, such as `/files/{name}.json`, which used to answer `404`.
- **Spring Boot** servers now match `*` and other special characters literally. The generator used to refuse them.
- **Swift clients** used to crash on a path with a parameter and a space or non-ASCII character, and encoded such a path twice when it had no parameter. The `requestPath` of a request is now percent-encoded.

### Operations with the same route are refused

Every generator now refuses two operations with the same method and path, whatever the names of their placeholders. Such a contract used to generate a server that answered `500` or never reached the second operation, or that did not start. Remove one of the two operations, or give it another path.

Operations that name the same placeholder differently, such as `GET /users/{id}` and `GET /users/{user_id}/posts`, no longer stop a Vapor server from starting. OpenAPI documents now have one path for `GET /users/{id}` and `DELETE /users/{user_id}`, so a path parameter can have another name than before in the document.

### Statuses that contradict each other are refused

Only the Express generator used to check [success responses and public errors](/docs/roundtrip-generator/documentation/statuses-and-errors/), and no generator refused all repeated statuses. OpenAPI documents then had duplicate keys, or left out the response of a status that the operation did not accept. Every generator now refuses repeated and overlapping statuses, public errors outside 400 to 599, repeated required headers, and success responses for a status that is not acceptable. The error is an `ApiValidationError` that names the operation and the status, also in Express, where it was `TypeScriptBackendGeneratorError.invalidPackage`. Remove the repeated status, or add the missing one to `acceptableStatuses`.

A success response with its own model now compiles in Express.

### Every generator refuses a `garbage` case or variant

A string enum or dynamic object that tolerates unknown values cannot declare a case or variant named `garbage`, because [the generated code adds one](/docs/roundtrip-generator/documentation/unknown-values/). Only the Swift, Vapor and Kotlin generators refused it. TypeScript, Express and OpenAPI now do too. Rename it, or pass `supportGarbage: false`.

### References by name need one model with that name

A reference that only has a name, such as `.reference(typeName: "Category")`, stands for the model with that name. When several models had it, Spring Boot could use the wrong one, Express did not validate the data, and most other generators failed or generated code that did not compile. Every generator now refuses such a reference with an error that names the places that declare a model with this name. Refer to the one you mean with `.asRef`, or with its `uuid`.

### Contracts that could never work are refused

These contracts used to generate code that failed on every call, or that ignored a part of the contract. Every generator now refuses them with an `ApiValidationError` that names the operation or the property:

- A header name that HTTP does not allow, such as `X Trace:Id`.
- A fixed boolean value (`ApiModelPropertyConstraint.booleanLiteral`) on a property that is not a boolean.
- A part in `withTextMultipartParts` that the operation does not declare. OpenAPI documented the misspelled part as binary.
- A maximum below 1 in `withMaxMultipartParts`.
- A JSON response without a data type, `.json(nil)`, which only TypeScript, Express and OpenAPI accepted. Use `.none` for an operation without a response body.

Two generators refuse a contract that only they cannot support:

- Android refuses a `GET` with a request body, which OkHttp cannot send.
- Express refuses a public error whose data has an external type, or a generic one other than `PagedResults`. The server sent such data without validating it, undeclared fields included. Declare the model in the contract.

A dynamic object whose data property is named `extra`, or has the same name as its alternate, was refused by mistake. Every generator now accepts it.

### Dynamic objects keep unknown variants and refuse invalid known ones

In the Swift client and Vapor, the `garbage` case of a dynamic object now has a value, `garbage(GeneratedJSONValue)`, with the full JSON of the unknown variant. It used to lose the discriminator and the payload, and encoded as `__garbage__`. This is a source change: `case .garbage:` still matches, but code that creates or compares a bare `.garbage` needs the value.

Every client, Vapor and Spring Boot used to turn anything they could not decode into `garbage`. That now happens only for [a discriminator no variant declares](/docs/roundtrip-generator/documentation/unknown-values/). A declared variant that does not fit its type is a decoding error in the clients and a `400` from the servers, so peers that send incomplete variants start to fail. String enums of a Vapor server also refuse numbers and other JSON types, which used to be `garbage`.

Vapor's `GeneratedJSONValue` keeps numbers exactly: `number` holds a `Decimal` instead of a `Double`, and the new case `double` holds numbers outside the range of `Decimal`.

### Kotlin names that clashed with generated members

Enum values, dynamic-object variants, events and messages named `companion` or `serializer` are now `Companion_` and `Serializer_` in all Kotlin targets. Most did not compile before, but a `serializer` value of an enum without garbage and a `companion` or `serializer` event of a Kotlin Multiplatform client did, and are renamed. An integer enum value without a name is now `Minus1` instead of `_1` when it is negative. The JSON does not change. See [Kotlin type names](/docs/roundtrip-generator/documentation/type-names/#kotlin).

### Default statuses of typed responses

`.post`, `.postMultipart` and `.delete` no longer accept 204 and 205 by default when the operation has a typed response, because those statuses have no body. The Kotlin and TypeScript generators used to refuse such an operation; the servers and OpenAPI documents no longer declare these statuses for it, and the Swift client reports them as unexpected. If a server does send one, list it in `acceptableStatuses`.

### An `.int` is a `Long` in Kotlin

The Kotlin Multiplatform, Android and Spring Boot targets used to generate `Int` for `.int`, which has 64 bits in every other target: the clients could not send or receive `5000000000`, and Spring Boot answered it with `400`. They now generate `Long`, in models, parameters, arrays, maps, events, messages, and as the `rawValue`, `id` and `fromValue` argument of integer enums. The JSON does not change.

This changes the types in your Kotlin code. After regenerating, write `5L` or `count.toLong()` where the compiler expects a `Long`, and use `toInt()` where your code needs an `Int` and the value fits. To keep `Int`, declare the value as `.int32` in the contract; the servers then refuse larger values. Integer enums always use `Long`.

In Kotlin, defaults now also compile for `.int` values and integer enum values of more than 32 bits, and for the smallest `.int64`. The TypeScript client generator now refuses an integer parameter default that a `number` cannot hold exactly, naming the parameter. It used to round it, and send for example `9223372036854776000`, which no 64-bit parser accepts.

### Kotlin targets accept common and repeated type names

Models can now have names such as `List`, `Unit`, `Request` or `HttpStatus` in the Kotlin Multiplatform, Android and Spring Boot targets, models of different scopes can share a name, and events and messages can be named like the type of their data. A dynamic-object variant can also have the name of its payload type. That used to compile, but every valid value was decoded as `Garbage`, or refused without `supportGarbage`. See [Kotlin type names](/docs/roundtrip-generator/documentation/type-names/#kotlin). Public names do not change. Generated files no longer import the types of a model's properties, and the Android mocks import models instead of writing their full names.

### Every server reads parameters by the same rules

Generated servers used to disagree on spaces and empty items in arrays, repeated parameters, and empty values. They now follow [one set of rules](/docs/roundtrip-generator/documentation/values-on-the-wire/#parameters). After regenerating, check these changes:

- **Clients** send an empty array as an empty value. The Swift, Kotlin and TypeScript clients used to leave an optional one out, so a server with a default used the default instead.
- **Clients** refuse header values that are not printable ASCII.
- **Vapor** servers read query names with brackets, such as `filter[name]`, which were always missing before. They answer `400` to a query value whose percent-encoding is not valid UTF-8, such as `%FF`, and to a repeated number. An empty value of an optional array is now an empty array, no longer `nil` or the default.
- **Spring Boot** controllers take every parameter as a `String` or a `List<String>` and convert it themselves, which only matters if you call controller methods directly. Spring's own forms are answered with `400`: booleans such as `yes`, `on` or `1`, hexadecimal numbers, and numbers with spaces around them. An empty value of an optional unsigned number, enum or date is now missing instead of a `400`.
- **Express** servers treat an empty value of an optional number, boolean, enum or date as missing instead of a `400`, and drop spaces around array items.

### Generated files name their generator

The marker of a generated file now ends with the generator's name, such as `// Generated code. Do not edit. Generator: TypeScriptBackendGenerator.`, so the first regeneration changes one line in every file. A generator refuses to replace or delete the files of another one, for example when the TypeScript client and the Express backend both write to `src/generated`, or two standalone Kotlin projects share a root directory. Such a setup used to lose files without an error. Give each generator its own directory. Files written by an older version do not name their generator, and any generator still replaces them.

Swift client files now have one marker, in their first line, instead of one on some declarations. Files with a dynamic object had none, so generating them again with `.replaceManagedFiles` failed. The generator recognizes those files, so nothing has to be deleted by hand.

### Names that differ only in case are refused

A contract with two types or operations such as `UserId` and `UserID` used to lose a file on macOS, and the Swift client also lost it in `generatedFiles()`. Every generator that writes a file for each now throws an error that names both files, on Linux too. Rename one of them. The TypeScript and OpenAPI generators still accept such names.

The Swift client generator refuses an output directory that is a file, instead of deleting that file. It writes through a symbolic link to a directory, instead of replacing the link, and replaces the contents of the directory rather than the directory itself, so it can write to the current directory.

### Times always have seconds

The Kotlin Multiplatform, Android and Spring Boot targets used to leave out the seconds of a `.time` value on a whole minute: `09:00` instead of `09:00:00`, which generated Swift clients do not read and generated Vapor and Express servers refuse. They now always write `HH:mm:ss`, in parameters, bodies, stream events and channel messages, and still read a time without seconds. In generated models, properties of this type are now declared as `ApiLocalTime`, an alias of `LocalTime` that needs no change in your code.

Generated Vapor servers now answer `400` when a day is not exactly `yyyy-MM-dd` or a time is not exactly `HH:mm:ss`. Before, a body could bring any text to your service, and parameters such as `2024-2-3` or `+1:+2:+3` were accepted.

The OpenAPI document now declares times as `format: time-local`. `format: time` means a time with a time zone, which no generated server accepts. Regenerate clients that you build from the document.

### Swift clients send date parameters

Generated Swift clients did not compile with a `.date` parameter, or with a `.dateTime` parameter in a query, header or cookie, and sent `.dateTime` path parameters without a time zone, which every generated server refuses. Both now work in every location, in UTC, whatever the locale, calendar and time zone of the device. See [Dates and UUIDs on the wire](/docs/roundtrip-generator/documentation/values-on-the-wire/#dates-and-uuids).

### Kotlin targets write nested binary data as base64

The Kotlin Multiplatform, Android and Spring Boot targets used to write binary data as a list of numbers, and to refuse base64, everywhere but in a direct property: inside arrays, maps, `PatchableValue`, dynamic objects, stream events and channel messages. They now use base64 everywhere, like the other targets and the OpenAPI document. If you generate both a Kotlin client and a Spring Boot server from a contract with such data, regenerate and deploy them together; also convert JSON you stored in the old form.

In generated models, binary properties now have the type `Base64ByteArray`, an alias of `ByteArray` that needs no change in your code. Models, events and messages that hold binary data at any depth now compare it by content.

### Swift clients and Vapor servers keep milliseconds and write UUIDs in lower case

Generated Swift clients and Vapor servers used to cut JSON dates to whole seconds and to write UUIDs in upper case. After regenerating, the text on the wire changes: `2026-12-24T10:20:40Z` becomes `2026-12-24T10:20:40.123Z`, and `3F2A9C1E-…` becomes `3f2a9c1e-…`. Check peers that compare these as text or cannot read a fraction, such as a client whose `JSONDecoder` uses `.iso8601` on an older platform. See [Dates and UUIDs on the wire](/docs/roundtrip-generator/documentation/values-on-the-wire/#dates-and-uuids).

### Swift clients read and write `LocalizedData` like every other target

Generated Swift clients now require roundtrip-swift 3.0.0. Its `LocalizedData` is `{"values": {"en": "Hello"}}` in JSON, as in every generated server, every other client and the OpenAPI document. It used to be `{"en": "Hello"}`, so a Swift client could not exchange localized data with a generated server. If your Swift client talks to a server that you wrote for the old format, or stored such JSON, convert it.

### Kotlin targets keep every wire name

The Kotlin Multiplatform, Android and Spring Boot targets used to lose the wire name of a property whose contract gives the same `rawName` and `propertyName`, when Kotlin spells that name differently: `created_at` was sent as `createdAt`, and `created_at` was ignored when received. The wire name is now always kept. If you generate both a Kotlin client and a Spring Boot server from such a contract, regenerate and deploy them together.

### Spring Boot accepts every valid parameter value

Generated Spring Boot controllers now accept the whole range of unsigned integer parameters, alone and in arrays, and answer `400` to negative and too large values. Before, arrays got a `500`, the upper half of the range got a `400`, and `-1` reached the service as the largest value.

The generated application entry point now lets path parameters contain an encoded `/` or `\`. If your application has its own entry point, add the setup in [Slashes in Spring Boot path parameters](/docs/roundtrip-generator/documentation/spring-boot-server/#slashes-in-path-parameters).

### Express servers use `bigint` for integer enums everywhere

In a generated Express server, an integer enum used to be a `number` when it came from a path, query, header or cookie parameter and a `bigint` when it came from a body. It is now a `bigint` in every location. After regenerating, compare enum parameters with `1n` instead of `1`; the compiler reports the places to change. Responses with a status or headers must come from `generatedResponse(...)`; an object literal with `kind: "generated-response"` no longer works.

### Spring Boot controllers read and write JSON bodies themselves

Generated Spring Boot controllers used to leave JSON bodies to Spring's message converters. A malformed date, time, integer enum or binary value got a `500`, and some whole bodies were not the JSON that the contract describes: strings, UUIDs, URLs and binary data, and dates and unsigned integers, also in lists and maps. After regenerating, malformed bodies get a `400` and every body has the JSON of the same type in a model. A client written for the old form, such as one that sends a bare string without quotes, has to send JSON. Controller methods now take and return `ByteArray` for these bodies, which only matters to code that calls a controller or wraps its body, such as a `RequestBodyAdvice`. See [Spring Boot JSON bodies](/docs/roundtrip-generator/documentation/spring-boot-server/#read-and-write-json-bodies).

### Vapor security and services see the same headers and cookies

In a generated Vapor server, `GeneratedSecurityRequest` and the service request used to read repeated headers and cookies in different ways. They now share one `GeneratedRequestHeaders`. Regenerate the server, then check your `GeneratedSecurityMiddleware`:

- `request.headers` is no longer a dictionary. Reading a header by name works as before and now ignores case; code that iterates over the headers has to name the ones it needs.
- Cookie values, in the middleware and in the service, are already percent-decoded. Remove your own decoding.
- `GeneratedSecurityRequest` is created with `init(request:headers:operationID:)`, which matters only to tests that build one.

A request that repeats `Authorization` gets a `400`. See [Vapor security](/docs/roundtrip-generator/documentation/vapor-server/#check-credentials).

### Vapor servers check the media type of JSON bodies

Generated Vapor servers used to decode the body of a JSON operation as whatever the request's `Content-Type` said, including form data. They now answer `415` to anything but `application/json` and `+json` media types. Regenerate the server to get the check. See [Vapor request bodies](/docs/roundtrip-generator/documentation/vapor-server/#read-request-bodies).

### Spring Boot event streams and message channels run on virtual threads

A generated Spring Boot server used to write event streams and message channels on `Dispatchers.IO`, so a few dozen clients that did not read could stall every stream and channel. It now collects each `Flow` on virtual threads, which need JDK 21 or later (generated projects use 25), and starts an event stream's `Flow` only once the response is open. `generated.message-channels.send-timeout` is new. Regenerate the server to get the fix. See [Spring Boot event streams](/docs/roundtrip-generator/documentation/spring-boot-server/#send-an-event-stream) and [Spring Boot message channels](/docs/roundtrip-generator/documentation/spring-boot-server/#serve-a-message-channel).

### Event streams that fail are no longer reported as complete

When a stream of an Express server failed, the Swift client on Apple platforms saw it end without an error. It now gets an error. A timeout inside the `Flow` of a Spring Boot service used to end an event stream normally and to close a message channel with `1001`; it now aborts the stream and closes the channel with `1011`. Regenerate the servers to get both. Failures of Vapor and Spring Boot servers stay invisible to the Swift client on Apple platforms, so see [Streams that are cut off](/docs/roundtrip-generator/documentation/event-streams/#streams-that-are-cut-off) if your contract has event streams.

### Generated servers have their own body limits

Generated Vapor routes used Vapor's `app.routes.defaultMaxBodySize`, 16 KB by default, and Express routes accepted 100 kB. Both now accept 1 MB of JSON and 20 MB of binary data, files and multipart forms, and the generated Spring Boot `main` accepts multipart uploads of 20 MB instead of 1 MB per file. If you raised `defaultMaxBodySize` above that for generated Vapor routes, set `app.generatedBodyLimits` instead. See [Request Body Limits](/docs/roundtrip-generator/documentation/request-body-limits/).

### Files and binary bodies can have any content type

- Generated Spring Boot servers accept a `.file` of any media type, not only `application/octet-stream`, and Express also accepts one without a type. OpenAPI documents now declare `*/*` for files.
- The TypeScript client sends a file with its own type, or `application/octet-stream`. It sends the bytes of a `.binary` body unchanged even when its media type is `application/json`, and gives a multipart part the `contentType` of its `ApiFileContent`.
- Client requests with a wildcard media type, such as `.binary(mimeType: "image/*")`, have a new required `contentType` property. Before, clients sent `image/*` itself, which is no valid content type. Regenerating makes the compiler report the calls to change.

### TypeScript clients accept client-only statuses and send the headers and URLs you give

- The TypeScript client ignored `withClientOnlyAcceptableStatuses`: such a status threw an `ApiError`. It now returns a response, like the other clients, so code that caught that error must check `response.statusCode`. As in the Kotlin generators, a typed response with a client-only status that has no body, such as `204`, is refused.
- A request header now replaces a default one that differs only in case, also in the Kotlin Multiplatform client. Before, servers received both values, such as `default, explicit`, and a default `Content-Type` broke multipart uploads. The native Android client now also keeps the type of a body when there is a default `Content-Type`.
- A query parameter is added to an absolute or runtime URL even when the URL has one with the same name. It used to replace that one, and to encode the whole query again.
- A base URL with a double slash, such as `https://example.com//api`, no longer calls the host `api`.

### TypeScript clients convert every value of a body

A response, event or server message that is a date, a URL or binary data now has the type its declaration says; it used to be the string on the wire. The models inside `LocalizedData`, and those inside a `PagedResults` that you send, now use their mapped property names, such as `zipCode` for `zip_code`. If your code converts these values itself, remove that. Bodies that are single values, or lists or maps of them, and dynamic objects without garbage now compile.

### Generated TypeScript passes strict compiler options

The TypeScript client and Express servers now compile in a project that uses options such as `verbatimModuleSyntax`, `erasableSyntaxOnly` or `exactOptionalPropertyTypes`; see [TypeScript compiler options](/docs/roundtrip-generator/documentation/existing-projects/#typescript-compiler-options). Generated files import only what they use. Optional properties are declared as `name?: string | undefined`, which is the same type as before unless your project uses `exactOptionalPropertyTypes`: a value you read from one can then be `undefined`.

### TypeScript type mappings replace the model

A type with a TypeScript mapping no longer gets a generated model, decoder or encoder, even when the contract declares it, and the client no longer converts its values. If you import that model from the client, import your own type instead. The `imports` of a mapping are now also written to `operations.ts`, and only to the files that use the type. A model named `DateInterval`, `LocalizedData`, `PagedResults` or `PatchableValue`, which did not compile, is now generated.

### TypeScript targets keep the names of the contract

Models named like a built-in, Express or generated type, such as `Date`, `Record`, `Request` or `Promise`, now compile in the TypeScript client and in Express servers. Three generated names change:

- A property or parameter named like a Swift keyword keeps its name: `class`, `default` or `in` instead of `Class`, `Default` or `In`. Names on the wire do not change.
- An extra property of a dynamic object named `payload` or `objectType`, which did not compile, is `payload_` or `objectType_`.
- `routes.ts` of an Express server imports the models as a namespace, and the codecs that only generated files call have an underscore, such as `decodeValidated_User` for `decodeValidatedUser`.

The Express generator now refuses two operations with the same handler name, and names both. An enum parameter with an external type needs an `input` schema binding, like every other external type.

### Clients call only the endpoint an operation declares

Every generated client now refuses a path parameter that is empty, `.` or `..`, and the Swift and Kotlin clients no longer send headers with a next-page call to another origin. Swift next-page calls accept a relative `next`, like the Kotlin ones. If your API pages through another host that needs credentials, call it through an operation with a `.runtime` path. `ApiRequestPath` has a new case, `NextPage`, which a `RestClient` of your own must handle.

### TanStack Query keys start with the API major

The keys of the generated TanStack Query helpers for versioned operations now start with the API major: `["CatalogProductsApi", "get_", request]` becomes `["v2", "CatalogProductsApi", "get_", request]`. Code that writes such keys by hand, for example to invalidate queries, must be updated; use the generated `…Key` functions instead. A persisted cache is not read any more for these queries. Every helper takes an optional key prefix as its last argument. The TypeScript client generator now refuses services and operations that generate the same names, which used to give code that did not compile. See [TypeScript Client Integration](/docs/roundtrip-generator/documentation/typescript-client/).

### Kotlin Multiplatform encodes JSON request bodies itself

The Kotlin Multiplatform client used to leave JSON request bodies to the `ContentNegotiation` plugin of the app's `HttpClient`. Without it, as in a client created from Swift, every operation with a JSON object body failed. With it, a body that is a bare string, UUID or URL was sent without quotes, and unset `.omittable` properties were sent as `null`. The generated runtime now encodes the body. You can remove the plugin if only the generated client uses it; a `Json` you configured on it no longer changes request bodies. `ApiRequest.bodyType` is now a `KSerializer` instead of Ktor's `TypeInfo`: in a request you wrote yourself, replace `typeInfo<T>()` with `apiBodySerializer<T>()`.

### Kotlin uploads are complete and well-formed

The Kotlin Multiplatform client now writes one `Content-Disposition` with one name per part, so servers receive its uploads. Both Kotlin clients check required parts on every multipart operation, also when none is optional, and throw `ApiError.MissingRequiredPart` for a missing one: declare a part you leave out with `withOptionalMultipartParts`. The Android client no longer labels a part without a content type as `application/octet-stream`; pass `contentType` if your server needs it.

### Kotlin clients publish every `ApiError` without blocking calls

A collector of a Kotlin client's `errors` flow that is slow or stuck no longer stops API calls: the flow keeps the latest 64 errors and drops older ones. Both clients now also publish an invalid path value and a missing next page. In the Android client, an exception from your `ApiKeyProvider` becomes an `ApiError` (`Transport` for an `IOException`, `InvalidRequest` otherwise), so catch that instead of the exception itself. `ApiError` gains `MissingRequiredPart`; a `when` over every `ApiError` must handle it.

## 0.7.0

### Vapor and Spring Boot servers require a security middleware

Generated Vapor servers used to accept every request to `.secured` and `.optional` operations until a `GeneratedSecurityMiddleware` was supplied, and Spring Boot servers declared an accept-all fallback bean. A package with such operations now refuses to start without a middleware, like Express: the Vapor `routes` functions have no default for `security`, `configure` throws `MissingSecurityMiddlewareError`, and Spring Boot has no fallback bean. Pass or declare your middleware, or `AllowAllGeneratedSecurityMiddleware` to accept every request. Spring Boot controllers whose operations are all unsecured no longer take a `security` constructor argument. See [Vapor security](/docs/roundtrip-generator/documentation/vapor-server/#check-credentials) and [Spring Boot security](/docs/roundtrip-generator/documentation/spring-boot-server/#check-credentials).

The Spring Boot middleware now runs before Spring binds the request, so an unauthenticated request with a missing parameter or a malformed body gets the middleware's response instead of `400`.

### Spring Boot starts without every service

The generated `NotImplemented…` services were meant to answer `501` until you implement them, but removed themselves in applications that use component scanning, which then failed to start. They now work, so a service you forget to implement no longer stops the application from starting.

### Servers read repeated multipart parts

Parts declared with `withRepeatedMultipartParts` were only documented as arrays: Vapor and Spring Boot kept one of them. The Vapor property of such a part is now `[GeneratedMultipartPart]`, and the Spring Boot request body of an operation with repeated parts is a `Map<String, List<GeneratedMultipartPart>>`. Operations without repeated parts keep their types. Vapor now also reads parts without a filename, which used to be missing, and reports the content type each part declares.

### Every generator validates the contract the same way

Each generator used to check a contract with its own rules, and the TypeScript and OpenAPI generators missed some of them, such as a model that declares a property twice. All of them now call `ApiPackage.validateContract()`, which you can also call yourself, and throw `ApiValidationError` for a contract that is wrong whatever the target: duplicate properties, enum values, parameters, operations or routes, paths that not every target can send or match, path placeholders without a parameter, header names that HTTP does not allow, statuses that are invalid or contradict each other, multipart options for a part that does not exist, a maximum number of parts below 1, or a fixed boolean value on a property that is not a boolean. A generator's own error type is left for the names it generates and for its options, so `emptyAcceptableStatuses` and `invalidAcceptableStatus` are gone from the Kotlin and TypeScript client error types. The rules cover every operation of the package's own modules, including the ones a server generator skips because their URL is absolute.

### TypeScript clients keep the base URL's path

The TypeScript client used to drop the path of `baseUrl`, unlike the other clients. It now appends operation paths to it. If your `baseUrl` has a path that the client was ignoring, remove it.

### Kotlin Multiplatform status errors carry the response

`ApiError.UnexpectedStatusCode` gains a `response: ApiResponse?`, as on Android, so an app can read an error body. Swift code that constructs this error must pass it.

### Server generators keep other generated code

Server generators follow the same rule. Spring Boot removes stale files only inside its base package, Express only directly in its source directory, and Vapor only in its own module, so other generated code can live next to them. After changing the base package, the source directory or the Vapor module name, delete the previous output by hand.

## 0.5.1

### Internal operations

Operations and modules are public unless marked with `.internal()`, so existing contracts produce the same OpenAPI document. Built-in operation-copy helpers, REST resource sub-operations and API major resolution preserve the mark. Code that constructs a replacement `ApiOperation` must pass `isInternal: operation.isInternal` explicitly. See [Internal operations and modules](/docs/roundtrip-generator/documentation/internal-operations/#keep-an-operation-out-of-the-document).

## 0.4.0

### API majors

Operations are unversioned unless marked with `versioned(_:)`, so existing contracts generate the same code. Code that constructs a replacement `ApiOperation` must pass `majors: operation.majors` explicitly; built-in operation-copy helpers preserve it. Generate clients and OpenAPI from `package.major(_:)` once any operation is versioned. See [API Majors](/docs/roundtrip-generator/documentation/api-majors/).

Kotlin Multiplatform and Android client generators now remove stale generated files only inside their base package, so clients of several majors can share a source root. Generated files left in another package after changing `basePackage` must be deleted by hand.

The TypeScript client generator now removes stale generated files only directly in its source directory, not in its subdirectories, so another client can be generated inside it. Generated files left in a subdirectory by an older layout must be deleted by hand.

### Kotlin Multiplatform response serializers

The Kotlin Multiplatform runtime's `ApiResponseType` gains a `serializer: KSerializer<T>` parameter, which generated services pass, and `KtorRestClient` and `apiKoinModule` default `bodyCodec` to the generated `JsonBodyCodec`. A `BodyCodec` that maps `typeName` to a serializer keeps working but can use `responseType.serializer` instead. Code that constructs an `ApiResponseType` itself, such as a test double, must pass the serializer.

### Kotlin Multiplatform Swift names

Generated Kotlin Multiplatform operations and models now set their Swift name with `@ObjCName`, prefixed by their module and service, so an iOS app sees `CatalogProductsGetOperation` and `CatalogProductsProduct` instead of `GetOperation_____` and `Product`. Rename these types in Swift code. API, service and module types keep their names. See [Swift names](/docs/roundtrip-generator/documentation/kotlin-multiplatform-client/#names-that-swift-sees).

### Spring Boot projects import the BOM with Gradle platforms

Generated Spring Boot projects target Spring Boot 4.2, Kotlin 2.4 and a JDK 25 toolchain, and import the Spring Boot BOM with `implementation(platform(SpringBootPlugin.BOM_COORDINATES))` instead of the `io.spring.dependency-management` plugin. `KotlinSpringBootGradleOptions` no longer takes `dependencyManagementVersion`; remove that argument. Regenerate standalone projects to pick up the new `build.gradle.kts` and version catalog, and build with JDK 25.

### String enums tolerate unknown values by default

`supportGarbage` now defaults to `true` for every string enum. Regenerated enums gain a `garbage` case, and decoding an undeclared value no longer fails in the Swift, Kotlin Multiplatform, Android and TypeScript clients or the Vapor and Spring Boot servers. Exhaustive `switch`/`when` statements over these enums must handle the new case. An enum that already declares a case named `garbage` or a raw value `__garbage__` now fails validation; pass `supportGarbage: false` to keep the previous strict behavior. See [Unknown enum values and fields](/docs/roundtrip-generator/documentation/unknown-values/).

`ApiTypeSchema.dynamicObject(...)` now defaults `supportGarbage` to `true` as well. Regenerated dynamic objects gain a `garbage` variant, so exhaustive `switch`/`when` statements over them must handle it, and a dynamic object that declares a `garbage` variant or a `__garbage__` raw value now fails validation. Pass `supportGarbage: false` to keep the previous strict behavior.

## 0.2.0

### Backend-only operations

Operations target all generators by default. Append `.backendOnly()` to an operation to keep its server route and OpenAPI definition while excluding its Swift, Kotlin, Android, and TypeScript client APIs. Built-in operation-copy helpers and REST resource sub-operations preserve this audience. Code that constructs a replacement `ApiOperation` must pass `audience: operation.audience` explicitly.

[Hide operations from clients or documentation](/docs/roundtrip-generator/documentation/internal-operations/) says which models the clients leave out.

### Middleware and mapped errors in Express servers

`GeneratedRouteOptions` has two new options. `operationMiddleware` adds middleware to single operations, and `mapError` turns the errors of your application into the public errors of the contract. Routes without `mapError` pass errors to Express as before. See [Turn errors into responses](/docs/roundtrip-generator/documentation/express-server/#turn-errors-into-responses).

## 0.1.0

### URL properties are required by default

URL properties now follow the same requiredness rules as other property helpers. `ApiModelProperty.url("website")` is required; use `.optional` or `required: false` to retain the earlier optional behavior. `.mandatory` always makes the property required, including URLs. This can change generated model initializers and decoding behavior, so declare nullable fields explicitly.

### Field selection is gone

Field-selection support has been removed: `fieldsQueryParam`, `fieldsQueryParamValues`, and the dynamic-object `published` and `publishDataPropertyNameFirst` parameters are no longer available. Remove those arguments and helper calls from schema declarations. The generator no longer supplies or rewrites `fields`/`optional_fields` queries. Dynamic Kotlin constructors use the former default order: extra properties before the payload. Independent `.unpublished` model-property visibility remains available.

### Array initializers still work

Existing array initializers, resource identifier arguments, REST default security and pagination, and Swift whole-directory writes remain available. Adopt builders and named configuration incrementally.
