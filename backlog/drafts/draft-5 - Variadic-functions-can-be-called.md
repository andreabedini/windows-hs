---
id: DRAFT-5
title: Variadic functions can be called
status: Draft
assignee: []
created_date: '2026-12-02T05:26:17Z'
labels:
  - wrappers
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
56 functions in win32metadata are variadic (`wsprintfW` and similar) and are the only Win32 functions the generator skips, apart from the few that use WinRT types. Haskell's FFI cannot call a variadic function through one fixed type, so they are dropped with a warning. Roadmap step 1 aims at nothing dropped (decision-5); these are the remainder.

Deferred, and low value: most have non-variadic equivalents. Keep until someone needs one.
<!-- SECTION:DESCRIPTION:END -->
