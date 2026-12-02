---
updated_date: '2026-12-02T08:44:04Z'
id: decision-12
title: Returned strings are OsString
date: '2026-12-02T05:16:12Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-10. Scope: windows-bindgen (`wideBuffers` and `ReturnString` in `Windows.Bindgen.Emit`; `freeWith` and FreeWith functions in `Windows.Bindgen.Model.select`), windows-core (`withWideBuffer`, `peekWideBuffer`, `peekWideString`, `takeWideString` in `Windows.Core.WideString`).

After string parameters took `OsString` (decision-11), the maintainer said "go ahead with returned strings as OsString" (2026-11-10). Windows returns strings in two ways.

Caller buffers: `[Out] PWSTR` with `NativeArrayInfo(CountParamIndex = n)` naming the size parameter, in UTF-16 units. 515 functions in the metadata; 31 on the `Win32` package's surface. What each does when the buffer is too small differs, and the metadata does not record it: `GetCurrentDirectoryW` returns the size it needs and writes nothing; `GetModuleFileNameW` truncates and returns the buffer size; `GetWindowTextW` truncates silently; `ExpandEnvironmentStringsW` counts the NUL. Four (`GetComputerNameW`, `GetUserNameW`, `RegEnumValueW`, `RegQueryInfoKeyW`) pass the size through an `[In][Out]` pointer, and Windows writes a count back through it: the length written or, when the buffer is too small, the size to come back with. 229 functions in the metadata have such a buffer. About 80 of them have a result that decision-9 checks (36 `BOOL` with the last error, 44 `HRESULT`); the others keep their C result.

Strings Windows allocates: `[Out] PWSTR*`. Only 15 parameters in the whole metadata carry `FreeWith`, and only two are strings: `SHGetKnownFolderPath` (`CoTaskMemFree`, `HRESULT`) and `CredMarshalCredentialW` (`CredFree`, `BOOL`). 267 other `[Out] PWSTR*` parameters name no free function, and some point into a caller buffer, not an allocation (`GetFullPathNameW`'s `lpFilePart`).

windows-rs 0.58 turns buffer and size into one `&mut [u16]` slice in the same cases (the size parameter an `[In]` integer used by no other array) and returns nothing as a string. It leaves buffers sized through a pointer raw: the caller owns the size variable, and reads it after an error.
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
- Buffers: the buffer parameter is dropped from the wrapper; the size parameter stays and is the capacity. The wrapper allocates a zeroed buffer (NULL for a size of 0 or less), calls, and returns the contents up to the first NUL (or all of it) as `Core.OsString`, after the C result as shaped by the windows-rs rules: `getCurrentDirectoryW :: Word32 -> IO (Word32, Core.OsString)`. A checked `BOOL` leaves only the strings: `getVolumeInformationW :: ... -> IO (Core.OsString, Core.OsString)`. Retrying with a larger size is the caller's job. The Haddock comment names the buffer and the size, and tells callers to pass NULL for other `[Out] PWSTR*` parameters, which would point into the freed buffer.
- Buffers sized through a pointer (decided 2026-12-02; TASK-4 implements it, and until then they stay raw): the wrapper takes the capacity instead of the buffer and the pointer, and passes the capacity through a pointer of its own.
  - Where decision-9 checks the result, a failure after which Windows wrote back a count larger than the capacity is not thrown: the wrapper returns `Left` with that count. Every other failure throws, and success is `Right` with the string: `getComputerNameW :: Word32 -> IO (Either Word32 Core.OsString)`. The signal is the count, not the error code, because functions use different codes for a buffer that is too small.
  - Where the C result is kept (`RegEnumValueW` returns a `WIN32_ERROR`), the wrapper returns that result, the count written back, and the string.
  - Calling again with the size asked for is not done by the wrapper. windows-core has one function for it, which takes a first capacity and the wrapper and returns the string (`Core.sized 16 getComputerNameW`; the name is not settled).
  - Functions with more than one such buffer, or whose count pointer is optional, stay raw for now.
- Allocated strings: only a returned out parameter (the windows-rs 0.58 retval rule, so `HRESULT` or void functions) of type `PWSTR*` with `FreeWith(f)`, where `f` returns void and takes one pointer, becomes `Core.OsString`. The pointer starts NULL, is read if the `HRESULT` succeeds, and is freed with `f` whether or not it does (`SHGetKnownFolderPath` requires freeing on failure). `select` adds every function named by a `FreeWith` attribute to the selection.
- Not under `--sys`.
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- 26 functions of the `Win32` package's surface return strings this way. Checked on Windows on 2026-11-10: `GetCurrentDirectoryW` size query and then read, `GetModuleFileNameW` truncating to 3 characters and returning 4, `SHGetKnownFolderPath` returning the Documents path.
- The wrapper's buffer read stops at the first NUL, so a function that writes embedded NULs (`MultiByteToWideChar` with explicit lengths) loses what follows; such cases need `--sys` or a raw call.
- A string buffer sized through a pointer is the one place where a failure of a checked function is returned instead of thrown (decision-9). That a failure with a larger count always means "too small" is read from the documentation of `GetComputerNameW` and `GetUserNameW`, and is not checked on Windows yet; TASK-4 checks it.
- Revisit if win32metadata gains more `FreeWith` annotations or a description of buffer protocols.

Revisions:
- 2026-11-10: created.
- 2026-12-02: moved from Hindsight to this repository. `FreeWith` on interface method parameters is followed too (commit d60a05b).
- 2026-12-02: buffers sized through a pointer are returned too, with the size needed as a value. The maintainer asked whether decision-9 should be revisited for them and chose this instead ("an intermediate wrapper for the pattern 'return the buffer size needed'").
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- Retry loops in generated code: impossible to get right for buffers sized by an integer without knowing each function's too-small protocol. For buffers sized through a pointer the count gives a signal, but calling a function twice is not always harmless and the first capacity is a guess, so the loop is a function the caller applies.
- Stop checking the result of functions with such a buffer (a change to decision-9): the caller would test the `BOOL` and read the last error by hand for every one of them, to save one case.
- Throw as decision-9 says and lose the count: the caller cannot learn the size to come back with.
- Keep buffers raw (`PWSTR` plus size): no `OsString` results, which the maintainer asked for.
- Free allocated strings that have no `FreeWith` by guessing (`LocalFree`, `CoTaskMemFree`): wrong for some functions, and some `PWSTR*` outputs are not allocations.
<!-- SECTION:ALTERNATIVES:END -->

