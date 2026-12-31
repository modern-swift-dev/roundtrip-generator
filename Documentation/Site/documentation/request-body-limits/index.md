---
title: "Limit the size of request bodies"
description: "Change how large a JSON body or an upload can be in each generated server."
group: Guides
order: 23
---

# Limit the size of request bodies

Every generated server reads a request body into memory. Most bodies have a limit, and a larger one gets a `413`:

| Server | JSON | Binary and file | Multipart |
| --- | --- | --- | --- |
| Vapor | 1 MB | 20 MB | 20 MB |
| Express | 1 MB | 20 MB | 20 MB |
| Spring Boot | none | none | 20 MB for a file and for the whole request |

Set the limits in your own code or configuration, not in generated files.

## Vapor

Set `generatedBodyLimits` in `configure`. It applies to the generated routes only. They ignore Vapor's `app.routes.defaultMaxBodySize`, which still limits the routes that you write yourself:

```swift
import App
import Vapor

func setBodyLimits(_ app: Application) {
    app.generatedBodyLimits = GeneratedBodyLimits(json: "2mb", upload: "50mb")
}
```

## Express

Pass `bodyLimits`, in bytes, to `registerGeneratedRoutes`:

```ts
registerGeneratedRoutes(app, handlers, undefined, { bodyLimits: { json: 2 * 1024 * 1024, upload: 50 * 1024 * 1024 } });
```

They apply to the default parsers. A `jsonBodyParser` or `rawBodyParser` of your own has its own limit.

A multipart route refuses a request whose `Content-Length` is over the limit. It gives the limit to your adapter as `maxBodySize`, for requests without a `Content-Length`. The refusal reaches your error middleware as an error with `status: 413`, also when your `mapError` returns `undefined` for it.

## Spring Boot

**Spring Boot.** The generated `main` raises Spring's multipart limits, which are 1 MB for a file and 10 MB for a request. An application with a `main` of its own keeps Spring's. Configure either with Spring's own properties:

```properties
spring.servlet.multipart.max-file-size=50MB
spring.servlet.multipart.max-request-size=50MB
```

Neither Spring nor Tomcat limits other bodies. Limit those in the proxy in front of the server.
