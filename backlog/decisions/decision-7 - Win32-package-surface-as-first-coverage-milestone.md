---
id: decision-7
title: Win32 package surface as first coverage milestone
date: '2026-12-02T05:16:07Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-10. Scope: windows-bindgen, windows-core.

The generator handled functions, constants, enums, typedefs, structs and callbacks, but there was no measurable answer to "is it complete enough?". The previous priority list put COM method tables first, then last-error capture, union accessors, wider layout checks and Windows CI.

Hackage's `Win32` package covers the Win32 APIs the Haskell ecosystem has actually needed (files, processes, threads, memory, console, registry, DLLs, windowing and messages, basic GDI); `base`, `directory`, `process` and `time` depend on it on Windows. It has almost no COM.
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
The first milestone is to cover the same API surface as Hackage's `Win32` package, generated in the windows-rs way (raw bindings plus an idiomatic layer driven by the metadata), not by porting `Win32`'s hand-written wrappers.

`Win32`'s list of foreign imports is used as a checklist: map each C function to its win32metadata name, run windows-bindgen over the list, and order generator work by what blocks the most functions. COM moves after this milestone.
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- Last-error capture, union support and the idiomatic layer (out parameters, `SetLastError`, `RetVal`, `HRESULT`, handle freeing) moved ahead of COM.
- Mapping C names to metadata names needs a lookup by short name, which makes that tool work necessary.
- Does not change decision-3: `Win32` is a checklist, never a dependency or a source of types.
- Not a decision to publish a package equivalent to `Win32`; see decision-1.
- The checklist is `coverage/win32/names.txt` (544 functions); doc-2 has the measurements.

Revisions:
- 2026-11-10: created.
- 2026-12-02: moved from Hindsight to this repository.
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- COM interfaces first: the bigger differentiator against `Win32`, but a large job that `Win32`'s users do not need; kept as the second milestone.
<!-- SECTION:ALTERNATIVES:END -->

