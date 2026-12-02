---
id: decision-3
title: Independent of the Win32 package
date: '2026-12-02T05:16:03Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-09. Scope: the whole repository.

Hackage's `Win32` package provides hand-written, partial Win32 bindings with its own types (`HANDLE`, `HWND`, `BOOL` and so on). windows-hs generates bindings from win32metadata and could either reuse those types for interoperability or define its own.
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
Start clean: windows-hs does not depend on the `Win32` package and defines all its own types, derived from the metadata.
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- Users who mix both libraries must convert between types. Both are thin wrappers over pointers and integers, so coercions are cheap.
- An optional interop module could be added later if demand appears.
- The `Win32` package is still used as a checklist of APIs (decision-7), never as a dependency or a source of types.

Revisions:
- 2026-11-09: created.
- 2026-12-02: moved from Hindsight to this repository.
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- Reuse `Win32`'s types so values flow between the two libraries: rejected because it ties the generated type design (typed handles, newtype enums and so on) to hand-written choices and adds a dependency.
<!-- SECTION:ALTERNATIVES:END -->

