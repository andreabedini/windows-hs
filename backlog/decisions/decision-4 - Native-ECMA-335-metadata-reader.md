---
id: decision-4
title: Native ECMA-335 metadata reader
date: '2026-12-02T05:16:04Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-09. Scope: the metadata reader (`winmd`).

win32metadata ships as `.winmd` files (ECMA-335, the .NET metadata format, in a PE container), such as `Windows.Win32.winmd` in the NuGet package Microsoft.Windows.SDK.Win32Metadata. A third-party JSON dump (win32json) exists and would be quicker to prototype against. windows-rs uses its own Rust reader (windows-metadata, now inside windows-bindgen).
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
Write a proper ECMA-335 reader in Haskell that reads `.winmd` files directly: PE/COFF headers, the CLI header, the metadata root and streams (`#~`, `#Strings`, `#Blob`, `#GUID`, `#US`), all metadata tables with coded indexes, signature blobs, and custom attribute blobs. The generator consumes metadata only through this reader. No win32json and no .NET tooling.
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- The reader is the first component to build. It is a standalone library usable by other tools, with no Windows-specific code.
- It must also handle WinRT `.winmd` files later (same format), even though WinRT projection is out of scope for now.

Revisions:
- 2026-11-09: created.
- 2026-12-02: moved from Hindsight to this repository.
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- Prototype against win32json first: rejected; it is third-party, can lag behind new metadata releases, and would be thrown away.
<!-- SECTION:ALTERNATIVES:END -->

