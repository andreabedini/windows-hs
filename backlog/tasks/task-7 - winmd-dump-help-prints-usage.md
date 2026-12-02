---
id: TASK-7
title: winmd-dump --help prints usage
status: To Do
assignee: []
created_date: '2026-12-02T05:25:39Z'
updated_date: '2026-12-02T05:25:46Z'
labels:
  - tooling
dependencies: []
priority: low
type: bug
ordinal: 7000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Observed: `winmd-dump --help` takes `--help` for the metadata file and dies with an uncaught exception, `--help: withBinaryFile: does not exist (No such file or directory)`, and a backtrace.

Expected: the usage text. `winmd-dump` is the tool the README gives for looking at the metadata, and `--help` is the first thing someone tries.

To reproduce: `cabal run -v0 winmd-dump -- --help`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `winmd-dump --help` and `winmd-dump -h` print the usage and exit 0
- [ ] #2 An option it does not know prints an error and the usage to standard error and exits non-zero
- [ ] #3 A metadata file that does not exist is reported by its path, without an exception trace
- [ ] #4 A regression test runs `winmd-dump --help`
<!-- AC:END -->
