---
id: TASK-8
title: A failing WIN32_ERROR result can be thrown as WindowsError
status: To Do
assignee: []
created_date: '2026-12-02T05:56:32Z'
labels:
  - wrappers
  - errors
milestone: m-0
dependencies: []
priority: medium
type: enhancement
ordinal: 4000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Functions that return a `WIN32_ERROR` keep that result, as they do in windows-rs (decision-9). Most are in the registry, IP helper, Appx, shell, power and WNet APIs. windows-rs gives the type an `ok()` method that turns a failure into its error type.

In windows-hs, `Core.check (Core.hresultFromWin32 code)` throws the right `WindowsError`, but only for a bare number. `WIN32_ERROR` is a newtype of each generated module, so after every call the caller unwraps the code and converts it by hand. People calling those APIs should get, in one step, the same `WindowsError` with the system's message that the rest of the bindings throw.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 One function call turns a failing `WIN32_ERROR` result into a thrown `WindowsError`: `ERROR_FILE_NOT_FOUND` gives code `0x80070002` and the system message
- [ ] #2 `ERROR_SUCCESS` does not throw
- [ ] #3 It works with the `WIN32_ERROR` type of any generated module
- [ ] #4 Wrappers still return the C result (decision-9)
- [ ] #5 The sample, which CI runs on Windows, opens a registry key that does not exist with `regOpenKeyExW` and catches the `WindowsError`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 `cabal build all` and `cabal test all` pass
- [ ] #2 If the generator changed: the golden sample module is regenerated and `scripts/check-win32-surface.sh` passes
- [ ] #3 README.md and CLAUDE.md describe the behaviour as it now is
<!-- DOD:END -->
