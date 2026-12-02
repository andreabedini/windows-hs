---
id: DRAFT-9
title: Should windows-hs move to the metadata windows-rs builds from the SDK headers?
status: Draft
assignee: []
created_date: '2026-12-02T05:26:17Z'
labels:
  - metadata
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
decision-6 keeps win32metadata as the input "for now", to be reviewed when windows-rs republishes the `windows` and `windows-sys` crates on its own metadata, or if win32metadata stops being published. Neither had happened by 2026-11-10 (doc-1). This is the reminder to do that review; promote it to a spike when a trigger fires.

What the review must answer: whether the generator's wrapper rules (decision-9, decision-12) can be kept without `SetLastError`, `NativeArrayInfo`, `FreeWith` and the other attributes the new metadata drops; what the header-named modules do to how users name items; and what is gained (recorded alignment, header-faithful types). Its result is a revised or superseding decision record.
<!-- SECTION:DESCRIPTION:END -->
