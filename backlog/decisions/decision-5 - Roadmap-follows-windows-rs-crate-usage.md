---
id: decision-5
title: Roadmap follows windows-rs crate usage
date: '2026-12-02T05:16:05Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-10. Scope: the whole repository (order of work).

After the sample ran under wine (commit a176bb8), the maintainer said they are not familiar with the Windows API and asked to "proceed in the same order of importance as windows-rs sees in the rust ecosystem", focusing on the core system first.

crates.io downloads on 2026-11-10, all-time / last 90 days:

- windows-sys: 1,894,738,762 / 502,968,857
- windows-targets: 1,225,865,308 / 281,852,772
- windows-link: 553,220,711 / 197,007,857
- windows-core: 532,981,187 / 159,174,117
- windows-result: 460,581,131 / 154,151,388
- windows-strings: 417,334,368 / 143,453,553
- windows: 400,502,411 / 107,831,824
- windows-registry: 159,263,813 / 47,629,574
- windows-bindgen: 6,722,079 / 999,166
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
Work in this order:

1. windows-sys parity: complete raw bindings for all of Win32 (constants of every kind, union fields, explicit layouts, nothing dropped).
2. windows-result: `HRESULT` and `WIN32_ERROR` errors with messages, last-error capture.
3. windows-strings: string types and helpers.
4. windows-core: COM interfaces (`IUnknown`, reference counting, `QueryInterface`).
5. windows: ergonomic bindings (COM methods, wrappers that return results).
6. Convenience libraries (windows-registry and the like) later.

Tooling conveniences, such as looking up an item by its short name, are deferred; the README documents the gap and the workarounds instead.
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- Raw coverage is measured by running windows-bindgen over every namespace and counting skipped items.
- Short-name lookup waits until the core is done.
- doc-4 records how far each step had got by 2026-11-16.

Revisions:
- 2026-11-10: created.
- 2026-12-02: moved from Hindsight to this repository.
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- COM interfaces first (proposed by the assistant): rejected in favour of following windows-rs usage, where the raw windows-sys layer dominates.
<!-- SECTION:ALTERNATIVES:END -->

