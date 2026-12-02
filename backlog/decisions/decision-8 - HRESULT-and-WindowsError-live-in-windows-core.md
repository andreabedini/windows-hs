---
id: decision-8
title: HRESULT and WindowsError live in windows-core
date: '2026-12-02T05:16:08Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-10. Scope: windows-core (`Windows.Core.HRESULT`, `Windows.Core.Error`), windows-bindgen (`coreType` in `Windows.Bindgen.Model`).

Each generated module used to define its own `HRESULT` newtype from `Windows.Win32.Foundation.HRESULT`. Error checking in windows-core needs an `HRESULT` type, and error codes from two generated modules, or from a module and the runtime, must be the same type to be compared or thrown together. windows-rs keeps `HRESULT` in windows-core (`windows_core::HRESULT`, `windows_core::Error`) for the same reason.
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
- windows-core defines `newtype HRESULT = HRESULT Int32` (the pure module `Windows.Core.HRESULT`, with `succeeded`, `failed` and `hresultFromWin32`) and the exception `WindowsError { errorCode :: HRESULT, errorMessage :: String }`, shown as "WindowsError 0x80070002: message".
- `Windows.Core.Error` adds `check`, `windowsError` (message from `FormatMessageW`), `getLastError`, `lastError` and `throwLastError`. `FormatMessageW` and `LocalFree` are resolved dynamically; only `GetLastError` is a static kernel32 import, as decision-2 allows.
- The generator maps `Windows.Win32.Foundation.HRESULT` to the core type (`coreType`), emits no definition for it, and re-exports it from the generated module.
- `GetLastError` is read after the call returns, in Haskell, with no C shim: calls are `safe`, and GHC's RTS saves and restores the last error in `suspendThread`/`resumeThread` and keeps it per TSO across context switches (`rts/Schedule.c`, ghc-9.12).

The maintainer approved recording this on 2026-11-10, after the work was done.
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- Generated modules depend on windows-core for `HRESULT`.
- Checked on Windows on 2026-11-10: a stress test with 64 threads (128,000 failing calls, a yield between the call and `lastError`) read no wrong last error with `+RTS -N1` or `-N4`.
- `Windows.Core.Error` calls Windows, so the windows-core test suite, which runs on Linux, does not cover it.

Revisions:
- 2026-11-10: created.
- 2026-12-02: moved from Hindsight to this repository. `IUnknown` later joined `HRESULT` as a type that comes from windows-core (`coreType`; see CLAUDE.md).
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- An `HRESULT` per module: incompatible types across modules.
- Capturing the last error in a C wrapper: unnecessary given what the RTS does.
<!-- SECTION:ALTERNATIVES:END -->

