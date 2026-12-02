---
id: decision-15
title: Layout checks against the Windows SDK
date: '2026-12-02T05:16:15Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-16. Scope: `scripts/check-win32-namespaces.sh`, `scripts/known-layout-mismatches.txt`, `scripts/msvc-layout/`, `scripts/fetch-msvc-headers.sh`, `Windows.Bindgen.Layout`.

Generated struct layouts (sizes, alignments and field offsets from `Windows.Bindgen.Layout`) were checked only against mingw-w64's headers, which lack many types and differ from the Windows SDK in places. That check reported 543 distinct mismatches that mixed generator bugs with mingw differences, so it could only be advisory.

win32metadata 71.0.45-preview is generated from Windows SDK 10.0.28000. Checking against that SDK found three real generator bugs (declared alignment lowered by packing, nested types not inheriting packing, three types missing from `declaredAlign`), fixed in commits bb84f5f and c6d5dad, and left 43 mismatched assertions, none a generator bug. doc-3 has the triage.
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
- Struct layouts are checked against the headers of the Windows SDK that win32metadata is generated from (10.0.28000 plus MSVC CRT 14.52, downloaded with xwin 0.10.0 from the VS 2026 manifest, version 18, by `scripts/fetch-msvc-headers.sh` into the git-ignored `msvc/`). clang compiles the checks with `--target=x86_64-pc-windows-msvc`, as C++20 (some SDK headers are C++ only), with `-DWIN32=1`, `scripts/msvc-layout/prelude.h` included first, and wrapper headers there that use `#include_next` to supply prerequisites or work around conflicting headers.
- `scripts/known-layout-mismatches.txt` lists, as "NAMESPACE ASSERTION" with the reason per group, the mismatches that are not generator bugs. `check-win32-namespaces.sh` fails on a mismatch against the SDK that the list does not have, and on a listed entry that no longer mismatches, counting only the namespaces checked (so `ONLY` works). An entry is added only once the header shows the generator is right.
- The mingw-w64 check stays, advisory only.
- The generator does not override win32metadata errors with hand-written tables: `POINTER_32` fields in the `*32` structs (SCSI, ATA and MPIO pass-through, `IP_OPTION_INFORMATION32`, `ICMP_ECHO_REPLY32`), `CLS_SCAN_CONTEXT`'s per-field `__declspec(align(8))`, `NETLOGON_LOGON_IDENTITY_INFO`'s `OLD_LARGE_INTEGER`, `TCP_REQUEST_QUERY_INFORMATION_EX_XP`'s x86-sized array, `TIMECAPS`'s `pack(1)`. The maintainer judged such overrides not worth it. `declaredAlign` (the `DECLSPEC_ALIGN` types) remains the only override table.
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- Running `scripts/check-win32-namespaces.sh` with the SDK headers present is the layout regression test; a generator change that alters a layout the SDK check covers fails it.
- Moving to a new win32metadata release means moving the SDK version in `fetch-msvc-headers.sh` (manifest, SDK, CRT) and revisiting the list.
- Without `msvc/splat` or clang the SDK check is skipped and nothing fails.
- Revisit if windows-rs or win32metadata fixes the metadata errors, or if overrides become needed for an API that users call.

Revisions:
- 2026-11-16: created.
- 2026-12-02: moved from Hindsight to this repository.
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- Installing VS Build Tools on the Windows VM and running `cl.exe`: rejected on 2026-11-11 (copying files on every run, a limit of 100 errors, a separate error classifier).
- Failing on any mismatch, with no list: errors in the metadata would make the check always fail.
- Keeping all layout checks advisory: generator changes that break layouts would go unnoticed.
- Overrides in the generator for the metadata errors above: not worth it; the affected structs are rarely used (the `*32` ones are for 32-bit callers of 64-bit drivers).
<!-- SECTION:ALTERNATIVES:END -->

