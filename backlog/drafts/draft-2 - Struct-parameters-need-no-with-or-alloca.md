---
id: DRAFT-2
title: Struct parameters need no with or alloca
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
A function that reads a struct takes a pointer to it, and a function that fills one takes a pointer to write to: `shGetKnownFolderPath :: Ptr GUID -> ...`, `coCreateInstance :: Ptr GUID -> ...`, `getSystemInfo :: Ptr SYSTEM_INFO -> IO ()`. Every such call is wrapped in `with` or `alloca` and `peek` by the caller; the README's own example needs `with FOLDERID_Documents`. Rust callers of windows-rs write `&FOLDERID_Documents` and `&mut info`, which Haskell has no equivalent of, so following windows-rs literally leaves Haskell callers worse off.

The idea: a pointer to one value that the function only reads (`[In][Const]`) takes the value; a struct the function only writes is returned, whatever its size. Counted arrays and optional parameters are separate work and not part of this.

Proposed by the assistant on 2026-12-02; not on the roadmap of decision-5, and it goes beyond the windows-rs 0.58 rules (decision-9), so the maintainer has to want it. Needs splitting before promotion (read-only parameters and returned structs are separate outcomes) and a rule for structs that are both read and written, such as `OSVERSIONINFOW`, whose size field the caller must set.
<!-- SECTION:DESCRIPTION:END -->
