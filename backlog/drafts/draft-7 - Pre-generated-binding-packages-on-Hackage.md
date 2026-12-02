---
id: DRAFT-7
title: Pre-generated binding packages on Hackage
status: Draft
assignee: []
created_date: '2026-12-02T05:26:17Z'
updated_date: '2026-12-02T05:56:51Z'
labels:
  - release
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The eventual goal of decision-1: a small, curated set of pre-generated packages, as windows-rs publishes on crates.io, so that common APIs need no generator run. Not on the current roadmap; the focus is proving the generator.

Open before this can be cut into tasks: which APIs; the package layout (one package of everything compiles too slowly, so per namespace, or sublibraries); and that today every generated module carries its own copy of the types it depends on, apart from the few that come from windows-core (`HRESULT`, `IUnknown`, `GUID`), so two modules do not share `HWND`. Modules that share types are a precondition. decision-14 (method naming) is to be revisited if interfaces are split across modules.
<!-- SECTION:DESCRIPTION:END -->
