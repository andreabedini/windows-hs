---
id: DRAFT-11
title: Optional parameters can be left out with Nothing
status: Draft
assignee: []
created_date: '2026-12-02T05:56:51Z'
labels:
  - wrappers
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A parameter the metadata marks `[Optional]` takes `Nothing` today only when it is a string or an interface (decision-11, decision-14). Every other optional parameter is given a null value built by hand: the README's own example passes `(HWND nullPtr)` and `(HANDLE nullPtr)`. windows-rs callers write `None`.

Listed as not done in doc-4 (ergonomic bindings). Before promotion: decide which kinds of parameter it covers (handles, pointers to structs, callbacks) and split along them; optional input arrays belong to the input arrays work, and out parameters marked optional stay arguments (decision-9).
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 `cabal build all` and `cabal test all` pass
- [ ] #2 If the generator changed: the golden sample module is regenerated and `scripts/check-win32-surface.sh` passes
- [ ] #3 README.md and CLAUDE.md describe the behaviour as it now is
<!-- DOD:END -->
