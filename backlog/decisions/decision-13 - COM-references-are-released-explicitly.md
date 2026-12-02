---
id: decision-13
title: COM references are released explicitly
date: '2026-12-02T05:16:13Z'
status: accepted
---
## Context

<!-- SECTION:CONTEXT:BEGIN -->
Decided 2026-11-10. Scope: windows-core (`Windows.Core.Com`), generated COM interfaces in windows-bindgen (`Emit`).

Roadmap step 4 (decision-5) makes COM interfaces callable. Every interface a COM function or method returns holds one reference to its object, which the caller must give back with `IUnknown::Release`. windows-rs releases it in `Drop`. Haskell has no deterministic destructor: the nearest equivalent is a GC finalizer (`ForeignPtr`), which runs at an unpredictable time on an arbitrary OS thread. COM requires `Release` to run in the object's apartment; for a single-threaded-apartment object such as the file open dialog (CLSID `FileOpenDialog`) that is the thread that created it.
<!-- SECTION:CONTEXT:END -->

## Decision

<!-- SECTION:DECISION:BEGIN -->
Generated interfaces are plain newtypes over the interface pointer (`newtype IFileDialog = IFileDialog (Ptr ())`), with no finalizer. The caller releases each reference explicitly:

- `Windows.Core.release :: Inherits IUnknown i => i -> IO ()` (does nothing on NULL),
- `Windows.Core.withCom :: Inherits IUnknown i => IO i -> (i -> IO r) -> IO r`, a bracket that releases when the action returns or throws,
- `Windows.Core.addRef` for a copy that is released separately.

`upcast` to a base interface shares the reference (release one or the other, not both); `cast` (`QueryInterface`) returns a new reference. Interfaces not derived from `IUnknown` (such as `ID3D12ShaderReflectionType`) have no `Inherits IUnknown` instance and cannot be released.

Chosen by the maintainer ("Explicit release") on 2026-11-10.
<!-- SECTION:DECISION:END -->

## Consequences

<!-- SECTION:CONSEQUENCES:BEGIN -->
- Users must release what they receive, as in C and C++. Leaks are possible if they forget, and use after release is not prevented.
- Interfaces stay cheap `Storable` newtypes that can be passed straight to foreign calls.
- Revisit if a safe wrapper (resourcet-style scopes, or linear types) is wanted, or if apartment-aware finalization becomes feasible.

Revisions:
- 2026-11-10: created with commit 2a89dd1, "feat: generate COM interfaces with callable methods".
- 2026-12-02: moved from Hindsight to this repository.
<!-- SECTION:CONSEQUENCES:END -->

## Alternatives

<!-- SECTION:ALTERNATIVES:BEGIN -->
- GC finalizers (`ForeignPtr` with a `Release` finalizer): rejected because finalizers run on any thread at any time, so `Release` could run outside the object's apartment or after `CoUninitialize`.
- Linear types or a region/resource monad: rejected for now as heavier than a first version needs; could be layered on top of explicit release later.
<!-- SECTION:ALTERNATIVES:END -->

