---
id: TASK-6
title: windows-bindgen accepts an item name without its namespace
status: To Do
assignee: []
created_date: '2026-12-02T05:25:38Z'
updated_date: '2026-12-02T05:56:51Z'
labels:
  - tooling
dependencies: []
priority: high
type: feature
ordinal: 2000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
An item has to be named in full: `Windows.Win32.UI.WindowsAndMessaging.MessageBoxW`. A bare `MessageBoxW` stops the generator with "no type, function or constant named MessageBoxW". Microsoft's documentation gives a function's header and DLL, never its win32metadata namespace, and the namespaces do not follow the headers (`GetTickCount` is in `sysinfoapi.h` and in `Windows.Win32.System.SystemInformation`). The README tells users to search windows-rs's documentation site for the namespace; that site will stop helping once windows-rs documents its header-named modules (doc-1).

Short-name lookup was put off until the core was done (decision-5). Most names need no namespace to be found: none of the 544 functions the `Win32` package binds is defined in two namespaces (doc-2). A few names are, such as the two `PIN_INFO` types (doc-3).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `windows-bindgen --in metadata MessageBoxW` writes the same module as the full name does
- [ ] #2 It works for functions, constants and types, on the command line and in a `-n` file
- [ ] #3 A short name that several namespaces define, such as `PIN_INFO`, stops the generator and lists each full name
- [ ] #4 A name that matches nothing still stops the generator
- [ ] #5 Full names and namespace names behave as before
- [ ] #6 The README and the `--help` text show generating from a short name
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 `cabal build all` and `cabal test all` pass
- [ ] #2 If the generator changed: the golden sample module is regenerated and `scripts/check-win32-surface.sh` passes
- [ ] #3 README.md and CLAUDE.md describe the behaviour as it now is
<!-- DOD:END -->
