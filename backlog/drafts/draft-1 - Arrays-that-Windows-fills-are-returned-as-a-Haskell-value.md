---
id: DRAFT-1
title: Arrays that Windows fills are returned as a Haskell value
status: Draft
assignee: []
created_date: '2026-12-02T05:26:16Z'
updated_date: '2026-12-02T05:56:51Z'
labels:
  - wrappers
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Functions that fill a caller's array (`ReadConsoleInputW`, `IEnumMoniker::Next`) take a pointer, a capacity and often a pointer that receives how many elements were written. Callers allocate and read the array by hand. windows-rs takes one mutable slice for these. Haskell callers should give a capacity and get the elements back, as they already do for string buffers (decision-12).

Held until input arrays are done: that work chooses the Haskell type for arrays and records it as a decision, and this must use the same type. Open questions for refinement: what a too-small array does differs per function and the metadata does not say, as with string buffers; the element count can come back through the result, through a pointer, or not at all; and buffers sized in bytes with `MemorySize` (`EnumProcesses`) stay raw in windows-rs, so returning those would go beyond it.
<!-- SECTION:DESCRIPTION:END -->
