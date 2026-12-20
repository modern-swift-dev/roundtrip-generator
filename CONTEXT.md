# API Generation

This context describes a shared API contract and the generation targets that turn it into application-facing artifacts.

## Language

**Backend generation target**:
A reusable generation target for an API's routes, input and output schemas, and integration wiring. Business logic and persistence belong to the consuming application.
_Avoid_: Backend implementation generator

**Reference backend**:
An existing backend whose conventions and behavior define the compatibility requirements for a backend generation target. FutureNXL is the first reference backend.
_Avoid_: Generated backend

**Express backend target**:
The backend generation target that serves generated routes through Express.
_Avoid_: TypeScript backend (now ambiguous)

**Bun backend target**:
The backend generation target that serves generated routes through Bun's native HTTP server, without Express. Running the Express backend target on the Bun runtime is not the Bun backend target.
_Avoid_: Express on Bun

**Reference target**:
A backend generation target whose observable HTTP behavior defines the compatibility requirements for another backend generation target. The Express backend target is the reference target for the Bun backend target.
_Avoid_: Reference backend (that term names an existing backend, not a generation target)

**Backend compatibility**:
The ability to express and implement the reference backend's API capabilities, including payload mappings, input and output handling, and route parameters. Compatibility permits changes to application imports and integration wiring; it does not require identical generated source layout.
_Avoid_: Drop-in replacement

**Wire name**:
The name of a payload field or route parameter in the API contract as transmitted between client and server.
_Avoid_: DTO property name

**Mapped DTO**:
An API payload representation whose properties use the contract's mapped property names. Conversion to and from wire names belongs to generation; conversion to application domain or persistence models belongs to the application.
_Avoid_: Domain model

**Event stream**:
An operation response delivered as server-sent events: after success headers, the server sends a sequence of stream events until it closes the connection. Errors before the first event are ordinary operation responses.
_Avoid_: SSE endpoint, EventSource

**Stream event**:
One named message in an event stream, identified by its wire name in the SSE `event:` field and carrying optional JSON data declared by a schema.
_Avoid_: Message, chunk

**Message channel**:
An operation upgraded to a WebSocket: after the handshake, the client and server exchange channel messages in both directions until either side closes the connection. Errors before the upgrade are ordinary operation responses.
_Avoid_: WebSocket endpoint, socket

**Channel message**:
One named message in a message channel, sent either by the client (a client message) or by the server (a server message). It is identified by its wire name in the `type` field of a JSON text frame and carries optional JSON data declared by a schema.
_Avoid_: Frame, event (reserved for stream events)

**Endpoint handler**:
An application-owned function that receives typed, validated endpoint input and returns an output value. Generated routes own input parsing and output validation and serialization. An endpoint handler is portable between the Express and Bun backend targets.
_Avoid_: Express controller

**API major**:
A major version of the API, served under its own path prefix such as `/api/v2`. A breaking change starts the next major while the previous major keeps being served next to it, and apps carry a client per major still served. An operation without majors is unversioned and served by every major.
_Avoid_: API version (ambiguous with release versions), revision

**Idempotency key**:
A client-chosen value in an operation's `Idempotency-Key` request header. The server keeps the first response for each key, per user, and answers a repeat of the key with that stored response. The client generates one key per user intent and reuses it on every retry.
_Avoid_: Request ID, deduplication token
