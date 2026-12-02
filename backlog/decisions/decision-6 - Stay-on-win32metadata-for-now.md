---
id: decision-6
title: Stay on win32metadata for now
date: '2026-12-02T05:16:06Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-10; to be reviewed later. Scope: the whole repository (the metadata source).

windows-rs replaced win32metadata with its own metadata, built from the Windows SDK headers with clang, stored as RDL text and organised by C header. windows-bindgen 0.100.0 (2026-09-03) is the first release on it; the `windows` and `windows-sys` crates on crates.io (0.62.2 and 0.61.2) were still built from win32metadata. doc-1 has the details.

The new metadata records alignment (`DECLSPEC_ALIGN`), which win32metadata 71.0.45-preview cannot express, so x64 `CONTEXT` and `M128A` come out 8-aligned instead of 16. But it drops most of what the generator's wrapper rules read: `SetLastError`, `NativeArrayInfo`, `FreeWith`, `CanReturnMultipleSuccessValues`, `NativeEncoding` and the enums built from constants.

win32metadata is still published (71.0.45-preview on 2026-11-05) and still feeds Microsoft's C# projection and several community ones.
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
Keep win32metadata (Microsoft.Windows.SDK.Win32Metadata, pinned in `scripts/fetch-metadata.sh`) as the input. The maintainer said: "stay on win32metadata for the moment, we will review this decision later."
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- The alignment of `DECLSPEC_ALIGN` types is patched with an override table, `declaredAlign` in `windows-bindgen/src/Windows/Bindgen/Layout.hs` (commit 6ee98bc), checked against the Windows SDK headers (decision-15).
- Function wrappers follow windows-rs 0.58, the rules windows-rs applied to win32metadata (decision-9).
- Revisit when windows-rs republishes `windows` and `windows-sys` on its new metadata, or if win32metadata stops being published.

Revisions:
- 2026-11-10: created.
- 2026-11-10: the alignment gap is patched with the `declaredAlign` table; linked the wrapper decision that depends on this one.
- 2026-12-02: moved from Hindsight to this repository. The context said the new metadata was unreleased; corrected from the research in doc-1 (windows-bindgen 0.100.0 is released, the `windows` crates are not republished), and added what the new metadata drops.
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- Follow windows-rs to its RDL metadata now: deferred. It was still changing, and the generator's wrapper rules cannot be applied to it.
<!-- SECTION:ALTERNATIVES:END -->

