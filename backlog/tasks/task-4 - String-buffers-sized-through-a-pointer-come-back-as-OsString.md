---
id: TASK-4
title: String buffers sized through a pointer come back as OsString
status: To Do
assignee: []
created_date: '2026-12-02T05:25:36Z'
updated_date: '2026-12-02T08:44:04Z'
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
A string that Windows writes into a caller's buffer comes back as an `OsString` when the buffer's size is an integer parameter (decision-12). When the size is passed through a pointer, the wrapper is raw today, as it is in windows-rs: `getComputerNameW :: PWSTR -> Ptr Word32 -> IO ()`. The caller allocates the buffer, writes its size, calls, and reads both back. On the `Win32` package's surface that is `GetComputerNameW`, `GetUserNameW`, `RegEnumValueW` and `RegQueryInfoKeyW`: asking for the computer's or the user's name, and walking the registry, which many programs do.

decision-12 says what these wrappers become. Windows writes a count back through the pointer, and when the buffer is too small that count is the size to come back with. `GetComputerNameW` and `GetUserNameW` have a checked result (decision-9), so a plain throw would lose the count; the wrapper returns it as a value instead, and a function in windows-core does the second call for callers who want only the string.

That a failure with a larger count always means "too small" comes from the documentation of these two functions and has not been checked on Windows.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `getComputerNameW` and `getUserNameW` take a capacity and return `Either Word32 OsString`, with no buffer or size pointer argument
- [ ] #2 With a capacity that is too small they return `Left` with the size Windows asks for; any other failure throws `WindowsError` (decision-9)
- [ ] #3 `RegEnumValueW`, which keeps its C result, returns that result, the count Windows wrote back and the value name; its other parameters are unchanged
- [ ] #4 windows-core has one function that takes a first capacity and such a wrapper, calls again with the size asked for, and returns the string
- [ ] #5 Functions with more than one such buffer, or whose count pointer is optional, keep their C parameters
- [ ] #6 `--sys` keeps the C signature
- [ ] #7 On Windows, `getComputerNameW 1` returns `Left n` with `n` greater than 1, and the windows-core function started at 1 returns the computer name
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 `cabal build all` and `cabal test all` pass
- [ ] #2 If the generator changed: the golden sample module is regenerated and `scripts/check-win32-surface.sh` passes
- [ ] #3 README.md and CLAUDE.md describe the behaviour as it now is
<!-- DOD:END -->
