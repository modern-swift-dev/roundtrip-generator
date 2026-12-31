---
title: "Paths and routes"
description: "How paths are encoded, what placeholders can do, and when two operations share a route."
group: Reference
order: 2
---

# Paths and routes

This page has the rules for the `path` of an operation. [Describe an operation](/docs/roundtrip-generator/documentation/operations/) shows how to declare one.

## Text in a path

Any character in a relative path stands for itself, whether you write it plainly or percent-encoded: `/café` and `/caf%C3%A9` are the same path, and `/items:batch`, `/fn(x)` and `/100%` need no escaping. Clients, servers and OpenAPI documents all use one encoding, in which the characters that URLs allow in a path stay as they are, except for `;`, which is sent as `%3B`. Text is case-sensitive.

## Placeholders

`{name}` is a placeholder. Write `%7B` and `%7D` for braces, and `%2F` for a slash inside a segment. A placeholder can have text around it, such as `/files/{name}.json`, `/items/{id}:cancel`, or `/ranges/{low}..{high}`, where the last placeholder gets the text after the last `..`. The Vapor generator refuses these paths, because Vapor only matches whole segments.

### Values that a client refuses

Path parameters are percent-encoded. Generated clients refuse an empty value, `.` and `..` with their own error (`ApiError.invalidURL` in Swift, `ApiError.InvalidUrl` in Kotlin and `ApiError.invalidUrl()` in TypeScript) before sending anything, because a URL resolves these values, encoded or not, to another endpoint.

## Two operations with one route

Two operations cannot have the same method and relative path. The names of placeholders make no difference, so `GET /items/{id}` and `GET /items/{name}` are the same route, and every generator refuses them. Neither does a slash at the end: `/items` and `/items/` are one route too. Operations that differ in method, or in the rest of the path, can name the same placeholder differently, such as `GET /users/{id}` and `GET /users/{user_id}/posts`. A message channel can share its path with an ordinary `GET` in Express and Spring Boot; the Vapor and OpenAPI generators refuse that.

## Paths that are refused

Every generator refuses a relative path that not every target could send or match:

- `?` or `#`: declare a query parameter instead. `%3F` and `%23` are fine, and absolute and runtime URLs may have a query and a fragment.
- Two placeholders without text between them, such as `{a}{b}`.
- An empty segment, `.` or `..`, such as in `/items//parts`.
- Control characters, and percent-encoded bytes that are not UTF-8.
