---
id: DRAFT-8
title: windows-bindgen and windows-core install from Hackage
status: Draft
assignee: []
created_date: '2026-12-02T05:26:17Z'
labels:
  - release
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Nothing is on Hackage. To use windows-hs, a user points `cabal.project` at this repository with `source-repository-package` and builds the generator from source (README, "Depend on windows-core"). Releasing `winmd`, `windows-core` and `windows-bindgen` would let them write `build-depends: windows-core` and `cabal install windows-bindgen`.

Proposed by the assistant on 2026-12-02; not on the roadmap of decision-5. Different from pre-generated binding packages (decision-1). An upload to Hackage is permanent and is the maintainer's to make; windows-core's API becomes a compatibility promise once released (decision-1).
<!-- SECTION:DESCRIPTION:END -->
