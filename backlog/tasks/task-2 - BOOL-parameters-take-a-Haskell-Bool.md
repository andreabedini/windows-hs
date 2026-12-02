---
id: TASK-2
title: BOOL parameters take a Haskell Bool
status: To Do
assignee: []
created_date: '2026-12-02T05:25:34Z'
updated_date: '2026-12-02T05:25:45Z'
labels:
  - wrappers
milestone: m-0
dependencies: []
priority: high
type: enhancement
ordinal: 2000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`BOOL` is a generated newtype over a 32-bit integer, so a caller writes `BOOL 1` or `BOOL 0` wherever a function takes a flag, and nothing stops them passing 2. windows-rs lets callers pass `true` and `false`: its `BOOL` parameters accept a Rust `bool`. Haskell callers should be able to pass `True` and `False`.

Only parameters change. A `BOOL` result that reports failure is already checked and thrown (decision-9). Other `BOOL` results stay `BOOL`, as in windows-rs; the maintainer has not decided to change them.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A `BOOL` parameter that a function only reads has type `Bool` in the wrapper; `True` reaches Windows as 1 and `False` as 0
- [ ] #2 COM methods follow the same rule
- [ ] #3 `BOOL` results, out parameters and struct fields are unchanged
- [ ] #4 `--sys` keeps `BOOL`
- [ ] #5 README and CLAUDE.md describe the rule, and the sample program uses it
<!-- AC:END -->
