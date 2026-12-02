---
id: TASK-7
title: winmd-dump prints usage or an error instead of an exception trace
status: To Do
assignee: []
created_date: '2026-12-02T05:25:39Z'
updated_date: '2026-12-02T05:56:32Z'
labels:
  - tooling
dependencies: []
priority: low
type: bug
ordinal: 8000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Observed: `winmd-dump --help` and `winmd-dump -h` take the option for the metadata file and die with an uncaught exception, `--help: withBinaryFile: does not exist (No such file or directory)`, and a backtrace. A path that does not exist dies the same way. With no arguments it prints its usage and exits 1, which is right.

Expected: the usage text for `--help`, and a plain error message for a bad argument. `winmd-dump` is the tool the README gives for looking at the metadata, and `--help` is the first thing someone tries.

To reproduce: `cabal run -v0 winmd-dump -- --help`, and `cabal run -v0 winmd-dump -- /nonexistent.winmd`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `winmd-dump --help` and `winmd-dump -h` print the usage and exit 0
- [ ] #2 An option it does not know prints an error and the usage to standard error and exits non-zero
- [ ] #3 A metadata file that does not exist is reported by its path, without an exception trace
- [ ] #4 A regression test runs `winmd-dump --help`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 `cabal build all` and `cabal test all` pass
- [ ] #2 If the generator changed: the golden sample module is regenerated and `scripts/check-win32-surface.sh` passes
- [ ] #3 README.md and CLAUDE.md describe the behaviour as it now is
<!-- DOD:END -->
