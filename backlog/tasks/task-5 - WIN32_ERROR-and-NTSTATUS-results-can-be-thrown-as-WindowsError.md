---
id: TASK-5
title: WIN32_ERROR and NTSTATUS results can be thrown as WindowsError
status: To Do
assignee: []
created_date: '2026-12-02T05:25:37Z'
updated_date: '2026-12-02T05:25:45Z'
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
Functions that return a `WIN32_ERROR` (the registry, services and network management APIs) or an `NTSTATUS` (the native API, BCrypt) keep that result, as they do in windows-rs (decision-9). windows-rs gives both types an `ok()` method that turns a failure into its error type. windows-hs has nothing like it: `Core.check` takes an `HRESULT`, and `WIN32_ERROR` and `NTSTATUS` are newtypes of each generated module, so a caller unwraps the code, compares it with success, converts it and throws by hand after every call.

People calling those APIs should get the same `WindowsError`, with the system's message, that the rest of the bindings throw.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 One function call turns a failing `WIN32_ERROR` result into a thrown `WindowsError` whose code is the `HRESULT` for that error and whose message is the system text
- [ ] #2 `ERROR_SUCCESS` does not throw
- [ ] #3 The same exists for `NTSTATUS`, mapped to an `HRESULT` as windows-rs maps it
- [ ] #4 It works with the `WIN32_ERROR` and `NTSTATUS` types of any generated module
- [ ] #5 Wrappers still return the C result (decision-9)
- [ ] #6 The README shows it on a registry call
<!-- AC:END -->
