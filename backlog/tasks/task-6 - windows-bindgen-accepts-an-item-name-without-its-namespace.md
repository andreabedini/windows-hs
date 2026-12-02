---
id: TASK-6
title: windows-bindgen accepts an item name without its namespace
status: To Do
assignee: []
created_date: '2026-12-02T05:25:38Z'
updated_date: '2026-12-02T05:25:46Z'
labels:
  - tooling
dependencies: []
priority: medium
type: feature
ordinal: 6000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
An item has to be named in full: `Windows.Win32.UI.WindowsAndMessaging.MessageBoxW`. Microsoft's documentation gives a function's header and DLL, never its win32metadata namespace, and the namespaces do not follow the headers (`GetTickCount` is in `sysinfoapi.h` and in `Windows.Win32.System.SystemInformation`). The README tells users to search windows-rs's documentation site for the namespace; that site will stop helping once windows-rs documents its header-named modules (doc-1).

Short-name lookup was put off until the core was done (decision-5). Most names need no namespace to be found: none of the 544 functions the `Win32` package binds is defined in two namespaces (doc-2).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `windows-bindgen --in metadata MessageBoxW` writes the same module as the full name does
- [ ] #2 It works for functions, constants and types, on the command line and in a `-n` file
- [ ] #3 A short name that several namespaces define stops the generator and lists each full name
- [ ] #4 A name that matches nothing still stops the generator
- [ ] #5 Full names and namespace names behave as before
- [ ] #6 The README no longer sends users to the windows-rs documentation to find a namespace
<!-- AC:END -->
