---
id: decision-12
title: Returned strings are OsString
date: '2026-12-02T05:16:12Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-10. Scope: windows-bindgen (`wideBuffers` and `ReturnString` in `Windows.Bindgen.Emit`; `freeWith` and FreeWith functions in `Windows.Bindgen.Model.select`), windows-core (`withWideBuffer`, `peekWideBuffer`, `peekWideString`, `takeWideString` in `Windows.Core.WideString`).

After string parameters took `OsString` (decision-11), the maintainer said "go ahead with returned strings as OsString" (2026-11-10). Windows returns strings in two ways.

Caller buffers: `[Out] PWSTR` with `NativeArrayInfo(CountParamIndex = n)` naming the size parameter, in UTF-16 units. 515 functions in the metadata; 31 on the `Win32` package's surface. What each does when the buffer is too small differs, and the metadata does not record it: `GetCurrentDirectoryW` returns the size it needs and writes nothing; `GetModuleFileNameW` truncates and returns the buffer size; `GetWindowTextW` truncates silently; `ExpandEnvironmentStringsW` counts the NUL. Four (`GetComputerNameW`, `GetUserNameW`, `RegEnumValueW`, `RegQueryInfoKeyW`) pass the size through an `[In][Out]` pointer.

Strings Windows allocates: `[Out] PWSTR*`. Only 15 parameters in the whole metadata carry `FreeWith`, and only two are strings: `SHGetKnownFolderPath` (`CoTaskMemFree`, `HRESULT`) and `CredMarshalCredentialW` (`CredFree`, `BOOL`). 267 other `[Out] PWSTR*` parameters name no free function, and some point into a caller buffer, not an allocation (`GetFullPathNameW`'s `lpFilePart`).

windows-rs 0.58 turns buffer and size into one `&mut [u16]` slice in the same cases (the size parameter an `[In]` integer used by no other array) and returns nothing as a string.
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
- Buffers: the buffer parameter is dropped from the wrapper; the size parameter stays and is the capacity. The wrapper allocates a zeroed buffer (NULL for a size of 0 or less), calls, and returns the contents up to the first NUL (or all of it) as `Core.OsString`, after the C result as shaped by the windows-rs rules: `getCurrentDirectoryW :: Word32 -> IO (Word32, Core.OsString)`. A checked `BOOL` leaves only the strings: `getVolumeInformationW :: ... -> IO (Core.OsString, Core.OsString)`. Retrying with a larger size is the caller's job. Buffers sized through a pointer stay raw. The Haddock comment names the buffer and the size, and tells callers to pass NULL for other `[Out] PWSTR*` parameters, which would point into the freed buffer.
- Allocated strings: only a returned out parameter (the windows-rs 0.58 retval rule, so `HRESULT` or void functions) of type `PWSTR*` with `FreeWith(f)`, where `f` returns void and takes one pointer, becomes `Core.OsString`. The pointer starts NULL, is read if the `HRESULT` succeeds, and is freed with `f` whether or not it does (`SHGetKnownFolderPath` requires freeing on failure). `select` adds every function named by a `FreeWith` attribute to the selection.
- Not under `--sys`.
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- 26 functions of the `Win32` package's surface return strings this way. Checked on Windows on 2026-11-10: `GetCurrentDirectoryW` size query and then read, `GetModuleFileNameW` truncating to 3 characters and returning 4, `SHGetKnownFolderPath` returning the Documents path.
- The wrapper's buffer read stops at the first NUL, so a function that writes embedded NULs (`MultiByteToWideChar` with explicit lengths) loses what follows; such cases need `--sys` or a raw call.
- Revisit if win32metadata gains more `FreeWith` annotations or a description of buffer protocols.

Revisions:
- 2026-11-10: created.
- 2026-12-02: moved from Hindsight to this repository. `FreeWith` on interface method parameters is followed too (commit d60a05b).
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- Retry loops in generated code: impossible to get right without knowing each function's too-small protocol.
- Keep buffers raw (`PWSTR` plus size): no `OsString` results, which the maintainer asked for.
- Free allocated strings that have no `FreeWith` by guessing (`LocalFree`, `CoTaskMemFree`): wrong for some functions, and some `PWSTR*` outputs are not allocations.
<!-- SECTION:ALTERNATIVES:END -->

