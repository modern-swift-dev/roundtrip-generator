---
title: "Redirects to another origin"
description: "Which headers a generated client keeps when a server redirects it."
group: Reference
order: 5
---

# Redirects to another origin

Generated clients follow redirects by the rules of their HTTP library, but drop your app's headers when a redirect leads to another origin. The origin is the scheme, host and port of a URL, so another port is another origin.

- A redirect on the same origin sends the request again with all its headers.
- A redirect to another origin drops the headers of the operation, the default headers, `Authorization` and `Cookie`. Only `Accept`, `Accept-Language`, `Accept-Encoding`, `Content-Type`, `Content-Length`, `Content-Encoding`, `Content-Language` and `User-Agent` stay, next to the headers that the HTTP library writes itself, such as `Host`. The dropped headers stay dropped for the rest of the chain, even when it returns to the first origin.
- The method and body follow the rules of the HTTP library. A `307` to another origin, for example, sends the body there.

The rule covers calls, uploads, event streams, and message channels where the library follows a redirect of their handshake. If the other server needs credentials, call it through an operation with a `.runtime` path.

## Rules of each client

- **Swift**: roundtrip-swift applies the rule since version 3.0.0.
- **Android**: the `followRedirects` and `followSslRedirects` settings of your `OkHttpClient` apply. Headers that your interceptors add are dropped too. Your cookie jar, authenticator and network interceptors still see every request and decide for themselves what the new host gets. Message channels follow redirects by the same rule.
- **Kotlin Multiplatform**: the `followRedirects` setting and the `HttpRedirect` plugin of your `HttpClient` apply; Ktor only follows redirects of `GET` and `HEAD` by default. Headers that your plugins and interceptors add are dropped too, except cookies that the storage of `HttpCookies` has for the new host. A redirected message channel opens with the CIO engine, and fails with the OkHttp, Darwin and Java engines. If you let an engine follow redirects itself in its own configuration, its rules apply instead.
- **TypeScript**: the client follows redirects itself in Node.js, Deno and Bun. Browsers hide redirects from scripts, so the browser follows them there, and sends your headers to another origin only when that origin allows them through CORS. React Native also follows redirects itself, by its own rules. Message channels do not follow redirects.
