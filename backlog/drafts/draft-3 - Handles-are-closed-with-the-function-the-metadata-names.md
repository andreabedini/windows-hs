---
id: DRAFT-3
title: Handles are closed with the function the metadata names
status: Draft
assignee: []
created_date: '2026-12-02T05:26:16Z'
labels:
  - wrappers
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
win32metadata says how each handle type is released: `HANDLE` carries `RAIIFree("CloseHandle")`, and other handle types name their own function. The generator does not read it, so callers must know which function closes which handle and bracket it themselves. The idea is one way to release any handle (a function, and a bracket like `withCom` for COM references) that calls what the metadata names.

Listed as part of the idiomatic layer in decision-7 and not done (doc-4, step 5). windows-rs has an owned-handle wrapper for this. No garbage-collector finalizers, for the reasons in decision-13.
<!-- SECTION:DESCRIPTION:END -->
