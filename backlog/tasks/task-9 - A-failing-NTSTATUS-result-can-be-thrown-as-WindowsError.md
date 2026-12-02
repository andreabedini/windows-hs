---
id: TASK-9
title: A failing NTSTATUS result can be thrown as WindowsError
status: To Do
assignee: []
created_date: '2026-12-02T05:56:33Z'
labels:
  - wrappers
  - errors
milestone: m-0
dependencies: []
priority: medium
type: enhancement
ordinal: 5000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Functions that return an `NTSTATUS` keep that result, as they do in windows-rs (decision-9). In the metadata windows-hs reads they are mostly BCrypt, LSA and HID. A status is a failure when it is negative. windows-rs gives the type an `ok()` method, and maps a status to an `HRESULT` by setting bit `0x10000000`, the `FACILITY_NT_BIT` (`HRESULT::from_nt`).

windows-hs has nothing for it: `NTSTATUS` is a newtype of each generated module, and `Core.check` takes an `HRESULT`. The text for these codes is in the message table of `ntdll.dll`, which the message lookup behind `WindowsError` does not read today, so the same code that works for Win32 errors would give an empty message here.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 One function call turns a negative `NTSTATUS` into a thrown `WindowsError` whose code is the status with bit `0x10000000` set, as `HRESULT::from_nt` in windows-rs gives
- [ ] #2 A status of zero or above does not throw
- [ ] #3 The message of the error is the system text for the status, read from `ntdll.dll`, and is not empty
- [ ] #4 It works with the `NTSTATUS` type of any generated module
- [ ] #5 Wrappers still return the C result (decision-9)
- [ ] #6 A test that runs in CI on Windows checks the code and the message for `STATUS_INVALID_HANDLE` (`0xC0000008`)
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 `cabal build all` and `cabal test all` pass
- [ ] #2 If the generator changed: the golden sample module is regenerated and `scripts/check-win32-surface.sh` passes
- [ ] #3 README.md and CLAUDE.md describe the behaviour as it now is
<!-- DOD:END -->
