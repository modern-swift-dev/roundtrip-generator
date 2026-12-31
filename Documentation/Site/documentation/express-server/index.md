---
title: "Generate an Express server"
description: "Write validated Express routes, and add your handlers, credentials checks, and error responses."
group: Guides
order: 9
---

# Generate an Express server

The generator writes routes that read and check the input, call your handler with typed values, and check and write the result. Fields that the contract does not declare are removed in both directions.

```swift
import Foundation
import GeneratorModels
import TypeScriptBackendGenerator

let status = ApiService(name: "Status", operations: [
    .get(name: "get", path: .relative("/status"))
])
let package = ApiPackage(
    name: "Example",
    targetDirUrl: URL(fileURLWithPath: "../express-server"),
    modules: [ApiModule(name: "Meta", definitions: [status])]
)

try TypeScriptBackendApiPackageGenerator(
    package: package,
    options: .standaloneProject(packageName: "example-backend")
).write()
```

## Runtime dependencies

The standalone package declares these packages. In a project of your own, add them yourself:

| Package | When |
| --- | --- |
| `express` 5 | Always |
| `zod` 4 | Always |
| `lossless-json` | Always. It keeps large integers exact. |
| `ws` | Only with [message channels](/docs/roundtrip-generator/documentation/express-streaming/#serve-a-message-channel) |

The code is for Node.js 26 and compiles with TypeScript 7. The types of `express`, `node`, and `ws` are development dependencies.

## Register the routes

The package has a function `registerGeneratedRoutes` in `src/generated/routes.ts`. Give it your Express application and a handler for each operation:

```ts
import express from "express";
import { registerGeneratedRoutes } from "./generated/routes.js";

const app = express();
registerGeneratedRoutes(app, {
    adminUsersCreate: async (input) => input
});
```

An operation without a handler has no route. Install your error middleware after the generated routes.

Routes are registered with the most specific path first, whatever their order in the contract. Express serves a request with the first route that matches, and this way `/users/me` always reaches `GET /users/me`, not `GET /users/{id}`. Paths are compared segment by segment from the left: text comes before a parameter, and `{id}.json` comes before `{id}`. If an operation has no handler, a less specific route that matches its path serves the request.

Another spelling of a path, such as `/users/%6De`, reaches the same route. While the generated routes run, `request.url` has the path and query in the one encoding of [relative paths](/docs/roundtrip-generator/documentation/paths/#text-in-a-path). `request.originalUrl` keeps the target as it was sent, and so does `request.url` for what follows in the app.

## Check credentials and add context

Your application owns authentication and the context of a request. Pass a policy for `secured` and `optional` operations. Registration fails if the contract uses one of them and its policy is missing. The policy for `unsecured` operations is not required. Without it, their handlers receive `undefined` as the context.

All checks of the registration, also those of [schemas](/docs/roundtrip-generator/documentation/express-data/#add-your-own-checks-and-types) and multipart adapters, run before the first route is added. A registration that fails does not change your application.

```ts
const integration = {
    secured: {
        middleware: [requireSession],
        context: (_request, response) => ({
            user: response.locals.user,
            requestId: response.locals.requestId
        })
    },
    optional: {
        middleware: [loadOptionalSession],
        context: (_request, response) => ({
            user: response.locals.user ?? null,
            requestId: response.locals.requestId
        })
    },
    unsecured: {
        context: (_request, response) => ({ requestId: response.locals.requestId })
    }
};

const handlers: GeneratedHandlers<{}, typeof integration> = {
    adminUsersCreate: async (input, context) => saveUser(context.user, input)
};

registerGeneratedRoutes(app, handlers, undefined, { integration });
```

For each operation, these run in order:

1. the middleware of the security policy
2. the middleware of the operation
3. the `context` function
4. the body parser of the route
5. the checks of the input
6. your handler
7. the checks of the output, and the response

Middleware can finish the response without calling `next`. The context and the handler then do not run. The type of the context is inferred for each of the three policies.

`GeneratedRouteOptions.operationMiddleware` has the middleware of single operations, with the names of the handlers as keys. An operation without a handler installs none.

## Read parameters

An operation with parameters gets one input object, with a property for each parameter and `body` for the body. The values follow [the rules of every generated server](/docs/roundtrip-generator/documentation/values-on-the-wire/#parameters), and are checked before the handler runs.

- Names are the ones that are sent. Header names ignore case.
- Cookies are matched by name first. Only the matching value is read, without surrounding quotes, and percent-decoded once.
- An optional value that is not sent is `undefined`. The default of a parameter only applies in the clients, so whether a missing value is refused depends only on whether it is required.

[Validate and convert data in Express](/docs/roundtrip-generator/documentation/express-data/) lists the TypeScript type of each value.

## Return a status or headers

Return the value to answer with the default status. To choose another accepted status or add headers, return `generatedResponse(value, { status, headers })` from `src/generated/runtime.ts`. Only an object that `generatedResponse` made is a response. Any other object is the value. A status that the operation does not accept reaches your error middleware.

An operation without a response, and the statuses `1xx`, `204`, `205`, and `304`, end without a body and keep their headers. The output is checked and written completely before any header is set, so an error response has none of them.

## Turn errors into responses

What your middleware, context functions, and handlers throw reaches your error middleware unchanged. Express would ignore an empty value, such as `undefined`, and skip the route for `"route"` or `"router"`. These values arrive as an `Error` with the thrown value as its `cause`.

Input or output that fails a check arrives as a `GeneratedValidationError`, with an `operationId`, a `phase` (`"input"` or `"output"`), and a `cause`. Your middleware chooses the status and the body.

To answer with the [public errors](/docs/roundtrip-generator/documentation/statuses-and-errors/) of the contract, pass a `mapError(error)` function. It returns a `GeneratedMappedError`: a `status`, and an optional `value` and `headers`. `GeneratedPublicErrorBody` is the type of every public error in the contract. One function serves the whole API, and does not need to know which statuses an operation declares.

- The function also receives failures of middleware, context functions, parsers, and input checks.
- The route checks the status and the value against the public errors of the operation, and removes fields that are not declared. The headers are set only after that. An error without a body, such as `408`, drops the value.
- An error that is not mapped, a status that is not declared, a mapper that throws, and a value that is not valid become a `GeneratedValidationError` with the phase `output`. It goes to your error middleware. Never send its details or its causes to a client.
- Output that fails a check does not go through the function.
- Without `mapError`, errors go to Express as before. If a middleware answers by itself, that response is yours. Call `next(error)` to use the public errors instead.

## Choose the body parsers

Register the generated routes before `app.use(express.json())`. A JSON parser that runs earlier has already rounded large integers, or consumed a raw body. This can't be undone.

The routes read JSON with `express.raw({ type: "application/json" })` and `lossless-json`. A body that is not valid UTF-8 is refused. To use other parsers, pass `jsonBodyParser` or `rawBodyParser` in `GeneratedRouteOptions`. [Limit the size of request bodies](/docs/roundtrip-generator/documentation/request-body-limits/) sets their limits.

## Use an existing project

A standalone package has its own manifest, TypeScript configuration, entry point, and a small Express application in `src/app.ts`. If you already have those, use `.existingProject(sourceDirectory: "src/generated")`. It writes only the runtime, models, routes, and index. See [Add generated code to an existing project](/docs/roundtrip-generator/documentation/existing-projects/).

The [sample](/docs/roundtrip-generator/documentation/repository-samples/) has a handwritten `src/server.ts` next to the generated code, and regenerating does not replace it.
