# ``SwiftApiGenerator``

Validate `GeneratorModels` descriptions and generate Swift REST client source files.

## Overview

`SwiftApiGenerator` takes an ``GeneratorModels/ApiPackage`` and writes generated Swift files to the package's `targetDirUrl`.

Use ``ApiGeneratorTool`` as the public entry point:

```swift
import SwiftApiGenerator

let tool = ApiGeneratorTool(package: package)
tool.execute([])
```

Before writing, the generator validates duplicate data-type definitions and operation-level model references. When `targetDirUrl` already exists, its contents are deleted before the new generated files are written.

The generator writes source files only. The generated project's `Package.swift` and external dependencies remain the caller's responsibility.

Generated sources require roundtrip-swift 1.3.0 or later. Event-stream operations return `AsyncThrowingStream<Event, any Error>`, or `AsyncThrowingStream<StreamMessage<Event>, any Error>` when resumable, opened through `RestClientProtocol/serverSentEvents(request:validStatusCode:)`. Message-channel operations return `MessageChannel<ClientMessage, ServerMessage>`, opened through `RestClientProtocol/webSocket(request:)`.

## Topics

### Entry Point

- ``ApiGeneratorTool``
