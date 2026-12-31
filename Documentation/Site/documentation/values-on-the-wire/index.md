---
title: "Values on the wire"
description: "How numbers, dates, UUIDs, and parameters are written, so that every client and server reads them the same way."
group: Learn
order: 4
---

# Values on the wire

Every generated client and server writes and reads the same text. You need these rules when you call a generated server from another client, or a generated client calls a server that you wrote.

## Integers

An `.int` has 64 bits in every target: `Int` in Swift, `Long` in Kotlin, and `format: int64` in the OpenAPI document. So do the values of integer enums. A `.uint` also has 64 bits: `UInt` in Swift, `ULong` in Kotlin, and `format: uint64`. Use `.int32` or `.uint32` for an integer that must fit in 32 bits.

The TypeScript client holds every integer as a `number`, which is exact between -9007199254740991 and 9007199254740991. It refuses a parameter default outside that range, because it would send another value.

## Dates and UUIDs

Every target writes and reads the same forms in JSON, whether in bodies, stream events or channel messages:

- An instant (`.date` in `ApiTypeSchema`) is written in ISO 8601 in UTC and keeps at least its milliseconds, such as `2026-12-24T10:20:40.123Z`. Every target reads instants with and without a fraction. A target may leave out a fraction that is zero, so compare instants, not their text.
- A UUID is written in lower case, such as `3f2a9c1e-5b7d-4e8f-a6c0-9d1b2e3f4a5b`, as RFC 9562 asks, and read in any case. The Swift client and Vapor models hold a `UUID`; every other target holds the string it received and passes it on unchanged.

Parameters use the same forms. A `.dateTime` parameter is an instant, and a `.date` parameter is a day such as `2026-12-24`, in paths, queries, headers and cookies. The Swift client and Vapor hold a day as a `Date`, midnight in UTC: a `Date` made for midnight in another time zone may name the day before, so build it from a calendar set to `.gmt`.

UUIDs have no parameter type: they travel as strings in paths, queries, headers and cookies, exactly as your code passes them. In Swift, pass `id.uuidString.lowercased()`, because `uuidString` is in upper case.

The Swift client and Vapor write milliseconds in place of the `.iso8601` date strategy of `JSONEncoder`, which drops them. `.iso8601` is the default of both `RestClient` and Vapor. A client or server whose encoder has any other date strategy keeps it, so set one, such as `.formatted` or `.custom`, if a peer cannot read fractions.

## Parameters

Every generated server reads the text of a path, query, header or cookie parameter by the same rules, and every generated client writes text that follows them:

- **Arrays** are one value with a comma between the items: `?ids=1,2,3`. Spaces and tabs around an item are removed and empty items are ignored, so `X-Ids: 1, 2,,3` is `[1, 2, 3]`. A repeated query parameter or header is one array: `?ids=1&ids=2,3` is also `[1, 2, 3]`.
- **An empty array** is an empty value, `?ids=`. It is not a missing parameter: the service receives an empty array even if the parameter has a default. Clients send an empty array when you pass one, and leave the parameter out when you pass `nil`, `null` or `undefined`. In a path, clients refuse an empty array, because it would call another endpoint.
- **An empty string** stays an empty string. An empty value of any other type, such as `?limit=`, counts as missing: an optional parameter is absent or gets its default, and a required one is answered with `400`.
- **Numbers** are decimal digits with an optional sign, **booleans** are `true` or `false`. Anything else is answered with `400`, and so is a number or boolean that is repeated.
- **Names** are matched exactly, also when they contain brackets: `filter[name]` is an ordinary name.

A string item of an array cannot contain a comma, be empty, or start or end with a space, because servers could not tell it from two items, none, or a shorter one. Send such strings in a request body.

### Special characters in a URL

Generated clients percent-encode every character that a URL reserves. Other clients should too, because servers disagree on the characters `"<>[\]^{|}`, the backquote, non-ASCII characters and a `%` without two hexadecimal digits behind it. JavaScript's `URL`, for example, leaves the brackets of `?filter[name]=a b` as they are.

- **Spring Boot** on Tomcat answers `400` to all of them, except brackets in a query, which the generated application [allows](/docs/roundtrip-generator/documentation/spring-boot-server/#brackets-in-queries).
- **Express** takes them as text: `?text=100%` is `100%`.
- **Vapor** does the same, with one exception. When the server runs on macOS, Foundation loses the difference between `%20` and `%2520` in a query or path that contains one of them, so a request that may have either gets a `400`. On Linux, both are read correctly.

## Headers

**Header values must be printable ASCII.** Browsers, HTTP libraries and servers disagree on the encoding of other characters, so generated clients refuse them before sending anything: `InvalidHeaderValueError` in Swift, `ApiError.InvalidHeaderValue` in Kotlin, and an `ApiError` in TypeScript, each naming the header. This includes the event ID a client resumes a stream from, which travels in `Last-Event-ID`: servers must use ASCII event IDs. The Swift client does not check the default headers of its `DefaultHttpHeaderProvider`. Encode other text, for example with percent-encoding or Base64, or send it in the query or the body.

**A header of a request replaces a default header of the same name**, whatever the case of either, in the TypeScript and Kotlin clients. This applies to operations, event streams and message channels. A default `Content-Type` never replaces the one of a body.
