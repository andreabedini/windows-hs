---
id: TASK-2
title: BOOL parameters take a Haskell Bool
status: To Do
assignee: []
created_date: '2026-12-02T05:25:34Z'
updated_date: '2026-12-02T05:56:31Z'
labels:
  - wrappers
milestone: m-0
dependencies: []
priority: high
type: enhancement
ordinal: 3000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`BOOL` is a generated newtype over a 32-bit integer (`enableWindow :: HWND -> BOOL -> IO BOOL`), so a caller writes `BOOL 1` or `BOOL 0` wherever a function takes a flag, and nothing stops them passing 2. windows-rs lets callers pass `true` and `false`: its `BOOL` parameters accept a Rust `bool`. Haskell callers should be able to pass `True` and `False`.

Only `BOOL` parameters passed by value change. A `BOOL` result that reports failure is already checked and thrown (decision-9); other `BOOL` results stay `BOOL`, as in windows-rs, and the maintainer has not decided to change them. `BOOLEAN` and `VARIANT_BOOL` are different types and are not part of this task.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A `BOOL` parameter passed by value has type `Bool` in the wrapper; `True` reaches Windows as 1 and `False` as 0
- [ ] #2 COM methods follow the same rule
- [ ] #3 `BOOL` results, out parameters, struct fields and callback signatures are unchanged, and so are `BOOLEAN` and `VARIANT_BOOL` parameters
- [ ] #4 `--sys` keeps `BOOL`
- [ ] #5 The sample program passes a `Bool` to a function it calls
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 `cabal build all` and `cabal test all` pass
- [ ] #2 If the generator changed: the golden sample module is regenerated and `scripts/check-win32-surface.sh` passes
- [ ] #3 README.md and CLAUDE.md describe the behaviour as it now is
<!-- DOD:END -->
