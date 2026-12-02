---
id: TASK-3
title: Input arrays are passed as one value
status: To Do
assignee: []
created_date: '2026-12-02T05:25:35Z'
labels:
  - wrappers
milestone: m-0
dependencies: []
priority: medium
type: feature
ordinal: 3000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Many functions take an array as two parameters, a pointer and a count: `WaitForMultipleObjects(nCount, lpHandles, ...)`. Today a caller marshals the array by hand and passes both, and can pass a count that does not match the array. The metadata links the two (`NativeArrayInfo(CountParamIndex)`), and windows-rs uses that to take one slice and fill in the count itself. Haskell callers should pass the elements once.

This task is for arrays a function only reads. Arrays that Windows fills are separate work, and string buffers are already handled (decision-12).

Which Haskell type carries the elements (a list, a storable vector, something else) is a design choice with a cost either way: a new dependency for windows-core needs the maintainer's agreement. Ask before choosing, and record the choice.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An input array whose length is another integer parameter is one argument, and the wrapper has no count parameter: `waitForMultipleObjects` takes the handles and no count
- [ ] #2 The count Windows receives is always the number of elements given
- [ ] #3 Arrays that share one count parameter, and arrays counted through a pointer, are handled as windows-rs 0.58 handles them
- [ ] #4 COM methods follow the same rule
- [ ] #5 `--sys` keeps the C signature
- [ ] #6 The Haskell type chosen for arrays, and why, is a decision record
- [ ] #7 One such function is called on Windows and behaves as its C call does
<!-- AC:END -->
