---
id: doc-2
title: Win32 coverage measurements (2026-11-10)
type: other
created_date: '2026-12-02T05:13:48Z'
updated_date: '2026-12-02T05:13:50Z'
---
Measurements behind decision-7 (the Win32 package's API surface as the first
coverage target), taken on 2026-11-10 against Hackage Win32-2.14.2.2 and
Microsoft.Windows.SDK.Win32Metadata 71.0.45-preview. They are a record of
that day; `scripts/check-win32-surface.sh` and
`scripts/check-win32-namespaces.sh` give the current numbers.

## The Win32 package's surface

- Win32's foreign imports name 567 distinct C symbols. 544 map to a
  win32metadata function by exact name, with no W-suffix fallback, and none
  of the 544 is ambiguous across namespaces. They are
  `coverage/win32/names.txt`, written by `scripts/win32-surface-names.sh`.
- The other 23 are Win32's own C helpers (`HsWin32.h` `prim_*`, finalisers,
  `diatemp.h`, `dumpBMP.h`, `ellipse.h`), CRT functions (`_get_osfhandle`,
  `_open_osfhandle`, `wcslen`) and the macro `VER_SET_CONDITION`.
- windows-bindgen over the 544 names: no warnings, nothing dropped, 0.6 s,
  a 26,919-line module. It compiled under `-Wall -Werror` with GHC 9.12.2 in
  about a minute (with windows-core), 1.3 GB peak.
- 308 of the 544 functions have `SupportsLastError` in ImplMap.
- Six union types are reached: `CONTEXT_0`, `DEBUG_EVENT_0`, `INPUT_0`,
  `INPUT_RECORD_0`, `OVERLAPPED_0`, `SYSTEM_INFO_0`.
- Wrapper rules (decision-9) apply to 176 functions that check a `BOOL`, 52
  that check a handle and 3 that return an out parameter. 95 functions take
  string parameters (decision-11), 40 of them optional ones; 26 return
  strings (decision-12).

## Layout checks on that surface (mingw-w64)

409 C layout checks, all passing except:

- `CONTEXT` and `M128A` alignment: emitted 8, C has `DECLSPEC_ALIGN(16)`,
  and the metadata has no ClassLayout for them. Fixed since by the
  `declaredAlign` table (commit 6ee98bc); windows-sys 0.61 has the same
  8-byte alignment.
- `MEMORY_MAPPED_VIEW_ADDRESS`, a metadata-only struct with no C
  counterpart.
- The checker included only `windows.h`, so structs from `tlhelp32.h`,
  `shlwapi.h`, `shellapi.h`, `mapi.h`, `imm.h` and `dbghelp.h` did not
  compile. Fixed in the same commit.

## All of Win32

- First run over all 324 namespaces (52 s, 1.17M lines): 16,657 items
  skipped. 7,547 string constants, about 5,900 GUID constants, about 2,570
  `PROPERTYKEY`/`DEVPROPKEY` constants (`Constant` attribute), 350
  pointer- or handle-typed numeric constants (`HKEY_LOCAL_MACHINE`,
  `IDC_ARROW`), 56 variadic functions, about 25 from nested types of
  per-architecture structs, 33 missing x64 definitions.
- After every kind of constant was emitted (commit eb9c8af) and nested
  types resolved through the x64 enclosing definition: 105 skipped, 56
  variadic functions and 49 needing other metadata.
- After reading several metadata files (commit b0b167f): 59 skipped over
  the 324 namespaces plus `Windows.Win32.Graphics.Direct3D12`. 56 variadic
  functions, and 3 functions that need WinRT types
  (`CreateDispatcherQueueController`, `RoCreateNonAgilePropertySet`,
  `RoCreatePropertySetSerializer`). The 49 had been 46 items that depend on
  Direct3D 12 plus those 3.
- A module of the 46 formerly skipped items plus the Direct3D 12 namespace
  (29k lines) compiled with `-Wall -Werror` in 160 s, 2.9 GB. mingw-w64
  layout checks passed for the 290 of its 408 types that mingw declares;
  the other 118 are newer than mingw's headers, which have no `DirectML.h`.
  Compiling it found that `Int32` `minBound` enum values (-2147483648)
  overflowed without `NegativeLiterals`; generated modules now enable it
  (commit 7462b2e).
- The per-namespace compile check (commits f915b3d, edaf1fe): all 325
  namespace modules (2.8M lines) compile with `-O0 -Werror`. 67 items are
  skipped: 56 variadic functions and 11 that use WinRT types. From scratch
  it takes about 40 minutes with `JOBS=3`; peak memory is 3.7 GB, for
  `Web.MsHtml`. It found one generator bug: empty structs bound an unused
  pointer in `peek` (GDI+).
- mingw-w64 layout checks over all namespaces: 87,447 pass, 38,625 cannot
  be checked, 555 differ (543 distinct). The triage against the Windows SDK
  is in the layout triage document.

## Known at the time

- `winmd-dump --help` treats `--help` as a file name and crashes.
