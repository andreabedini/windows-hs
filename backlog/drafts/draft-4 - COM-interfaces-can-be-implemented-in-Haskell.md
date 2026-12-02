---
id: DRAFT-4
title: COM interfaces can be implemented in Haskell
status: Draft
assignee: []
created_date: '2026-12-02T05:26:17Z'
labels:
  - com
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Generated COM bindings can call interfaces but cannot provide one. Any API that calls back through an interface is out of reach: event sinks such as `IFileDialogEvents`, drop targets, enumerators handed to Windows, custom streams. windows-rs has an `implement` macro for this.

Left out of scope when COM interfaces were made callable (doc-4, step 4). Large and far from the top; it needs a spike on how a Haskell value becomes a vtable and how its lifetime follows `AddRef` and `Release` (decision-13) before it can be cut into tasks.
<!-- SECTION:DESCRIPTION:END -->
