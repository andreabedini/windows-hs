---
updated_date: '2026-12-02T08:44:04Z'
id: decision-9
title: Function wrappers follow windows-rs 0.58
date: '2026-12-02T05:16:09Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-10. Scope: windows-bindgen (`functionShape` in `Windows.Bindgen.Emit`), windows-core (`Windows.Core.Error`).

Generated functions used to keep their raw C signatures, so callers checked `BOOL`s, `HRESULT`s and handles by hand.

Current windows-rs no longer reads win32metadata: it builds its own metadata from the SDK headers, where `[RetVal]` is recorded explicitly (doc-1). win32metadata 71.0.45-preview marks only one parameter of a function with `RetValAttribute` (`DCompositionGetTargetStatistics`), so the current windows-rs rules cannot be applied to its functions. COM methods do carry it (72 parameters on `IHTMLDocument2` alone), and a method parameter that has it is returned.

windows-rs 0.58 generated from win32metadata; its rules are in `crates/libs/bindgen/src/metadata.rs` and `rust/functions.rs` at the 0.58.0 tag. windows-bindgen 0.59 to 0.66 still read win32metadata and keep the same rules in reorganised code (`types/cpp_method.rs`).
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
Wrappers follow the windows-rs 0.58 `SignatureKind` rules:

- `HRESULT` result: checked with `Core.check`; throws `WindowsError` on failure (ResultVoid, ResultValue).
- `BOOL` result from a function marked `SetLastError` (ImplMap flag 0x40): throws `Core.throwLastError` when zero.
- Handle result from a `SetLastError` function: throws when the value is one of the type's `InvalidHandleValueAttribute` values, or null if it has none. `LocalFree` is excluded, as in 0.58 (`handle_last_error`).
- A trailing out-only parameter (not In, not Optional, not an array, pointee not void, not a callback, at most 16 bytes, no other out parameters) is allocated by the wrapper and returned.
- `CanReturnMultipleSuccessValuesAttribute` (such as `CoInitializeEx`, where `S_FALSE` is success) keeps the raw `HRESULT` (PreserveSig).
- Everything else (`WIN32_ERROR`, `NTSTATUS`, plain numbers) keeps its C result.

`windows-bindgen --sys` (`cfgSys`) keeps every C signature, like windows-sys.

The maintainer approved recording this on 2026-11-10, after the work was done.
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- On the `Win32` package's surface (544 functions): 176 `BOOL` checks, 52 handle checks, 3 returned out parameters.
- This decision covers results. Parameters are projected by later decisions: strings (decision-11, decision-12) and interfaces (decision-14 and the Query shape described in CLAUDE.md). `BOOL` parameters, arrays and other optional parameters are not projected yet.
- COM methods get the same rules, never `SetLastError`.
- One failure of a checked function is returned instead of thrown: a string buffer sized through a pointer that is too small (decision-12).
- Checked on Windows on 2026-11-10: `closeHandle (HANDLE nullPtr)` throws "WindowsError 0x80070006: The handle is invalid.", and `shGetKnownFolderPath` returns the path.
- Revisit if the project moves to windows-rs's own metadata (decision-6).

Revisions:
- 2026-11-10: created.
- 2026-12-02: moved from Hindsight to this repository. The context said 0.58 was the last release generated from win32metadata; corrected as in commit 1d7de6d (0.59 to 0.66 still read it, 0.58 stays the reference for the rules). Noted which parameters have been projected since.
- 2026-12-02: the context said one parameter in the whole file has `RetValAttribute`. That is true of functions only; corrected.
- 2026-12-02: noted the exception that decision-12 makes for string buffers sized through a pointer.
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- Current windows-rs rules: need `RetVal` data that win32metadata does not carry.
- Raw signatures only: every caller re-implements error checking; not like windows-rs.
<!-- SECTION:ALTERNATIVES:END -->

