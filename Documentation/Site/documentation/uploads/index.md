---
title: "Send files, forms, and binary data"
description: "Declare multipart forms, file uploads, and binary bodies, and know what each target does with them."
group: Guides
order: 15
---

# Send files, forms, and binary data

An operation can send a form with several parts, one file, or bytes of a media type that you choose.

## Send a form

```swift
import GeneratorModels

let receipt = ApiTypeSchema.object(
    typeName: "UploadReceipt",
    properties: [
        .string("id"),
        .string("state")
    ]
)

let upload = ApiOperation.postMultipart(
    name: "uploadMultipart",
    path: .relative("/uploads/multipart"),
    security: .secured,
    parameters: [
        .query("compress", .bool(false)).optional,
        .header("X-Trace-Id", .string(), propertyName: "traceId").optional
    ],
    multiParts: [
        "file",
        "metadata"
    ],
    response: receipt.asRef,
    acceptableStatuses: [200, 201]
)
```

Parts are required, single, and binary, unless you say otherwise:

```swift
let configuredUpload = upload
    .withOptionalMultipartParts(["metadata"])
    .withTextMultipartParts(["metadata"])
    .withRepeatedMultipartParts(["file"])
    .withMaxMultipartParts(["file": 5])
```

Every generator refuses options for a part that the operation does not declare, and a maximum below 1. `withTextMultipartParts` only changes the OpenAPI document. Every server reads a part with or without a filename.

### In the clients

A client refuses to send a form without its required parts. Only the TypeScript client does not check this. A repeated part is added once for each value:

| Client | Repeated parts |
| --- | --- |
| Swift | `appendBodyPart…` |
| Kotlin Multiplatform, Android | `additionalParts` |
| TypeScript | An array |

The Kotlin clients throw `ApiError.MissingRequiredPart`, which names the part. They send the content type of a part only when you give one.

### In the servers

- **Vapor and Spring Boot** read a repeated part as a list, in the order in which it was sent. They answer `400` to more parts than the maximum. An absent part is `nil` or empty, and your service decides what that means.
- **Express** always gives lists. It refuses missing required parts and more parts than the maximum. [You supply the parser](/docs/roundtrip-generator/documentation/express-data/#read-a-multipart-form).

## Send a file

```swift
let attach = ApiOperation.post(
    name: "attach",
    path: .relative("/uploads/attachment"),
    requestType: .file
)
```

A `.file` request can have any media type. Clients send the type of the file, or `application/octet-stream` when they do not know it: a `Blob` or `File` has a type, `ApiFileContent` in Kotlin Multiplatform has a `contentType`, and the Swift and Android clients do not look for one. Every server accepts any type, and a request without one, except that Spring Boot answers `415` to files of type `application/x-www-form-urlencoded` or `multipart/*`, because Spring parses forms before a controller can read their bytes. The OpenAPI document declares `*/*`.

The Android client [streams files](/docs/roundtrip-generator/documentation/android-client/#upload-a-file) from disk or a content provider.

## Send bytes of one media type

```swift
let setPhoto = ApiOperation.post(
    name: "setPhoto",
    path: .relative("/photo"),
    requestType: .binary(mimeType: "image/*"),
    responseType: .binary(mimeType: "image/*"),
    acceptableStatuses: [200]
)
```

The media type can be exact, such as `image/png`, or have a wildcard:

- **Request.** Clients get a required `contentType` property for the concrete type of each request, such as `image/png`. Vapor, Spring Boot and the TypeScript backend accept every type the wildcard covers, and answer an error to any other.
- **Response.** The service chooses the type: it sets a concrete `Content-Type`, such as `image/png`, in the headers of the response it returns. Vapor and Spring Boot answer `500` when it is missing or not covered by the wildcard.

Vapor and Spring Boot pass an empty binary or file body to the service as empty data.

Each server has a [size limit](/docs/roundtrip-generator/documentation/request-body-limits/) for these bodies.
