---
title: "Validate and convert data in Express"
description: "The types that a handler receives, and how to add checks, your own types, uploads, and files."
group: Guides
order: 11
---

# Validate and convert data in Express

A handler of a [generated Express server](/docs/roundtrip-generator/documentation/express-server/) works with typed objects, whose properties have the names of generated code. The routes convert them to and from the JSON on the wire. This guide says what the types are, and how to put your own in their place.

## Types of the values

| In the contract | In a handler | On the wire |
| --- | --- | --- |
| An instant | `Date` | `2026-09-21T12:34:56.123Z` |
| A day or a time | `string` | `2026-09-21`, `12:34:56` |
| A UUID | `string` | A string |
| A URL | `URL` | A valid URL |
| Binary data in JSON | `Uint8Array` | Padded base64, such as `AQID` |
| Large integers and integer enums | `bigint` | An exact JSON number |
| Small integers | `number` | A JSON number in the range of the type |

- An integer can have a fraction of zero, such as `1.0`.
- An integer enum is a `bigint` everywhere, also in parameters. Compare it with `1n`.
- An enum refuses a value that it does not declare, also when it tolerates [unknown values](/docs/roundtrip-generator/documentation/unknown-values/) in the clients. A property with an enum default is still required, unless the property is optional.
- An optional property tells a missing value from `null`. Nullable entries of a dictionary keep their keys.
- A dictionary accepts only a JSON object, and keeps all its entries.
- Nested objects, arrays, and dictionaries are converted at every depth. A model that several places use is generated once.

[Values on the wire](/docs/roundtrip-generator/documentation/values-on-the-wire/) has the formats of all targets.

### Dynamic objects

The discriminator selects the type of the payload. A request can have the payload under its primary key or its alternate key. A response always uses the primary key. A payload that is part of the object itself (`__self__`) is read from the object, and written next to the discriminator. Unknown variants and payloads that do not fit are refused, also when the contract tolerates them. Declared extra properties stay.

### Patches

In a patch, a property that is left out does not change, a value replaces it, and `null` deletes it. A handler receives `undefined`, or `{ state: "modified", value: ... | null }`. It can return `{ state: "unmodified" }` to leave a property out of the response.

## Add your own checks and types

Pass Zod schemas as the third argument of `registerGeneratedRoutes`. Its type is `GeneratedSchemaBindings`, with an entry for each operation. The `input` schema receives the generated object after the first checks, and can turn it into your own type. The `output` schema turns the result of the handler into the generated object:

```ts
const bindings = {
    adminUsersCreate: {
        input: userDtoSchema.refine((value) => value.displayName.length > 0).transform(toDomainUser),
        output: domainUserSchema.transform(toUserDto)
    }
};

const handlers: GeneratedHandlers<typeof bindings> = {
    adminUsersCreate: async (user) => saveUser(user)
};

registerGeneratedRoutes(app, handlers, bindings);
```

`GeneratedHandlers<typeof bindings>` infers the types of the handlers from the schemas. The result is still checked against the contract at the end. This keeps your schemas outside the generated files. You can also use generated factories in them, such as `pagedResultsSchema(itemSchema)`.

### Types that the contract does not declare

An external type or a generic one is `unknown` in the generated code, also as the type of an enum parameter. The operation then needs an `input` or `output` schema, and registration fails without it. `PagedResults` of a declared model needs none. A public error can't have such a schema, so the generator refuses a public error with an external type.

If you know the shape, use the type parameters of `GeneratedOperationBinding<HandlerInput, HandlerOutput, WireOutput>`. The compiler then checks that the result of the input schema is `HandlerInput`, and that the output schema turns `HandlerOutput` into `WireOutput`. Types inside a generic, such as `PagedResults<string>`, are kept. Leave the type parameters out for an operation whose shape is open on purpose.

## Send and receive files and bytes

A handler of a binary or file operation gets and returns a `Uint8Array`. A binary request must have the media type that the contract declares, and a file request accepts any type or none. A binary operation with the type `application/json` stays raw. Responses keep their exact bytes and the declared type.

## Read a multipart form

Express has no parser for forms, so you supply an adapter for each multipart operation. A factory gets the `id` of the operation, its `requiredParts`, `maxParts` for repeated parts with a maximum, and `maxBodySize`, the [size limit](/docs/roundtrip-generator/documentation/request-body-limits/). Its middleware parses or stores the upload. Its `read` function returns a map from the name of a part to an array of values, so that repeated parts and parts with other names are kept:

```ts
import type {
    GeneratedHandlers,
    GeneratedMultipartAdapterFactory
} from "./generated/routes.js";

type UploadedPart = {
    filename?: string;
    contentType?: string;
    bytes: Uint8Array;
};

type Multipart = {
    adminUploadsUploadMultipart: GeneratedMultipartAdapterFactory<UploadedPart>;
};

const multipart: Multipart = {
    adminUploadsUploadMultipart: ({ id, requiredParts }) => ({
        middleware: [existingUploadMiddleware],
        read: (request) => request.uploadedParts
    })
};

const handlers: GeneratedHandlers<{}, {}, Multipart> = {
    adminUploadsUploadMultipart: async (input) => {
        const file = input.body.required.file[0];
        const metadata = input.body.required.metadata[0];
        const repeatedCaptions = input.body.parts.get("caption") ?? [];
        return saveUpload(file, metadata, repeatedCaptions);
    }
};

registerGeneratedRoutes(app, handlers, undefined, { multipart });
```

Registration fails when a multipart operation has no adapter. On each request, the security policy and the context run first, then your middleware, then `read`, and then the checks of parameters and parts. A missing required part, or more parts than the maximum, is a `GeneratedValidationError`. What your middleware or `read` throws stays an error of the application.

Rules for media types, single files, storage, and the content of parts belong in the adapter, not in the contract.

To get the original bytes of a form, declare a binary operation with the media type `multipart/form-data`. Its handler gets a `Uint8Array` with the exact boundary, content, and repeated parts. Use this to forward or verify a form, or for an old protocol.

## Names

A model can have the name of something in `routes.ts` or `runtime.ts`, such as `StreamMessage`. [Names in generated code](/docs/roundtrip-generator/documentation/type-names/#typescript-and-express) says what `index.ts` exports then, and which names are refused.
