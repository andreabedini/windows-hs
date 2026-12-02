---
id: DRAFT-12
title: Counted strings, byte buffers and fixed-size arrays are passed as one value
status: Draft
assignee: []
created_date: '2026-12-02T05:56:51Z'
labels:
  - wrappers
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Input arrays of values counted by another parameter are tracked as a task. Three related shapes were left out of it and stay raw: strings with an explicit length (`TextOutW` takes a `PWSTR` and a count; windows-rs takes `&[u16]`; decision-11 excludes counted strings), byte buffers sized with `MemorySize` (`WriteFile`, `ReadFile`), and arrays of a fixed size (`CountConst`). The first two have natural Haskell types (`OsString`, `ByteString`).

Held until the Haskell type for arrays is chosen. Split per shape before promotion; each is its own outcome.
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 `cabal build all` and `cabal test all` pass
- [ ] #2 If the generator changed: the golden sample module is regenerated and `scripts/check-win32-surface.sh` passes
- [ ] #3 README.md and CLAUDE.md describe the behaviour as it now is
<!-- DOD:END -->
