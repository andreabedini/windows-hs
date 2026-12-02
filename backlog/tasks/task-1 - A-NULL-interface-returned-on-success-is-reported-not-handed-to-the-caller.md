---
id: TASK-1
title: A NULL interface returned on success is reported, not handed to the caller
status: To Do
assignee: []
created_date: '2026-12-02T05:25:33Z'
labels:
  - com
  - wrappers
milestone: m-0
dependencies: []
priority: high
type: bug
ordinal: 1000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A function or COM method that returns an interface through an out parameter gives the caller a newtype over the pointer Windows wrote. Some APIs succeed and write NULL (MSHTML's `IHTMLDocument2::get_body` on a document with no body is a well-known one). The caller then holds an interface that is NULL, and the first method called on it reads the vtable through a null pointer: the process crashes, with no Haskell exception to catch.

Observed: the wrapper returns the pointer without looking at it.

Expected: what windows-rs does. A returned interface that is NULL becomes an error with `E_POINTER`; an out parameter the metadata marks optional becomes an optional value.

To reproduce: generate bindings for any method that returns an interface (`iBindCtx_GetRunningObjectTable` in `samples/hello/src/Windows/Win32.hs` is one) and read the wrapper; nothing checks the pointer before it is returned.

This was left open when COM interfaces were made callable (doc-4, step 4).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A function or method whose returned interface is NULL after a successful call throws `WindowsError` with `E_POINTER`
- [ ] #2 An out interface parameter that the metadata marks optional is returned as a `Maybe`, and NULL is `Nothing`
- [ ] #3 Functions and methods that return an interface for a requested IID behave the same way
- [ ] #4 `--sys` output is unchanged
- [ ] #5 A regression test covers a wrapper that returns an interface
<!-- AC:END -->
