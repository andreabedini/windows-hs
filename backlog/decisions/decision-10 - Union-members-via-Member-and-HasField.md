---
id: decision-10
title: Union members via Member and HasField
date: '2026-12-02T05:16:10Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-10. Scope: windows-core (`Windows.Core.Member`), windows-bindgen (the `KUnion` branch of `emitType`).

Unions and explicit-layout structs are generated as newtypes over their bytes (`FixedArray`), because their members overlap. Users had no way to read a member (such as `SYSTEM_INFO`'s `wProcessorArchitecture`) without `peekByteOff` by hand. Struct records are read with `OverloadedRecordDot` (`DuplicateRecordFields`, `NoFieldSelectors`), so union members should read the same way. windows-rs uses Rust unions: `info.Anonymous.Anonymous.wProcessorArchitecture`, and builds values with `INPUT_0 { ki: ... }`.
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
- windows-core has `class (Storable u, Storable a) => Member (name :: Symbol) u a | name u -> a where memberOffset :: Int`, with `getMember`, `setMember` and `zeroed` (all bytes zero, like `Default::default()` or `= {0}`).
- For each member whose type can be emitted, the generator writes a `Core.Member "name" U T` instance (its offset) and an `R.HasField "name" U T` instance that uses `Core.getMember`. Members read like fields: `info.anonymous.anonymous.wProcessorArchitecture`. Values are built with `Core.setMember @"ki" x Core.zeroed`.
- Member types are part of the dependency closure (`defDeps`).

The maintainer approved recording this on 2026-11-10, after the work was done.
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- Generated modules need `FlexibleInstances`, `MultiParamTypeClasses` and `TypeApplications`.
- Reading a member copies the union (`with` and `peekByteOff`).
- Checked on Windows on 2026-11-10: the sample reads `PROCESSOR_ARCHITECTURE` 9 (AMD64) from `SYSTEM_INFO`.

Revisions:
- 2026-11-10: created.
- 2026-12-02: moved from Hindsight to this repository.
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- Sum types: wrong; a C union holds all members at once and does not record the active one.
- Generated getter and setter functions per member: names clash across unions and do not read like struct fields.
<!-- SECTION:ALTERNATIVES:END -->

