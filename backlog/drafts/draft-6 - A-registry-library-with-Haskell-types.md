---
id: DRAFT-6
title: A registry library with Haskell types
status: Draft
assignee: []
created_date: '2026-12-02T05:26:17Z'
labels:
  - libraries
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Roadmap step 6 (decision-5): convenience libraries on top of the generated bindings, as windows-rs has windows-registry. Reading and writing the registry through the raw functions means buffers, type tags and `WIN32_ERROR` checks at every call; a small library would let a program read and write values as Haskell types.

Not started. Before promotion: decide whether it lives in this repository and what it is called, and which value types it covers. It will be much smaller once string buffers sized through a pointer and `WIN32_ERROR` checks are done.
<!-- SECTION:DESCRIPTION:END -->
