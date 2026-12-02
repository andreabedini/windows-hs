---
id: TASK-1
title: A NULL interface returned on success is reported, not handed to the caller
status: To Do
assignee: []
created_date: '2026-12-02T05:25:33Z'
updated_date: '2026-12-02T05:56:31Z'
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
A function or COM method that returns an interface gives the caller a newtype over the pointer Windows wrote. Some APIs succeed and write NULL; MSHTML's `IHTMLDocument2::get_body` on a document with no body is the usual example (not checked on Windows for this task). The caller then holds an interface that is NULL, and the first method called on it reads the vtable through a null pointer: the process crashes, with no Haskell exception to catch.

Observed: the wrapper returns the pointer without looking at it. `Core.query`, behind the wrappers that are generic in the interface (`coCreateInstance @I`), does not look either.

Expected: an exception. windows-rs returns an error in this case: `Type::from_abi` gives `Err(Error::empty())`, an error with no code of its own. windows-hs throws `WindowsError` with `E_POINTER`, the code windows-rs's hand-written `Interface::cast` uses, so that the exception names the cause.

To reproduce: generate bindings for any method that returns an interface (`iBindCtx_GetRunningObjectTable` in `samples/hello/src/Windows/Win32.hs` is one) and read the wrapper; nothing checks the pointer before it is returned.

Out of scope: out interface parameters that the metadata marks optional. They are never returned (decision-9); they stay pointer arguments, and the caller tests what was written with `Core.isNull`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A function or method whose returned interface is NULL after a successful call throws `WindowsError` with `E_POINTER`
- [ ] #2 A wrapper that is generic in the interface (`coCreateInstance @I`) throws the same error when the call succeeds and writes NULL
- [ ] #3 Out interface parameters that stay arguments are unchanged
- [ ] #4 `--sys` output is unchanged
- [ ] #5 A test that runs in CI on Windows fails if a NULL returned interface gets through without `WindowsError` `E_POINTER`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 `cabal build all` and `cabal test all` pass
- [ ] #2 If the generator changed: the golden sample module is regenerated and `scripts/check-win32-surface.sh` passes
- [ ] #3 README.md and CLAUDE.md describe the behaviour as it now is
<!-- DOD:END -->
