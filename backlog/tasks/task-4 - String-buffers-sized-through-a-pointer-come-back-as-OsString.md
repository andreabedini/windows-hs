---
id: TASK-4
title: String buffers sized through a pointer come back as OsString
status: To Do
assignee: []
created_date: '2026-12-02T05:25:36Z'
updated_date: '2026-12-02T05:56:32Z'
labels:
  - wrappers
  - strings
milestone: m-0
dependencies: []
priority: medium
type: feature
ordinal: 7000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A string that Windows writes into a caller's buffer comes back as an `OsString` when the buffer's size is an integer parameter (decision-12). When the size is passed through a pointer, the wrapper stays raw, as it does in windows-rs: `getComputerNameW :: PWSTR -> Ptr Word32 -> IO ()`. The caller allocates the buffer, writes its size, calls, and reads both back. On the `Win32` package's surface that is `GetComputerNameW`, `GetUserNameW`, `RegEnumValueW` and `RegQueryInfoKeyW`: asking for the computer's or the user's name, and walking the registry, which many programs do. Returning these strings departs from windows-rs on purpose, as decision-12 already does.

The count these functions write back matters, and what it means differs per function and is not in the metadata: the length written, with or without the NUL, or, when the buffer is too small, the size to come back with (`GetComputerNameW` and `GetUserNameW` report one). The wrapper therefore returns the count as Windows wrote it.

Not decided yet: `GetComputerNameW` and `GetUserNameW` return a `BOOL` and set the last error, so by decision-9 their wrappers throw when the buffer is too small, and the count is lost with the exception. Either these wrappers keep the C result and return the count (an exception to decision-9, to be recorded), or they throw and the caller cannot learn the size. Get the maintainer's choice before starting.

The first cut is the functions with one such buffer. Functions with two (`RegEnumKeyExW`), or whose count pointer is optional, may stay raw.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `getComputerNameW` and `getUserNameW` take a capacity and return the name as an `OsString` together with the count Windows wrote back, with no buffer or size pointer argument
- [ ] #2 The same holds for the value name of `RegEnumValueW`; its other parameters are unchanged
- [ ] #3 How a caller learns that the buffer was too small, and the size to retry with, follows the maintainer choice named in the description and is recorded in decision-12
- [ ] #4 `--sys` keeps the C signature
- [ ] #5 decision-12 says which buffers sized through a pointer are returned and which stay raw
- [ ] #6 On Windows, `getComputerNameW` with a capacity of 1 does what decision-12 then says, and with a large enough capacity returns the computer name
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 `cabal build all` and `cabal test all` pass
- [ ] #2 If the generator changed: the golden sample module is regenerated and `scripts/check-win32-surface.sh` passes
- [ ] #3 README.md and CLAUDE.md describe the behaviour as it now is
<!-- DOD:END -->
