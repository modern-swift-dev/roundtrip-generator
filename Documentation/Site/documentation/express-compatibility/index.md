---
title: "What the Express server supports"
description: "The features of a contract that the Express target supports, and the test of each."
group: Reference
order: 6
---

# What the Express server supports

The table lists the features of a contract, and the test that covers each in the Express target. The names are test functions in `TypeScriptBackendGeneratedPackageTests`. Every test uses the generated TypeScript as an application would, or sends HTTP requests to it.

| Shared mapping capability | Passing fixture |
| --- | --- |
| Standalone/existing layouts, deterministic preview, managed-file safety, stale cleanup | `TypeScriptBackendGeneratorTests` ownership and regeneration tests; `samples/generate.sh` checksum validation |
| String, bool, floating point, every signed/unsigned integer width and boundary | `generated package compiles and serves its route`; `generated package serves complete numeric and root body matrix` |
| Exact wide JSON numbers, nested arrays/dictionaries, and application transformations | `generated package compiles and serves its route`; sample `POST /profiles/{profile_id}/ledger` |
| UUID, ISO-8601 instant, URL, padded base64, calendar date, and local time | `generated package compiles and serves its route`; sample profile and ledger routes use the pinned Swift wire forms |
| Root primitive, array, and dictionary JSON bodies | `generated package serves complete numeric and root body matrix` |
| Nested objects, arrays, dictionaries, nullable entries, optional/null fields, and shared references | `generated package compiles and serves its route` |
| Mapped names, unpublished fields, and recursive private-field projection | `generated package serves complete numeric and root body matrix`; sample profile output removes geometry/payment values |
| String/integer enums, exact wide enum values, defaults, and invalid-value rejection | `generated package compiles and serves its route` |
| Dynamic primary/alternate/embedded payload layouts, mapped variant fields, extras, and invalid variants | `generated package compiles and serves its route` |
| External and generic runtime schemas, projection, transformed handler types, and incompatible bindings | `generated package compiles and serves its route` compile and HTTP fixtures |
| Three-state patch omission/assignment/deletion with nested and mapped fields | `generated package compiles and serves its route`; sample `PATCH /profiles/{profile_id}` uses Swift-compatible wire values |
| Every parameter location and datatype, comma arrays, path/cookie escaping, required/optional values | `generated package binds route parameters over HTTP` |
| GET/POST/PUT/PATCH/DELETE, JSON, bodyless, raw/file bytes, MIME types, statuses, and headers | `generated package preserves raw and bodyless transport`; `generated package serves complete numeric and root body matrix` |
| Secured/optional/unsecured policies, typed context, middleware/parser order, custom errors, and invalid-output rejection | `generated package integrates authentication context and application errors`; executable sample profile routes |
| Structured multipart required/additional parts and application upload rejection | `generated package serves structured and raw multipart requests`; sample profile-photo route |
| Repeated receipt parts requiring byte-exact raw multipart | `generated package serves structured and raw multipart requests`; sample `POST /receipts/raw` |
| Event streams: framing, data-less events, keep-alive, pre-stream errors, validation abort, event data bindings, disconnect cancellation and `Last-Event-ID` | `generated package serves event streams over HTTP`; sample `/showcase/events` routes |
| Message channels: framing, both unions, subprotocol headers, context middleware, size and buffer limits, pre-upgrade errors, unknown types, close codes, ping and disconnect cancellation | sample `/showcase/rooms/{room_id}/chat` channel, exercised over a real WebSocket by `samples/typescript-backend/test.mjs` |
| Absolute and runtime operation URLs | Skipped, see `generated backend excludes absolute and runtime operation paths`; the runtime receipt-image operation has no fabricated backend route |
| Swift protocols, imports, and value/reference implementation choices | Not applicable to the TypeScript runtime, per the accepted generation-boundary decision |

To run these tests, see [Sample projects](/docs/roundtrip-generator/documentation/repository-samples/#test-the-express-server).
