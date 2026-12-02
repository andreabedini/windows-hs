---
id: decision-1
title: Generator-first delivery
date: '2026-12-02T05:15:56Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-09; revised 2026-11-10. Scope: the whole repository.

windows-hs is a Haskell equivalent of Rust's windows-rs: Win32 and COM bindings generated from Microsoft's win32metadata (`.winmd`, ECMA-335). The full Win32 surface is about 15,000 functions plus structs, enums, constants and COM interfaces across hundreds of namespaces. Compiling all of it as Haskell is very slow, and Cabal has no equivalent of Cargo's per-namespace features (Cabal flags are a solver mechanism, not feature selection).
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
The primary deliverable is a code generator (the equivalent of windows-bindgen) plus a small runtime library. Users run the generator to emit only the APIs they need into their own project. Pre-generated packages on Hackage are a later phase, not the starting point.

The maintainer expects that a small selection of pre-generated packages will eventually be useful, as windows-rs publishes some on crates.io. For now the focus is on proving the generator works; packaging is not on the current roadmap.
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- The generator needs a usable CLI with filtering by namespace and function name, and must emit self-contained modules that depend only on the runtime library.
- The runtime library's API is a stability boundary that generated code depends on.
- Revisit when generated output is stable enough to publish pre-generated packages; expect a small curated set, not the whole surface.

Revisions:
- 2026-11-09: created.
- 2026-11-10: the maintainer confirmed that a small selection of pre-generated packages (as on crates.io) is the eventual goal; the current focus remains proving the generator works.
- 2026-12-02: moved from Hindsight to this repository.
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- Pre-generated packages first (one big package, one package per namespace, or public sublibraries per namespace): deferred, because packaging only matters once the generator output is good, and the compile-time problem makes a single package impractical.
<!-- SECTION:ALTERNATIVES:END -->

