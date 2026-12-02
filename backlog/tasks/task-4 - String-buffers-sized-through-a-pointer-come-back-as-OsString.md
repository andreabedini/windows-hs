---
id: TASK-4
title: String buffers sized through a pointer come back as OsString
status: To Do
assignee: []
created_date: '2026-12-02T05:25:36Z'
updated_date: '2026-12-02T05:25:45Z'
labels:
  - wrappers
  - strings
milestone: m-0
dependencies: []
priority: medium
type: feature
ordinal: 4000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A string that Windows writes into a caller's buffer comes back as an `OsString` when the buffer's size is an integer parameter (decision-12). When the size is passed through a pointer, the wrapper stays raw: the caller allocates the buffer, writes its size, calls, and reads both back. On the `Win32` package's surface that is `GetComputerNameW`, `GetUserNameW`, `RegEnumValueW` and `RegQueryInfoKeyW`: asking for the computer's or the user's name, and walking the registry, which are things many programs do.

The size these functions write back matters. On success it is the length written; when the buffer is too small it is the size the caller should come back with. A wrapper that throws on failure, as decision-9 has `BOOL` results do, must not lose it.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `getComputerNameW` and `getUserNameW` take a capacity and return the name as an `OsString`, with no buffer or size pointer argument
- [ ] #2 The same holds for every `[Out] PWSTR` buffer whose size parameter is an `[In][Out]` pointer to an integer, such as the value name of `RegEnumValueW`
- [ ] #3 When the buffer is too small, the caller can learn the size Windows asks for without calling the raw function
- [ ] #4 `--sys` keeps the C signature
- [ ] #5 decision-12 is revised to cover these buffers
- [ ] #6 `getComputerNameW` is called on Windows with a buffer that is too small and then with one that is large enough
<!-- AC:END -->
