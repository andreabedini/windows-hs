---
id: decision-2
title: Dynamic loading for Win32 functions
date: '2026-12-02T05:16:02Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-09. Scope: generated function bindings and the runtime library.

windows-rs links with Rust's `raw-dylib` (through the windows-link crate since 2025), so it needs no import libraries. GHC has no equivalent: `foreign import ccall` resolves through import libraries at link time. mingw-w64 ships import libraries for common DLLs but not for many newer APIs or the `api-ms-win-*` API sets. win32metadata records the DLL each function lives in (ImplMap and ModuleRef).
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
Generated bindings resolve every Win32 function at runtime: `LoadLibraryExW` and `GetProcAddress`, cached per function, and called through `foreign import ccall "dynamic"`. No import libraries are generated or required. The target is x86_64 Windows, where stdcall and ccall are the same convention.

Only the runtime's own bootstrap (`LoadLibraryExW`, `GetProcAddress`, `GetLastError`, `FreeLibrary`) is statically imported from kernel32.
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- Each call goes through a cached function pointer: one indirect call, and resolution once per function.
- A missing DLL or export is a runtime error, not a link error; the runtime must report it clearly (DLL name and symbol).
- Function pointer caches must be thread-safe and initialised lazily.
- Revisit if call overhead proves significant for hot APIs.

Revisions:
- 2026-11-09: created.
- 2026-12-02: moved from Hindsight to this repository; added the list of bootstrap imports from CLAUDE.md.
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- Generate `.def` files and build import libraries with `dlltool` (what the old windows-targets crate did): adds a toolchain step and build failures.
- Rely on mingw-w64's import libraries: incomplete coverage.
- Hybrid (static where available, dynamic otherwise): two code paths for no clear gain at this stage.
<!-- SECTION:ALTERNATIVES:END -->

