---
id: DRAFT-10
title: The all-namespaces check runs without the maintainer starting it
status: Draft
assignee: []
created_date: '2026-12-02T05:26:17Z'
labels:
  - ci
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`scripts/check-win32-namespaces.sh` is the only check that compiles every namespace and compares struct layouts with the Windows SDK headers (decision-15). It takes about 40 minutes and 4 GB, so it is not in CI: the maintainer runs it by hand after generator changes, and a change that breaks a namespace outside the `Win32` package's surface goes unnoticed until then.

Proposed by the assistant on 2026-12-02. The idea is a scheduled or manually started CI job. Open: whether a hosted runner has the memory and time, and whether downloading the SDK headers in CI is acceptable under their licence (they are never committed).
<!-- SECTION:DESCRIPTION:END -->
