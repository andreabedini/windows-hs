---
id: TASK-3
title: Input arrays are passed as one value
status: To Do
assignee: []
created_date: '2026-12-02T05:25:35Z'
updated_date: '2026-12-02T05:56:32Z'
labels:
  - wrappers
milestone: m-0
dependencies: []
priority: medium
type: feature
ordinal: 6000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Many functions take an array as two parameters, a pointer and a count: `WaitForMultipleObjects(nCount, lpHandles, ...)` is `Word32 -> Ptr HANDLE -> ...` today. A caller marshals the array by hand and passes both, and can pass a count that does not match the array. The metadata links the two (`NativeArrayInfo(CountParamIndex)`), and windows-rs uses that to take one slice (`&[HANDLE]`) and fill in the count itself. Haskell callers should pass the elements once.

This task is for arrays of values that a function only reads and whose count is another integer parameter. Out of scope, and unchanged by it: strings with an explicit length (`TextOutW`), byte buffers sized with `MemorySize` (`WriteFile`), arrays of a fixed size, and arrays that Windows fills.

Not decided yet: which Haskell type carries the elements (a list, a storable vector, something else). Each has a cost, and a new dependency for windows-core needs the maintainer's agreement. Get the maintainer's choice before starting, and record it as a decision.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An input array whose length is another integer parameter is one argument, and the wrapper has no count parameter: `waitForMultipleObjects` takes the handles and no count
- [ ] #2 The count Windows receives is always the number of elements given
- [ ] #3 An optional input array takes a `Maybe`; `Nothing` passes NULL and a count of 0
- [ ] #4 Input arrays that share one count parameter keep their C parameters
- [ ] #5 An input array whose count is passed through a pointer keeps its C parameters
- [ ] #6 COM methods follow the same rule
- [ ] #7 `--sys` keeps the C signature
- [ ] #8 The Haskell type chosen for arrays, and why, is a decision record
- [ ] #9 The sample, which CI runs on Windows, waits on two events with the second one set and gets `WAIT_OBJECT_0 + 1`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 `cabal build all` and `cabal test all` pass
- [ ] #2 If the generator changed: the golden sample module is regenerated and `scripts/check-win32-surface.sh` passes
- [ ] #3 README.md and CLAUDE.md describe the behaviour as it now is
<!-- DOD:END -->
